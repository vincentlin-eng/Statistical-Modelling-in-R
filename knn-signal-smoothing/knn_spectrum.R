# Recovering a mass spectrum from noisy measurements with k-nearest neighbours
#
# Data (not included): ms.measured.2026.csv (noisy measurements) and
# ms.truth.2026.csv (the true spectrum), placed in a data/ folder.

library(kknn)
library(boot)

ms.measured = read.csv("data/ms.measured.2026.csv")
ms.truth    = read.csv("data/ms.truth.2026.csv")

# ---- 1. RMSE against the true spectrum for k = 1, ..., 25 ----
rmse = rep(0, 25)
for (k in 1:25)
{
  ytest.hat = fitted( kknn(intensity ~ ., ms.measured, ms.truth, kernel = "optimal", k = k) )
  rmse[k] = sqrt(mean((ytest.hat - ms.truth$intensity)^2))
}
rmse
plot(1:25, rmse, xlab = "k (number of neighbours)", ylab = "RMSE")

which.min(rmse)
min(rmse)

# ---- 2. Compare the fits for small and large k ----
for (k in c(2, 6, 12, 25))
{
  ytest.hat = fitted( kknn(intensity ~ ., ms.measured, ms.truth, kernel = "optimal", k = k) )
  plot(ms.measured$MZ, ms.measured$intensity, xlab = "MZ", ylab = "Intensity",
       main = paste("k =", k), col = "grey")
  lines(ms.truth$MZ, ms.truth$intensity, col = "orange", lwd = 2)
  lines(ms.truth$MZ, ytest.hat, col = "blue", lwd = 2)
  legend("topright", c("Training data", "True spectrum", "Estimated spectrum"),
         lty = c(0, 1, 1), pch = c("o", "", ""), col = c("grey", "orange", "blue"))
}

# ---- 3. Choose k by cross-validation (no access to the true spectrum) ----
knn = train.kknn(intensity ~ ., data = ms.measured, kmax = 25, kernel = "optimal")
knn$best.parameters$k
ytest.hat = fitted( kknn(intensity ~ ., ms.measured, ms.truth,
                         kernel = "optimal", k = knn$best.parameters$k) )

# Estimate the noise standard deviation from the residuals
residuals = ms.measured$intensity - ytest.hat
sd(residuals)

# Large k flattens the peaks
max(fitted( kknn(intensity ~ ., ms.measured, ms.truth, kernel = "optimal", k = 25) ))
max(ms.truth$intensity)

# Location and height of the highest estimated peak
ms.truth$MZ[which.max(ytest.hat)]
max(ytest.hat)

# ---- 4. Bootstrap CI for the estimated peak height, for different k ----
boot.intensity = function(data, indices, mz, k)
{
  # Create a bootstrapped version of our data
  d = data[indices, ]

  # kNN estimate of intensity at the given MZ value
  yhat = fitted( kknn(intensity ~ ., d, data.frame(MZ = mz), kernel = "optimal", k = k) )
  return(yhat)
}

mz.max = ms.truth$MZ[which.max(ytest.hat)]

set.seed(2086)
bs.cv = boot(data = ms.measured, statistic = boot.intensity, R = 5000, mz = mz.max, k = knn$best.parameters$k)
boot.ci(bs.cv, conf = 0.95, type = "bca")

set.seed(2086)
bs.3 = boot(data = ms.measured, statistic = boot.intensity, R = 5000, mz = mz.max, k = 3)
boot.ci(bs.3, conf = 0.95, type = "bca")

set.seed(2086)
bs.20 = boot(data = ms.measured, statistic = boot.intensity, R = 5000, mz = mz.max, k = 20)
boot.ci(bs.20, conf = 0.95, type = "bca")

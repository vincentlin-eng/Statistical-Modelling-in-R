# Do EV charging station arrivals follow a Poisson distribution?
#
# Data (not included): ev.arrivals.csv (arrival counts in 1200 previous
# 15-minute intervals),
# placed in a data/ folder.

# ---- 1. Poisson probabilities, 4.8 arrivals per 15 minutes on average ----
1 - ppois(6, 4.8)    # at least 7 arrivals in a 15-minute interval
ppois(24, 19.2)      # no more than 24 arrivals in the next hour (4 x 4.8 = 19.2)

# at least 5 arrivals in at least 3 of the next four 15-minute intervals
p <- 1 - ppois(4, 4.8)
1 - pbinom(2, 4, p)

# ---- 2. Compare the observed counts with Poisson(4.8) ----
arrivals <- read.csv("data/ev.arrivals.csv", header = TRUE)
summary(arrivals)

# for a Poisson distribution the mean and variance should be close
mean(arrivals$arrivals)
var(arrivals$arrivals)

actual_probability <- prop.table(table(arrivals$arrivals))

num_arrivals <- 0:max(arrivals$arrivals)
poisson_prop <- dpois(num_arrivals, 4.8)

plot(num_arrivals, actual_probability, pch = "o",
     xlab = "Number of arrivals", ylab = "Probability",
     ylim = c(0, max(actual_probability, poisson_prop)))
lines(num_arrivals, poisson_prop, col = "blue", lwd = 2)
legend("topright", c("Actual", "Poisson(4.8)"),
       pch = c("o", ""), lty = c(NA, 1), col = c("black", "blue"))

# ---- 3. Which forecast model fits better? Compare negative log-likelihood ----
y <- c(2, 3, 5, 6, 9, 8, 5, 4, 2, 1)   # observed counts

Model_A <- rep(4.8, 10)                                         # same forecast every interval
Model_B <- c(2.0, 3.0, 4.5, 6.5, 8.0, 7.5, 5.5, 4.0, 2.5, 1.5)  # forecast changes between intervals

nll_A <- -sum(log(dpois(y, Model_A)))
nll_B <- -sum(log(dpois(y, Model_B)))
nll_A
nll_B

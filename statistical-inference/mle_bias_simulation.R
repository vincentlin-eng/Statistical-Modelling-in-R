# Simulation: checking the bias of a maximum likelihood estimator
#
# For an exponential distribution with rate exp(-v), the MLE of v is
# log(mean(y)). Theory says its bias is about -1/(2n). This simulation
# checks that, and checks that adding 1/(2n) removes most of the bias.

set.seed(100)   # reproducible

v <- 1               # true log-scale parameter
n <- 10              # sample size
niterations <- 10000 # number of simulated samples

v_ml <- rep(0, niterations)   # maximum likelihood estimates
v_bc <- rep(0, niterations)   # bias-corrected estimates

for (i in 1:niterations) {
  y <- rexp(n, rate = exp(-v))

  v_ml[i] <- log(mean(y))           # MLE: log of the sample mean
  v_bc[i] <- v_ml[i] + 1 / (2 * n)  # bias-corrected estimator
}

bias_ml <- mean(v_ml - v)
bias_bc <- mean(v_bc - v)

cat("Estimated bias of MLE:               ", bias_ml, "\n")
cat("Estimated bias of bias-corrected:    ", bias_bc, "\n")
cat("Theoretical approximate bias of MLE: ", -1 / (2 * n), "\n")

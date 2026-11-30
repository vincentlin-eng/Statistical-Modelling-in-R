# Comparing two concrete suppliers: is Supplier A's pass rate really higher?
#
# Supplier A: 44 of 50 pours were construction grade.
# Supplier B: 36 of 50 pours were construction grade.

m_A <- 44; n_A <- 50
m_B <- 36; n_B <- 50

theta_A <- m_A / n_A
theta_B <- m_B / n_B

# ---- 1. 95% CI for Supplier A's pass rate ----
se_A <- sqrt(theta_A * (1 - theta_A) / n_A)
ci_A <- c(theta_A - 1.96 * se_A, theta_A + 1.96 * se_A)
ci_A

# ---- 2. 95% CI for the difference in pass rates ----
diff    <- theta_A - theta_B
se_diff <- sqrt(theta_A*(1-theta_A)/n_A + theta_B*(1-theta_B)/n_B)
ci_diff <- c(diff - 1.96*se_diff, diff + 1.96*se_diff)
ci_diff

# ---- 3. Two-sample z-test with a pooled estimate ----
theta_p <- (m_A + m_B) / (n_A + n_B)                         # pooled estimate
se_h0   <- sqrt(theta_p * (1 - theta_p) * (1/n_A + 1/n_B))   # standard error under H0
z       <- (theta_A - theta_B) / se_h0                       # test statistic
pval    <- 2 * pnorm(-abs(z))                                # two-sided p-value
z
pval

# ---- 4. Model selection: one common rate (M0) or two rates (M1)? ----
n <- n_A + n_B

# M0: common probability
p0 <- (m_A + m_B) / n
L0 <- -(m_A + m_B) * log(p0) - (n - m_A - m_B) * log(1 - p0)   # negative log-likelihood
k0 <- 1

# M1: separate probabilities
pA <- m_A / n_A
pB <- m_B / n_B
L1 <- -m_A * log(pA) - (n_A - m_A) * log(1 - pA) -
       m_B * log(pB) - (n_B - m_B) * log(1 - pB)
k1 <- 2

# AIC and BIC on the negative log-likelihood scale
AIC0 <- L0 + k0
AIC1 <- L1 + k1
BIC0 <- L0 + k0/2 * log(n)
BIC1 <- L1 + k1/2 * log(n)

cat("M0: negative log-likelihood =", L0, " AIC =", AIC0, " BIC =", BIC0, "\n")
cat("M1: negative log-likelihood =", L1, " AIC =", AIC1, " BIC =", BIC1, "\n")

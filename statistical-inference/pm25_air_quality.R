# Is air pollution (PM2.5) lower in June-July than in March-May?
#
# Data (not included): pm25.june_july_2024.csv (61 days) and
# pm25.march_may_2024.csv (84 days), placed in a data/ folder.

# ---- 1. Mean PM2.5 in June-July, with a 95% t confidence interval ----
j_j <- read.csv("data/pm25.june_july_2024.csv")
y1 <- j_j$pm25

n1 <- length(y1)
mu.hat1 <- mean(y1)        # estimated mean
sigma2.hat1 <- var(y1)     # unbiased estimate of variance

se1 <- sqrt(sigma2.hat1 / n1)                 # standard error of the mean
t.alpha <- qt(p = 1 - 0.05/2, df = n1 - 1)    # t-quantile for a 95% CI
CI1 <- mu.hat1 + c(-t.alpha * se1, t.alpha * se1)
CI1

# ---- 2. Difference in means (June-July minus March-May) ----
m_m <- read.csv("data/pm25.march_may_2024.csv")
y2 <- m_m$pm25

n2 <- length(y2)
mu.hat2 <- mean(y2)
sigma2.hat2 <- var(y2)

difference <- mu.hat1 - mu.hat2
se.difference <- sqrt(sigma2.hat1/n1 + sigma2.hat2/n2)

# approximate 95% CI
CI.difference <- difference + c(-1.96 * se.difference, 1.96 * se.difference)
CI.difference

# ---- 3. Hypothesis test: are the two means equal? ----
z <- difference / se.difference
p <- 2 * pnorm(-abs(z))     # two-sided p-value
z
p

# ---- 4. The same comparison as a linear model with a 0/1 indicator ----
m_m$x <- 0
j_j$x <- 1
df <- rbind(m_m, j_j)

fit <- lm(pm25 ~ x, data = df)
summary(fit)

# the coefficient of x equals the difference in means from step 2
fit$coefficients
difference

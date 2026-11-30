# Hotel booking cancellation: decision tree vs logistic regression
#
# Data (not included): hotel.train.ass3.2026.csv (555 bookings) and
# hotel.test.ass3.2026.csv (250 bookings), placed in a data/ folder.
# learn.tree.cv(), plot.tree.cv() and my.pred.stats() are course helper
# functions and are not included either.

library(rpart)   # decision trees
library(boot)    # bootstrap

source("wrappers.R")              # learn.tree.cv(), plot.tree.cv()  (course provided)
source("my.prediction.stats.R")   # my.pred.stats(); also loads pROC (course provided)

hotel.train = read.csv("data/hotel.train.ass3.2026.csv", stringsAsFactors = TRUE)
hotel.test  = read.csv("data/hotel.test.ass3.2026.csv",  stringsAsFactors = TRUE)

summary(hotel.train)

# ---- 1. Decision tree, pruned with 10-fold cross-validation ----
set.seed(2086)
cv = learn.tree.cv(Cancelled ~ ., data = hotel.train, nfolds = 10, m = 1000)
plot.tree.cv(cv)
cv$best.tree

plot(cv$best.tree)
text(cv$best.tree, digits = 3)

# ---- 2. Logistic regression, variables chosen by stepwise KIC (k = 3) ----
fullmod = glm(Cancelled ~ ., data = hotel.train, family = binomial)
summary(fullmod)

fit.kic = step(fullmod, k = 3, trace = 0, direction = "both")
summary(fit.kic)
fit.kic$coefficients

# Effect of one extra special request on the odds of cancellation
exp(fit.kic$coefficients["Special.Requests"])

# ---- 3. Compare both models on the test set ----
# accuracy, sensitivity, specificity, AUC, log-loss
my.pred.stats(predict(cv$best.tree, hotel.test)[, 2], hotel.test$Cancelled)
my.pred.stats(predict(fit.kic, hotel.test, type = "response"), hotel.test$Cancelled)

# ---- 4. Predicted probability and odds for one booking ----
p.tree = predict(cv$best.tree, hotel.test[10, ])[, 2]
p.tree
p.tree / (1 - p.tree)

p.kic = predict(fit.kic, hotel.test[10, ], type = "response")
p.kic
p.kic / (1 - p.kic)

# ---- 5. Bootstrap CI for the difference in log-odds of two bookings ----
boot.lo.diff = function(formula, data, indices)
{
  # Create a bootstrapped version of our data
  d = data[indices, ]

  # Fit a logistic regression to the bootstrapped data
  fit = glm(formula, d, family = binomial)

  # Predicted log-odds for test bookings 65 and 66, return the difference
  lo = predict(fit, hotel.test[c(65, 66), ])
  return(lo[1] - lo[2])
}

set.seed(2086)
bs = boot(data = hotel.train, statistic = boot.lo.diff, R = 5000,
          formula = Cancelled ~ Lead.Time + Weekend.Nights + Adults + Market.Segment + Special.Requests)
bs
boot.ci(bs, conf = 0.95, type = "bca")
plot(bs)

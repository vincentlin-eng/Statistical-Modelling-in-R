# House sale price: multiple linear regression and model selection
#
# Data (not included): ames.ass3.2026.csv (100 houses, 12 predictors,
# sale_price in thousands of US dollars), placed in a data/ folder.

ames = read.csv("data/ames.ass3.2026.csv")

# ---- 1. Full model with all 12 predictors ----
fit = lm(sale_price ~ ., data = ames)
summary(fit)

# ---- 2. Which predictors are significant? ----
# p-values, excluding the intercept
pvalues = coefficients(summary(fit))[-1, 4]

pvalues < 0.05
sum(pvalues < 0.05)

# Bonferroni correction: 12 tests, so the threshold becomes 0.05 / 12
0.05 / 12
pvalues < 0.05 / 12
sum(pvalues < 0.05 / 12)
names(pvalues)[pvalues < 0.05 / 12]

# ---- 3. Stepwise selection with the BIC penalty ----
fit_bic = step(fit, k = log(nrow(ames)), direction = "both")
summary(fit_bic)
fit_bic$coefficients

# ---- 4. Predict the price of a new house ----
new_house = data.frame(lot_area = 9500, overall_qual = 7, year_built = 1998,
                       year_remod = 2004, bsmt_fin_sf = 650, gr_liv_area = 1650,
                       full_bath = 2, half_bath = 1, bedrooms = 3, rooms = 7,
                       fireplaces = 1, garage_cars = 2)

# (a) Mean sale price of houses like this one, with a 95% confidence interval
predict(fit_bic, new_house, interval = "confidence", level = 0.95)

# (b) Sale price of this particular house, with a 95% prediction interval
predict(fit_bic, new_house, interval = "prediction", level = 0.95)

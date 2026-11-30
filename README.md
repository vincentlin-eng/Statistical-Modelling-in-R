# Statistical Modelling in R (FIT2086)

My work from FIT2086 Modelling for Data Analysis at Monash University (2026): classification, regression, non-parametric smoothing and statistical inference in R, each with real or realistic data and a business-style question.

| Folder | Question | Methods |
|---|---|---|
| [`hotel-cancellation/`](hotel-cancellation) | Which hotel bookings will be cancelled? | Decision tree with cross-validation, logistic regression with stepwise selection, ROC/AUC, bootstrap |
| [`house-price-regression/`](house-price-regression) | What drives a house's sale price, and is this asking price too high? | Multiple linear regression, Bonferroni correction, BIC model selection, confidence vs prediction intervals |
| [`knn-signal-smoothing/`](knn-signal-smoothing) | How do we recover a clean signal from noisy measurements? | k-nearest neighbours, bias–variance trade-off, cross-validation, bootstrap |
| [`statistical-inference/`](statistical-inference) | Smaller questions on air quality, supplier quality and forecasting | Confidence intervals, hypothesis tests, AIC/BIC, Poisson models, simulation |

> **Only the code I wrote is here.** The assignment briefs, the course datasets and the course helper functions (`wrappers.R`, `my.prediction.stats.R`) are not included, following university policy, so the scripts will not run on their own. All results below were produced by these scripts.

---

## 1. Hotel booking cancellation

**Question:** predict whether a hotel booking will be cancelled, from lead time, length of stay, number of adults, market segment, daily rate, special requests and customer type. 555 bookings to train on, 250 held out for testing.

**What I did**

1. Grew a decision tree and pruned it with **10-fold cross-validation**. The best tree has 10 leaves and uses 5 of the 8 predictors.
2. Fitted a **logistic regression** and chose its variables by **stepwise selection** with the KIC penalty. It kept 5 predictors.
3. Compared both models on the test set.
4. Used a **bootstrap** (5,000 resamples) to get a 95% BCa confidence interval for the difference in predicted log-odds of two bookings.

**Test set results**

| | Decision tree | Logistic regression |
|---|---|---|
| Accuracy | 0.736 | **0.768** |
| Sensitivity | 0.516 | **0.581** |
| Specificity | 0.866 | **0.879** |
| AUC | 0.738 | **0.787** |
| Log-loss | 135.7 | **130.9** |

Logistic regression is better on every measure. Its lower log-loss and higher AUC also mean its predicted probabilities are more reliable, not just its yes/no predictions.

**What the models say about cancellations**

- **Lead time** is the strongest predictor (smallest p-value): the earlier a booking is made, the more likely it is cancelled.
- **Group bookings made more than about 145 days ahead** are cancelled about 93% of the time.
- **Each extra special request cuts the odds of cancellation by about 58%** (odds ratio e^−0.867 ≈ 0.42).
- The lowest risk (about 4%) is a booking made less than 145 days ahead with two or more special requests.

![Decision tree](figures/hotel_decision_tree.png)

---

## 2. House sale price regression

**Question:** model the sale price of 100 houses (in thousands of US dollars) from 12 features such as quality, year built, living area and garage size, then judge whether a seller's asking price is reasonable.

**What I did**

1. Fitted a linear regression with all 12 predictors.
2. Tested which predictors matter. With 12 tests at the 5% level, about 0.6 would look significant by chance alone, so I applied a **Bonferroni correction** (threshold 0.05 / 12 ≈ 0.0042). One predictor, year of remodelling (p ≈ 0.0043), stops being significant.
3. Used **stepwise selection with BIC** to simplify the model from 12 predictors to 5: overall quality, year built, year remodelled, finished basement area and above-ground living area. This model explains 88% of the variation in price (R² = 0.878).
4. Predicted the price of a new house:
   - **95% confidence interval for the mean price** of houses like it: 217.8 to 230.4 thousand
   - **95% prediction interval for this one house**: 183.0 to 265.2 thousand

The prediction interval is much wider because one house varies around the average even if the average were known exactly. That is the right interval for judging a single listing: the **asking price of $275,000 is above its upper limit**, so it looks too high.

---

## 3. Recovering a signal with k-nearest neighbours

**Question:** estimate a mass spectrum (intensity against mass-to-charge ratio, MZ) from noisy measurements, and see how the choice of k changes the result.

**What I did**

1. Computed the error (RMSE) against the true spectrum for k = 1 to 25. It falls from 4.27 at k = 1 to a minimum of **1.97 at k = 8**, then rises to 5.38 at k = 25.
2. Plotted the fits for k = 2, 6, 12 and 25 to see the **bias–variance trade-off**: small k follows the noise; large k gives a smooth background but flattens the peaks (at k = 25 the highest peak is estimated at 66, against a true height of 96).
3. Chose k by **cross-validation**, which only uses the noisy data, as it would in practice. It picked **k = 6**, with RMSE 2.02, close to the best possible.
4. Estimated the noise standard deviation from the residuals (3.67).
5. Used a **bootstrap** (5,000 resamples) to get 95% confidence intervals for the height of the main peak with different k:

| k | 95% BCa interval |
|---|---|
| 3 | (87.3, 98.7) |
| 6 (chosen by CV) | (84.8, 97.8) |
| 20 | (56.6, 89.0) |

The interval widens as k grows, because the neighbourhood reaches down the steep sides of the peak. At k = 20 the whole interval is below the true peak (95.8), which shows the bias from over-smoothing.

A single k cannot both smooth the flat background and keep the sharp peaks, because k-NN uses the same k everywhere.

![RMSE by k](figures/knn_rmse_by_k.png)

![kNN fits for different k](figures/knn_fits_k2_6_12_25.png)

---

## 4. Statistical inference

| Script | Question | Result |
|---|---|---|
| [`pm25_air_quality.R`](statistical-inference/pm25_air_quality.R) | Is PM2.5 air pollution lower in June–July (61 days) than in March–May (84 days)? | Lower by 2.27 on average, 95% CI (0.45, 4.08), p = 0.014. Also shown as a linear model with a 0/1 indicator, which gives the same difference. |
| [`supplier_comparison.R`](statistical-inference/supplier_comparison.R) | Supplier A passed 44 of 50 concrete pours, Supplier B 36 of 50. Is A really better? | z-test p = 0.046, just significant. AIC prefers separate rates but BIC prefers one common rate, so the evidence is borderline. |
| [`poisson_arrivals.R`](statistical-inference/poisson_arrivals.R) | Do EV charging station arrivals (1,200 15-minute intervals) follow a Poisson(4.8) model? | No: the variance (11.96) is more than twice the mean (4.88), so the data are more spread out than Poisson allows. A forecast model whose rate changes over time fits new data better (negative log-likelihood 16.3 vs 23.3). |
| [`mle_bias_simulation.R`](statistical-inference/mle_bias_simulation.R) | Is the maximum likelihood estimator biased, and does the correction work? | In 10,000 simulated samples the MLE's bias is −0.053, close to the theory value −0.05. The corrected estimator's bias is only −0.003. |

![EV arrivals vs Poisson](figures/ev_arrivals_vs_poisson.png)

---

## Tools

R (`lm`, `glm`, `step`, `rpart`, `kknn`, `boot`, `pROC`), RStudio

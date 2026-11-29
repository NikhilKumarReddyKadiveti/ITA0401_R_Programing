# Experiment 19: Build a regression model on advertising dataset (Sales ~ Spend) and predict Sales
set.seed(119)

# Simulated Advertising Spend ($k) and Sales (units in thousands)
advertising <- data.frame(
  Spend = c(10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, 75, 80),
  Sales = c(8.2, 10.5, 12.1, 14.8, 16.5, 18.2, 21.0, 22.4, 25.1, 26.8, 29.5, 31.2, 33.8, 35.4, 38.0)
)

# Fit linear regression model
model_adv <- lm(Sales ~ Spend, data = advertising)

cat("--- Linear Regression Summary (Sales ~ Spend) ---\n")
print(summary(model_adv))

# Predict Sales for new Spend values
new_spend <- data.frame(Spend = c(22, 48, 85))
predictions <- predict(model_adv, newdata = new_spend, interval = "confidence")

cat("\n--- Predicted Sales for New Advertising Spend ---\n")
print(cbind(new_spend, round(predictions, 2)))

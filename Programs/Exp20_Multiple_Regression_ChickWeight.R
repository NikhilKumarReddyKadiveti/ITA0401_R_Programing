# Experiment 20: Multiple regression model on ChickWeight (weight ~ Time + Diet); predict & compute error
data(ChickWeight)

# Fit multiple linear regression model with Time and Diet as predictors
mlr_model <- lm(weight ~ Time + Diet, data = ChickWeight)

cat("--- Multiple Regression Summary (weight ~ Time + Diet) ---\n")
print(summary(mlr_model))

# Predict weights on dataset
pred_weights <- predict(mlr_model, newdata = ChickWeight)

# Compute Model Error Metrics: Residuals, MAE, MSE, RMSE
errors <- ChickWeight$weight - pred_weights
mae <- mean(abs(errors))
mse <- mean(errors^2)
rmse <- sqrt(mse)

cat("\n--- Model Prediction Error Metrics ---\n")
cat("Mean Absolute Error (MAE):", round(mae, 3), "g\n")
cat("Mean Squared Error  (MSE):", round(mse, 3), "g^2\n")
cat("Root Mean Sq Error (RMSE):", round(rmse, 3), "g\n")

# Sample prediction for Time = 14 days across Diets 1 to 4
new_chicks <- data.frame(Time = rep(14, 4), Diet = factor(1:4))
cat("\n--- Predicted Weight at Day 14 Across Diets ---\n")
print(cbind(new_chicks, Predicted_Weight = round(predict(mlr_model, newdata = new_chicks), 2)))

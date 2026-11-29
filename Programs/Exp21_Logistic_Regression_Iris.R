# Experiment 21: Randomly split iris (80/20), build logistic regression (Species ~ Petal.Length + Petal.Width), evaluate
set.seed(121)
data(iris)

# Convert Species to binary outcome (Virginica vs. Non-Virginica) for binomial glm()
iris_bin <- iris
iris_bin$Is_Virginica <- ifelse(iris_bin$Species == "virginica", 1, 0)

# 80/20 Random Train-Test Split
train_idx <- sample(seq_len(nrow(iris_bin)), size = floor(0.80 * nrow(iris_bin)))
train_data <- iris_bin[train_idx, ]
test_data  <- iris_bin[-train_idx, ]

# Fit Logistic Regression Model
logit_model <- glm(Is_Virginica ~ Petal.Length + Petal.Width,
                   data = train_data, family = binomial(link = "logit"))

cat("--- Logistic Regression Summary ---\n")
print(summary(logit_model))

# Predict probabilities and classes on 20% Test Set
pred_probs <- predict(logit_model, newdata = test_data, type = "response")
pred_class <- ifelse(pred_probs >= 0.5, 1, 0)

# Confusion Matrix & Accuracy
conf_mat <- table(Actual = test_data$Is_Virginica, Predicted = pred_class)
cat("\n--- Confusion Matrix (0 = Non-Virginica, 1 = Virginica) ---\n")
print(conf_mat)

accuracy <- sum(diag(conf_mat)) / sum(conf_mat)
cat("\nTest Set Classification Accuracy:", round(accuracy * 100, 2), "%\n")

# Experiment 15: Perform EDA on iris dataset
data(iris)

cat("--- Dimensions & Structure ---\n")
cat("Rows:", nrow(iris), "| Columns:", ncol(iris), "\n")
print(summary(iris))

cat("\n--- Standard Deviation of Numeric Features ---\n")
print(round(sapply(iris[, 1:4], sd), 3))

cat("\n--- Quantiles of Numeric Features ---\n")
print(sapply(iris[, 1:4], quantile))

cat("\n--- Group-Wise Mean by Species ---\n")
print(aggregate(. ~ Species, data = iris, FUN = mean))

# Categorical grouping with Sepal.Length categories
iris$Sepal_Length_Cat <- cut(
  iris$Sepal.Length,
  breaks = c(4.0, 5.5, 6.5, 8.0),
  labels = c("Short (<=5.5)", "Medium (5.5-6.5)", "Long (>6.5)")
)

# Pivot table: Species x Sepal_Length_Cat counts
cat("\n--- Pivot Table: Species vs. Sepal.Length Category ---\n")
pivot_tab <- table(iris$Species, iris$Sepal_Length_Cat)
print(addmargins(pivot_tab))

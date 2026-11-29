# Experiment 18: Create graphs in R: boxplot, histogram, bar plot, line chart, scatter plot
set.seed(118)
scores <- rnorm(100, mean = 72, sd = 12)
months <- 1:12
revenue <- c(120, 135, 128, 150, 165, 180, 175, 190, 210, 225, 240, 260)
depts <- c("CSE", "ECE", "IT", "MECH")
enroll <- c(180, 150, 140, 110)

png("Exp18_Five_Graphs_Suite.png", width = 1300, height = 800, res = 130)
par(mfrow = c(2, 3))

# 1. Boxplot
boxplot(scores, col = "lightblue", main = "1. Boxplot of Scores", ylab = "Score")

# 2. Histogram
hist(scores, breaks = 12, col = "lightgreen", main = "2. Histogram of Scores", xlab = "Score")

# 3. Bar Plot
barplot(enroll, names.arg = depts, col = "orange", main = "3. Bar Plot: Dept Enrollment", ylab = "Students")

# 4. Line Chart
plot(months, revenue, type = "o", pch = 16, col = "blue", lwd = 2,
     main = "4. Line Chart: Monthly Revenue", xlab = "Month", ylab = "Revenue ($k)")

# 5. Scatter Plot
x_val <- rnorm(60, 50, 10)
y_val <- 2.5 * x_val + rnorm(60, 0, 12)
plot(x_val, y_val, pch = 19, col = "purple",
     main = "5. Scatter Plot: X vs Y", xlab = "Predictor X", ylab = "Response Y")
abline(lm(y_val ~ x_val), col = "red", lwd = 2)

dev.off()
cat("All five graphs saved to Exp18_Five_Graphs_Suite.png\n")

# Experiment 1: Create numeric, character, and logical vectors and display type and content
num_vec <- c(10.5, 25.0, 38.2, 44.7, 50.1)
char_vec <- c("R Programming", "Statistics", "Data Science", "Analytics")
log_vec <- c(TRUE, FALSE, TRUE, TRUE, FALSE)

cat("--- Numeric Vector ---\n")
print(num_vec)
cat("Type:", typeof(num_vec), "| Class:", class(num_vec), "\n\n")

cat("--- Character Vector ---\n")
print(char_vec)
cat("Type:", typeof(char_vec), "| Class:", class(char_vec), "\n\n")

cat("--- Logical Vector ---\n")
print(log_vec)
cat("Type:", typeof(log_vec), "| Class:", class(log_vec), "\n")

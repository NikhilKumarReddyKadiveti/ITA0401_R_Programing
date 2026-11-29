# Experiment 8: Generate random numbers from a normal distribution; count occurrences
set.seed(108)

# Generate 200 normal random numbers (mean = 50, sd = 10) and round to integers
norm_vals <- round(rnorm(200, mean = 50, sd = 10))

cat("--- Generated Rounded Normal Values (First 30) ---\n")
print(head(norm_vals, 30))

cat("\n--- Frequency Count of Occurrences ---\n")
freq_table <- table(norm_vals)
print(freq_table)

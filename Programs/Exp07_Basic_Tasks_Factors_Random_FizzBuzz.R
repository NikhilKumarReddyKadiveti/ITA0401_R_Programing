# Experiment 7: Factors of a number, 10 random integers between -50 and 50, FizzBuzz (1-100)
set.seed(107)

# Task A: Factors of a given number
find_factors <- function(n) {
  factors <- which(n %% seq_len(n) == 0)
  return(factors)
}
num <- 36
cat("--- Task A: Factors of", num, "---\n")
print(find_factors(num))

# Task B: Generate a vector of 10 random integers between -50 and 50
rand_ints <- sample(-50:50, size = 10, replace = TRUE)
cat("\n--- Task B: 10 Random Integers between -50 and 50 ---\n")
print(rand_ints)

# Task C: Print numbers 1-100 with FizzBuzz logic
cat("\n--- Task C: FizzBuzz (1 to 100) ---\n")
fizzbuzz_out <- character(100)
for (i in 1:100) {
  if (i %% 15 == 0) {
    fizzbuzz_out[i] <- "FizzBuzz"
  } else if (i %% 3 == 0) {
    fizzbuzz_out[i] <- "Fizz"
  } else if (i %% 5 == 0) {
    fizzbuzz_out[i] <- "Buzz"
  } else {
    fizzbuzz_out[i] <- as.character(i)
  }
}
print(fizzbuzz_out)

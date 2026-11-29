# Experiment 6: Create an R list containing vectors, matrices, and functions; display contents
vec_item <- c("Alpha", "Beta", "Gamma")
mat_item <- matrix(1:6, nrow = 2, ncol = 3)
func_item <- function(x) {
  return(mean(x^2))
}

my_list <- list(
  Labels = vec_item,
  DataMatrix = mat_item,
  MeanSquareFunc = func_item
)

cat("--- Full List Contents ---\n")
print(my_list)

cat("\n--- Invoking Function Inside List on c(2, 4, 6) ---\n")
cat("Result:", my_list$MeanSquareFunc(c(2, 4, 6)), "\n")

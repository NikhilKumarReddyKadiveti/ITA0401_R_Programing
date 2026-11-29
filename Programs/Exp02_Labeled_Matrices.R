# Experiment 2: Create labeled matrices (5x4, 3x3, 2x2) filled by row/column

# 5x4 Matrix filled by row
mat_5x4 <- matrix(1:20, nrow = 5, ncol = 4, byrow = TRUE,
                  dimnames = list(paste0("R", 1:5), paste0("C", 1:4)))
cat("--- 5x4 Matrix (Filled by Row) ---\n")
print(mat_5x4)

# 3x3 Matrix filled by column
mat_3x3 <- matrix(seq(10, 90, by = 10), nrow = 3, ncol = 3, byrow = FALSE,
                  dimnames = list(c("RowA", "RowB", "RowC"), c("ColX", "ColY", "ColZ")))
cat("\n--- 3x3 Matrix (Filled by Column) ---\n")
print(mat_3x3)

# 2x2 Matrix filled by row
mat_2x2 <- matrix(c(100, 200, 300, 400), nrow = 2, ncol = 2, byrow = TRUE,
                  dimnames = list(c("First", "Second"), c("Left", "Right")))
cat("\n--- 2x2 Matrix (Filled by Row) ---\n")
print(mat_2x2)

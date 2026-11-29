# Experiment 4: Create arrays from vectors with dimension names, print specific elements
vec1 <- c(12, 18, 24, 30, 36, 42)
vec2 <- c(15, 21, 27, 33, 39, 45)

row_names <- c("Row1", "Row2", "Row3")
col_names <- c("Col1", "Col2")
mat_names <- c("Table1", "Table2")

named_array <- array(c(vec1, vec2), dim = c(3, 2, 2),
                     dimnames = list(row_names, col_names, mat_names))

cat("--- Complete Named 3D Array ---\n")
print(named_array)

cat("\n--- Specific Elements ---\n")
cat("Element at [Row2, Col1, Table2]:", named_array["Row2", "Col1", "Table2"], "\n")
cat("Second row of Table1:\n")
print(named_array[2, , 1])
cat("First column across all tables:\n")
print(named_array[, 1, ])

# Experiment 3: Create and display a 3D array with specified rows, columns, and tables
# Dimensions: 3 rows, 4 columns, 2 tables (layers)
arr_3d <- array(1:24, dim = c(3, 4, 2))

cat("--- 3D Array (3 Rows x 4 Columns x 2 Tables) ---\n")
print(arr_3d)
cat("Array Dimensions:", dim(arr_3d), "\n")

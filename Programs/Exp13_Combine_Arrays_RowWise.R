# Experiment 13: Combine multiple arrays row-wise
arr1 <- array(1:6, dim = c(2, 3))
arr2 <- array(7:12, dim = c(2, 3))
arr3 <- array(13:18, dim = c(2, 3))

cat("--- Array 1 ---\n"); print(arr1)
cat("--- Array 2 ---\n"); print(arr2)
cat("--- Array 3 ---\n"); print(arr3)

# Combine arrays row-wise using rbind()
combined_rowwise <- rbind(arr1, arr2, arr3)
cat("\n--- Combined Array (Row-Wise using rbind) ---\n")
print(combined_rowwise)
cat("Dimensions of combined array:", dim(combined_rowwise), "\n")

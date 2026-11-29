# Experiment 11: Write an R program to read a .csv file and display contents
# Create a sample CSV file first so the script runs standalone without missing-file errors
sample_df <- data.frame(
  EmpID = c(101, 102, 103, 104),
  Name = c("Arjun", "Sneha", "Rahul", "Kavya"),
  Department = c("Analytics", "IT", "Finance", "Operations"),
  Salary = c(65000, 72000, 68000, 61000)
)
write.csv(sample_df, "employees_sample.csv", row.names = FALSE)

# Read the CSV file using read.csv()
read_data <- read.csv("employees_sample.csv", header = TRUE, stringsAsFactors = FALSE)

cat("--- Structure of CSV Data ---\n")
str(read_data)

cat("\n--- Contents of CSV File ---\n")
print(read_data)

# Experiment 10: Create and explore exam_data (extract, add row/column, sort, save to file)
exam_data <- data.frame(
  name = c("Ananya", "Rohan", "Karthik", "Meera", "Vikram", "Priya"),
  score = c(88.5, 72.0, 94.0, 61.5, 81.0, 45.0),
  attempts = c(1, 2, 1, 3, 1, 2),
  qualify = c("Yes", "Yes", "Yes", "No", "Yes", "No"),
  stringsAsFactors = FALSE
)

cat("--- Original exam_data ---\n")
print(exam_data)

# 1. Extract specific rows (1st, 3rd, 5th) and columns (name, score)
cat("\n--- Extracted Rows (1, 3, 5) & Columns (name, score) ---\n")
print(exam_data[c(1, 3, 5), c("name", "score")])

# 2. Add a new column 'grade'
exam_data$grade <- ifelse(exam_data$score >= 85, "A",
                   ifelse(exam_data$score >= 70, "B",
                   ifelse(exam_data$score >= 50, "C", "F")))

# 3. Add a new row
new_student <- data.frame(name = "Divya", score = 91.0, attempts = 1, qualify = "Yes", grade = "A",
                          stringsAsFactors = FALSE)
exam_data <- rbind(exam_data, new_student)

# 4. Sort by score descending
exam_data_sorted <- exam_data[order(-exam_data$score), ]
cat("\n--- Updated & Sorted exam_data ---\n")
print(exam_data_sorted)

# 5. Save to CSV file
write.csv(exam_data_sorted, file = "exam_data_output.csv", row.names = FALSE)
cat("\nSaved sorted data frame to 'exam_data_output.csv'.\n")

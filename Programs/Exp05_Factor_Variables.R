# Experiment 5: Create and manipulate factor variables (women's dataset heights, random LETTERS sample)
set.seed(105)

# 1. Factor from built-in women dataset heights
data(women)
height_factor <- factor(women$height)
cat("--- Factor of Women's Heights ---\n")
print(height_factor)
cat("Levels of height factor:\n")
print(levels(height_factor))

# Categorizing heights into ordered factor levels
height_cat <- cut(women$height, breaks = c(57, 62, 67, 73),
                  labels = c("Short", "Medium", "Tall"), ordered_result = TRUE)
cat("\n--- Ordered Height Categories Summary ---\n")
print(table(height_cat))

# 2. Factor from random LETTERS sample
letter_sample <- sample(LETTERS[1:5], size = 20, replace = TRUE)
letter_factor <- factor(letter_sample)
cat("\n--- Random LETTERS Factor ---\n")
print(letter_factor)
cat("Frequency Table of LETTERS Factor:\n")
print(table(letter_factor))

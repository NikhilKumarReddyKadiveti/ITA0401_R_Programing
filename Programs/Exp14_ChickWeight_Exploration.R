# Experiment 14: Explore and manipulate ChickWeight dataset (sorting, melting, casting by Diet)
data(ChickWeight)

cat("--- Summary of ChickWeight Dataset ---\n")
print(summary(ChickWeight))

# 1. Sorting ChickWeight by weight descending and Time ascending
cw_sorted <- ChickWeight[order(ChickWeight$Time, -ChickWeight$weight), ]
cat("\n--- Top 8 Rows After Sorting (Time Asc, Weight Desc) ---\n")
print(head(cw_sorted, 8))

# 2. Melting ChickWeight (using Time and weight as measured variables against Chick & Diet)
cw_melted <- reshape(
  ChickWeight,
  varying = c("weight", "Time"),
  v.names = "Measurement_Value",
  timevar = "Metric",
  times = c("weight", "Time"),
  direction = "long"
)
cat("\n--- Melted ChickWeight (First 8 Rows) ---\n")
print(head(cw_melted, 8))

# 3. Casting by Diet: Mean weight across Time points for each Diet
diet_time_agg <- aggregate(weight ~ Time + Diet, data = ChickWeight, FUN = mean)
cw_cast_diet <- reshape(diet_time_agg, idvar = "Time", timevar = "Diet", direction = "wide")
colnames(cw_cast_diet) <- gsub("weight\\.", "Diet_", colnames(cw_cast_diet))

cat("\n--- Cast Table: Mean Weight by Diet Across Time ---\n")
print(round(cw_cast_diet, 2))

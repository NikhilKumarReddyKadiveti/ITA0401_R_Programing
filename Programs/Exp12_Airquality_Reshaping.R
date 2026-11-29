# Experiment 12: Perform data reshaping on airquality dataset: melt, cast, monthly averages
data(airquality)

# Melt data from wide to long format (Base R reshape / stack equivalent without external package dependency)
vars_to_melt <- c("Ozone", "Solar.R", "Wind", "Temp")
aq_melted <- reshape(
  airquality,
  varying = vars_to_melt,
  v.names = "Value",
  timevar = "Variable",
  times = vars_to_melt,
  idvar = c("Month", "Day"),
  direction = "long"
)
rownames(aq_melted) <- NULL

cat("--- Melted Airquality Data (First 10 Rows) ---\n")
print(head(aq_melted, 10))

# Cast / Aggregate monthly averages for Ozone, Solar.R, Wind, and Temp
monthly_agg <- aggregate(Value ~ Month + Variable, data = aq_melted, FUN = mean, na.rm = TRUE)
monthly_cast <- reshape(monthly_agg, idvar = "Month", timevar = "Variable", direction = "wide")
colnames(monthly_cast) <- gsub("Value\\.", "", colnames(monthly_cast))

cat("\n--- Cast Table: Monthly Averages (Ozone, Solar.R, Wind, Temp) ---\n")
print(round(monthly_cast, 2))

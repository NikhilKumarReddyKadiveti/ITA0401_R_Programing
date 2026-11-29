# =============================================================================
# 00_generate_sample_data.R
# Creates a realistic SAMPLE dataset of daily sales for a small retail shop
# (Jan 2022 - Dec 2024, 4 product groups) so the project runs out of the box.
# The data is SYNTHETIC. To use real data, replace data/sales_data.csv with a
# file that has the same columns:  Date, Product, Category, Unit_Price, Quantity, Sales
# The file deliberately contains duplicates, missing values and outliers so that
# the cleaning step in Module 1 has real work to do.
# =============================================================================
set.seed(2024)
dates <- seq(as.Date("2022-01-01"), as.Date("2024-12-31"), by = "day")

products <- data.frame(
  Product   = c("Staples", "Snacks", "Beverages", "Household"),
  Category  = c("Food", "Food", "Food", "Non-food"),
  Unit_Price = c(120, 35, 45, 150),
  Base      = c(40, 60, 50, 18),          # average units per day in 2022
  Growth    = c(0.10, 0.18, 0.14, 0.06),  # yearly growth in demand
  SeasAmp   = c(0.08, 0.12, 0.30, 0.10),  # strength of yearly seasonality
  SeasPhase = c(0, 0, 30, 0),             # day-of-year shift (Beverages peak in summer)
  Festive   = c(1.30, 1.40, 1.15, 1.35),  # Oct-Nov festival-season boost
  stringsAsFactors = FALSE)

rows <- list()
for (i in seq_len(nrow(products))) {
  p <- products[i, ]
  t_years <- as.numeric(dates - dates[1]) / 365
  doy     <- as.POSIXlt(dates)$yday + 1
  wday    <- as.POSIXlt(dates)$wday
  month   <- as.POSIXlt(dates)$mon + 1
  weekend <- ifelse(wday %in% c(0, 6), 1.25, 1.0)
  festive <- ifelse(month %in% c(10, 11), p$Festive, ifelse(month == 1, 1.10, 1.0))
  lambda  <- p$Base * (1 + p$Growth)^t_years *
    (1 + p$SeasAmp * sin(2 * pi * (doy - p$SeasPhase) / 365)) * weekend * festive
  qty     <- rpois(length(dates), lambda)
  price   <- round(p$Unit_Price * (1 + 0.04 * floor(t_years)))   # ~4% price rise per year
  rows[[i]] <- data.frame(Date = dates, Product = p$Product, Category = p$Category,
                          Unit_Price = price, Quantity = qty, Sales = qty * price,
                          stringsAsFactors = FALSE)
}
df <- do.call(rbind, rows)

# --- make the data "dirty" the way real shop records are ----------------------
n <- nrow(df)
drop_rows <- sample(n, round(0.01 * n))                    # ~1% days not recorded
df <- df[-drop_rows, ]
na_rows <- sample(nrow(df), 60)                            # missing quantity / sales
df$Quantity[na_rows] <- NA; df$Sales[na_rows] <- NA
out_rows <- sample(setdiff(seq_len(nrow(df)), na_rows), 8) # data-entry mistakes (x40)
df$Quantity[out_rows] <- df$Quantity[out_rows] * 40
df$Sales[out_rows]    <- df$Quantity[out_rows] * df$Unit_Price[out_rows]
df <- rbind(df, df[sample(nrow(df), 30), ])                # 30 duplicated records
df <- df[order(df$Date, df$Product), ]

write.csv(df, "data/sales_data.csv", row.names = FALSE)
cat(sprintf("Sample data written: %d rows, %s to %s\n", nrow(df), min(df$Date), max(df$Date)))

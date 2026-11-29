# =============================================================================
# MODULE 1 - SALES DATA ANALYSIS
#   * load + clean data (duplicates, missing values, outliers, formats)
#   * descriptive statistics
#   * visualisation of trends and patterns
#   * monthly aggregation for the forecasting module
# =============================================================================
source("scripts/utils.R")
cat("\n=== MODULE 1: SALES DATA ANALYSIS ===\n")

# ---- 1. Load -----------------------------------------------------------------
raw <- read.csv("data/sales_data.csv", stringsAsFactors = FALSE)
required <- c("Date", "Product", "Category", "Unit_Price", "Quantity", "Sales")
stopifnot(all(required %in% names(raw)))
raw$Date <- as.Date(raw$Date, format = "%Y-%m-%d")
cat(sprintf("Loaded %d rows | %s to %s\n", nrow(raw), min(raw$Date, na.rm = TRUE), max(raw$Date, na.rm = TRUE)))

# ---- 2. Clean ----------------------------------------------------------------
n_raw      <- nrow(raw)
n_bad_date <- sum(is.na(raw$Date))
df         <- raw[!is.na(raw$Date), ]

n_dups <- sum(duplicated(df))
df     <- df[!duplicated(df), ]

n_neg <- sum(df$Quantity < 0, na.rm = TRUE)
df    <- df[is.na(df$Quantity) | df$Quantity >= 0, ]

df$wday <- as.POSIXlt(df$Date)$wday
n_missing <- sum(is.na(df$Quantity))
df <- df %>%
  group_by(Product, wday) %>%                       # impute with product x weekday median
  mutate(Quantity = ifelse(is.na(Quantity), round(median(Quantity, na.rm = TRUE)), Quantity)) %>%
  ungroup()

df <- df %>%
  group_by(Product) %>%                             # cap extreme values (Q3 + 3 x IQR)
  mutate(cap = quantile(Quantity, 0.75) + 3 * IQR(Quantity),
         is_outlier = Quantity > cap) %>%
  ungroup()
n_outliers <- sum(df$is_outlier)
df$Quantity <- ifelse(df$is_outlier, df$cap, df$Quantity)
df$Sales    <- df$Quantity * df$Unit_Price          # recompute -> consistent revenue
df <- df %>% select(-cap, -is_outlier)

expected <- length(unique(df$Date)) * length(unique(df$Product))
cleaning_log <- data.frame(
  Step = c("Rows loaded", "Invalid dates removed", "Duplicate rows removed",
           "Negative quantities removed", "Missing quantity values imputed",
           "Outliers capped", "Rows after cleaning", "Product-days with no record"),
  Count = c(n_raw, n_bad_date, n_dups, n_neg, n_missing, n_outliers, nrow(df), expected - nrow(df)))
print(cleaning_log, row.names = FALSE)
write.csv(cleaning_log, "outputs/tables/cleaning_log.csv", row.names = FALSE)
write.csv(df, "data/processed/clean_sales.csv", row.names = FALSE)

# ---- 3. Descriptive statistics -------------------------------------------------
daily <- df %>% group_by(Date) %>% summarise(Sales = sum(Sales), .groups = "drop")
overall <- data.frame(
  Metric = c("Total sales", "Mean daily sales", "Median daily sales", "Std. dev. daily sales",
             "Minimum daily sales", "Maximum daily sales", "Days covered"),
  Value  = c(sum(daily$Sales), mean(daily$Sales), median(daily$Sales), sd(daily$Sales),
             min(daily$Sales), max(daily$Sales), nrow(daily)))
overall$Value <- round(overall$Value, 2)
write.csv(overall, "outputs/tables/descriptive_overall.csv", row.names = FALSE)

by_product <- df %>% group_by(Product) %>%
  summarise(Total_Sales = sum(Sales), Units_Sold = sum(Quantity),
            Mean_Daily_Units = round(mean(Quantity), 2), SD_Daily_Units = round(sd(Quantity), 2),
            Min_Units = min(Quantity), Max_Units = max(Quantity), .groups = "drop") %>%
  mutate(Share_Percent = round(100 * Total_Sales / sum(Total_Sales), 1)) %>%
  arrange(desc(Total_Sales))
write.csv(by_product, "outputs/tables/descriptive_by_product.csv", row.names = FALSE)

df$Month <- as.Date(format(df$Date, "%Y-%m-01"))
monthly_total <- df %>% group_by(Month) %>% summarise(Sales = sum(Sales), Units = sum(Quantity), .groups = "drop")
monthly_prod  <- df %>% group_by(Month, Product) %>% summarise(Sales = sum(Sales), .groups = "drop")
write.csv(monthly_total, "data/processed/monthly_total.csv", row.names = FALSE)
write.csv(monthly_prod,  "data/processed/monthly_by_product.csv", row.names = FALSE)

yearly <- df %>% mutate(Year = format(Date, "%Y")) %>% group_by(Year) %>%
  summarise(Total_Sales = sum(Sales), .groups = "drop") %>%
  mutate(Growth_Percent = round(100 * (Total_Sales / lag(Total_Sales) - 1), 1))
write.csv(yearly, "outputs/tables/yearly_growth.csv", row.names = FALSE)

cat("\nOverall statistics:\n"); print(overall, row.names = FALSE)
cat("\nBy product:\n");         print(as.data.frame(by_product), row.names = FALSE)
cat("\nYear-on-year growth:\n"); print(as.data.frame(yearly), row.names = FALSE)

# ---- 4. Visualisation ------------------------------------------------------------
monthly_total$MA3 <- rollmean(monthly_total$Sales, 3, fill = NA, align = "right")
p1 <- ggplot(monthly_total, aes(Month)) +
  geom_line(aes(y = Sales, colour = "Monthly sales"), linewidth = 0.9) +
  geom_line(aes(y = MA3, colour = "3-month moving average"), linewidth = 1.2, na.rm = TRUE) +
  scale_colour_manual(values = c("Monthly sales" = PAL[["grey"]], "3-month moving average" = PAL[["navy"]])) +
  scale_y_continuous(labels = comma) +
  labs(title = "Monthly Sales Trend", subtitle = "All products combined",
       x = NULL, y = "Sales (INR)", colour = NULL) + theme_sf()
save_plot(p1, "01_monthly_trend.png")

season <- df %>% mutate(M = as.integer(format(Date, "%m"))) %>%
  group_by(Year = format(Date, "%Y"), M) %>% summarise(Sales = sum(Sales), .groups = "drop") %>%
  group_by(M) %>% summarise(Avg = mean(Sales), .groups = "drop")
p2 <- ggplot(season, aes(factor(M, labels = month.abb), Avg)) +
  geom_col(fill = PAL[["navy"]]) + scale_y_continuous(labels = comma) +
  labs(title = "Seasonality: Average Sales by Month", x = NULL, y = "Average monthly sales (INR)") + theme_sf()
save_plot(p2, "02_seasonality_by_month.png")

wk <- df %>% group_by(wday, Date) %>% summarise(S = sum(Sales), .groups = "drop") %>%
  group_by(wday) %>% summarise(Avg = mean(S), .groups = "drop")
p3 <- ggplot(wk, aes(factor(wday, levels = 0:6, labels = c("Sun","Mon","Tue","Wed","Thu","Fri","Sat")), Avg)) +
  geom_col(fill = PAL[["orange"]]) + scale_y_continuous(labels = comma) +
  labs(title = "Day-of-Week Pattern", x = NULL, y = "Average daily sales (INR)") + theme_sf()
save_plot(p3, "03_weekday_pattern.png", 8, 4.5)

p4 <- ggplot(monthly_prod, aes(Month, Sales, fill = Product)) + geom_area(alpha = 0.9) +
  scale_fill_manual(values = unname(PAL[c("navy", "orange", "green", "blue")])) +
  scale_y_continuous(labels = comma) +
  labs(title = "Sales Contribution by Product", x = NULL, y = "Sales (INR)", fill = NULL) + theme_sf()
save_plot(p4, "04_product_contribution.png")

y <- to_ts(monthly_total$Month, monthly_total$Sales)
png("outputs/figures/05_stl_decomposition.png", width = 1200, height = 800, res = 130, bg = "white")
plot(stl(y, "periodic"), main = "STL Decomposition of Monthly Sales (trend + seasonal + remainder)",
     col = PAL[["navy"]])
dev.off()

p6 <- ggplot(daily, aes(Date, Sales)) + geom_line(colour = PAL[["blue"]], linewidth = 0.3) +
  scale_y_continuous(labels = comma) +
  labs(title = "Daily Sales", x = NULL, y = "Sales (INR)") + theme_sf()
save_plot(p6, "06_daily_sales.png")

cat("\nModule 1 complete. Figures -> outputs/figures, tables -> outputs/tables\n")

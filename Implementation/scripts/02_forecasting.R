# =============================================================================
# MODULE 2 - SALES FORECASTING
#   Moving Average | Exponential Smoothing (ETS) | ARIMA  (+ seasonal-naive benchmark)
#   Each model is trained on the earlier months and tested on the last
#   TEST_MONTHS months (hold-out back-test). Done for total sales and per product.
# =============================================================================
source("scripts/utils.R")
cat("\n=== MODULE 2: SALES FORECASTING ===\n")

TEST_MONTHS <- 6    # hold-out period used for accuracy testing
MA_WINDOW   <- 3    # moving-average window (months)

monthly_total <- read.csv("data/processed/monthly_total.csv", stringsAsFactors = FALSE)
monthly_prod  <- read.csv("data/processed/monthly_by_product.csv", stringsAsFactors = FALSE)
months <- as.Date(monthly_total$Month)

backtest <- function(values, months, h = TEST_MONTHS) {
  y <- to_ts(months, values)
  n <- length(y)
  train <- ts(values[1:(n - h)], start = start(y), frequency = 12)
  test  <- values[(n - h + 1):n]
  m <- fit_all_models(train, h, MA_WINDOW)
  list(train = as.numeric(train), test = test, test_months = months[(n - h + 1):n],
       forecasts = m$forecasts, descriptions = m$descriptions)
}

results <- list()
results$Total <- backtest(monthly_total$Sales, months)
for (p in unique(monthly_prod$Product)) {
  d <- monthly_prod[monthly_prod$Product == p, ]
  results[[p]] <- backtest(d$Sales, as.Date(d$Month))
}

# ---- tables ------------------------------------------------------------------------
bt <- results$Total
fc_table <- data.frame(Month = bt$test_months, Actual = round(bt$test),
                       MA = round(bt$forecasts$MA), ES = round(bt$forecasts$ES),
                       ARIMA = round(bt$forecasts$ARIMA), SNaive = round(bt$forecasts$SNaive))
write.csv(fc_table, "outputs/tables/backtest_forecasts_total.csv", row.names = FALSE)
write.csv(data.frame(Model = names(bt$descriptions), Specification = unname(bt$descriptions)),
          "outputs/tables/model_specifications_total.csv", row.names = FALSE)
cat("\nModels fitted on total sales:\n")
print(data.frame(Model = names(bt$descriptions), Specification = unname(bt$descriptions)), row.names = FALSE)
cat("\nHold-out forecasts (last", TEST_MONTHS, "months):\n"); print(fc_table, row.names = FALSE)

# ---- plot: actual vs forecast on the hold-out period ----------------------------------
hist_df <- data.frame(Month = months, Sales = monthly_total$Sales)
long <- rbind(
  data.frame(Month = bt$test_months, Model = "MA",     Forecast = bt$forecasts$MA),
  data.frame(Month = bt$test_months, Model = "ES",     Forecast = bt$forecasts$ES),
  data.frame(Month = bt$test_months, Model = "ARIMA",  Forecast = bt$forecasts$ARIMA))
p <- ggplot() +
  geom_line(data = hist_df, aes(Month, Sales), colour = PAL[["grey"]], linewidth = 1) +
  geom_line(data = long, aes(Month, Forecast, colour = Model), linewidth = 1.2, linetype = "dashed") +
  geom_point(data = long, aes(Month, Forecast, colour = Model), size = 2) +
  scale_colour_manual(values = c(MA = PAL[["green"]], ES = PAL[["orange"]], ARIMA = PAL[["navy"]])) +
  scale_y_continuous(labels = comma) +
  labs(title = "Model Forecasts vs Actual Sales (Hold-out Period)",
       subtitle = "Grey = actual monthly sales; dashed = forecasts from models trained on earlier months",
       x = NULL, y = "Sales (INR)", colour = "Model") + theme_sf()
save_plot(p, "07_backtest_forecasts.png")

saveRDS(list(results = results, test_months = TEST_MONTHS, ma_window = MA_WINDOW),
        "outputs/models/backtest_results.rds")
cat("\nModule 2 complete. Back-test results saved to outputs/models/backtest_results.rds\n")

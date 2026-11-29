# =============================================================================
# MODULE 3 - RESULTS & EVALUATION
#   * accuracy: MAE and RMSE (plus MAPE) for every model
#   * pick the best model, re-fit on ALL data, forecast the next 12 months
#   * forecast graphs and planning insights (stock / budget guidance)
#   * writes outputs/Sales_Forecast_Report.md
# =============================================================================
source("scripts/utils.R")
cat("\n=== MODULE 3: RESULTS & EVALUATION ===\n")

bundle  <- readRDS("outputs/models/backtest_results.rds")
results <- bundle$results; MA_WINDOW <- bundle$ma_window
HORIZON <- 12
ELIGIBLE <- c("MA", "ES", "ARIMA")     # models proposed in the project

monthly_total <- read.csv("data/processed/monthly_total.csv", stringsAsFactors = FALSE)
monthly_prod  <- read.csv("data/processed/monthly_by_product.csv", stringsAsFactors = FALSE)
months <- as.Date(monthly_total$Month)

# ---- 1. accuracy metrics ----------------------------------------------------------------
metrics_for <- function(r) {
  do.call(rbind, lapply(names(r$forecasts), function(m)
    data.frame(Model = m, MAE = mae(r$test, r$forecasts[[m]]),
               RMSE = rmse(r$test, r$forecasts[[m]]), MAPE = mape(r$test, r$forecasts[[m]]))))
}
best_model <- function(met) {
  met <- met[met$Model %in% ELIGIBLE, ]
  met$Model[order(met$RMSE, met$MAE)[1]]
}

met_total <- metrics_for(results$Total)
best_total <- best_model(met_total)
met_out <- met_total; met_out[, 2:4] <- round(met_out[, 2:4], 2)
met_out$Rank_by_RMSE <- rank(met_total$RMSE)
write.csv(met_out, "outputs/tables/accuracy_total_sales.csv", row.names = FALSE)
cat("\nAccuracy on hold-out data (total sales):\n"); print(met_out, row.names = FALSE)
cat("Best model (lowest RMSE among MA / ES / ARIMA):", best_total, "\n")

met_prod <- do.call(rbind, lapply(setdiff(names(results), "Total"), function(p) {
  m <- metrics_for(results[[p]]); m$Series <- p; m }))
met_prod[, c("MAE", "RMSE", "MAPE")] <- round(met_prod[, c("MAE", "RMSE", "MAPE")], 2)
write.csv(met_prod, "outputs/tables/accuracy_by_product.csv", row.names = FALSE)

long_m <- reshape(met_total[, c("Model", "MAE", "RMSE")], direction = "long",
                  varying = c("MAE", "RMSE"), v.names = "Value", timevar = "Metric",
                  times = c("MAE", "RMSE"), idvar = "Model")
pm <- ggplot(long_m, aes(factor(Model, levels = c("MA", "ES", "ARIMA", "SNaive")), Value, fill = Metric)) +
  geom_col(position = position_dodge(0.8), width = 0.7) +
  geom_text(aes(label = comma(round(Value))), position = position_dodge(0.8), vjust = -0.4, size = 3.3) +
  scale_fill_manual(values = c(MAE = PAL[["navy"]], RMSE = PAL[["orange"]])) +
  scale_y_continuous(labels = comma, expand = expansion(mult = c(0, 0.12))) +
  labs(title = "Forecast Error by Model (lower is better)",
       subtitle = "Hold-out period, total monthly sales (INR)", x = NULL, y = "Error (INR)", fill = NULL) + theme_sf()
save_plot(pm, "08_model_accuracy.png", 8, 5)

# ---- 2. final forecasts (re-fit on all data) -------------------------------------------------
final_forecast <- function(values, months, model, rmse_bt, h = HORIZON) {
  y <- to_ts(months, values)
  fut <- seq(max(months), by = "month", length.out = h + 1)[-1]
  if (model == "MA") {
    f <- ma_forecast(y, h, MA_WINDOW); z80 <- 1.2816 * rmse_bt; z95 <- 1.96 * rmse_bt
    return(data.frame(Month = fut, Forecast = f, Lo80 = f - z80, Hi80 = f + z80,
                      Lo95 = f - z95, Hi95 = f + z95))
  }
  fit <- if (model == "ES") ets(y) else auto.arima(y, seasonal = TRUE, stepwise = FALSE, approximation = FALSE)
  fc <- forecast(fit, h = h, level = c(80, 95))
  data.frame(Month = fut, Forecast = as.numeric(fc$mean), Lo80 = as.numeric(fc$lower[, 1]),
             Hi80 = as.numeric(fc$upper[, 1]), Lo95 = as.numeric(fc$lower[, 2]), Hi95 = as.numeric(fc$upper[, 2]))
}

fc_total <- final_forecast(monthly_total$Sales, months, best_total, met_total$RMSE[met_total$Model == best_total])
fc_total[, -1] <- round(fc_total[, -1])
fc_total$Lo80 <- pmax(fc_total$Lo80, 0); fc_total$Lo95 <- pmax(fc_total$Lo95, 0)
write.csv(fc_total, "outputs/tables/forecast_next_12_months_total.csv", row.names = FALSE)
cat("\nNext 12 months forecast (total sales, model:", best_total, "):\n"); print(fc_total, row.names = FALSE)

hist_df <- data.frame(Month = months, Sales = monthly_total$Sales)
pf <- ggplot() +
  geom_ribbon(data = fc_total, aes(Month, ymin = Lo95, ymax = Hi95), fill = PAL[["orange"]], alpha = 0.18) +
  geom_ribbon(data = fc_total, aes(Month, ymin = Lo80, ymax = Hi80), fill = PAL[["orange"]], alpha = 0.28) +
  geom_line(data = hist_df, aes(Month, Sales), colour = PAL[["navy"]], linewidth = 1) +
  geom_line(data = fc_total, aes(Month, Forecast), colour = PAL[["orange"]], linewidth = 1.3, linetype = "dashed") +
  geom_point(data = fc_total, aes(Month, Forecast), colour = PAL[["orange"]], size = 2) +
  scale_y_continuous(labels = comma) +
  labs(title = sprintf("12-Month Sales Forecast (%s model)", best_total),
       subtitle = "Dark band = 80% interval, light band = 95% interval",
       x = NULL, y = "Sales (INR)") + theme_sf()
save_plot(pf, "09_forecast_next_12_months.png")

# ---- 3. per-product forecasts and planning insights ------------------------------------------------
plan <- list(); all_fc <- list()
for (p in unique(monthly_prod$Product)) {
  d <- monthly_prod[monthly_prod$Product == p, ]
  mp <- met_prod[met_prod$Series == p, ]; mp <- mp[mp$Model %in% ELIGIBLE, ]
  bm <- mp$Model[order(mp$RMSE, mp$MAE)[1]]; r <- mp$RMSE[mp$Model == bm]
  f <- final_forecast(d$Sales, as.Date(d$Month), bm, r)
  f$Product <- p; all_fc[[p]] <- f
  last12 <- sum(tail(d$Sales, 12))
  plan[[p]] <- data.frame(
    Product = p, Best_Model = bm,
    Last_12M_Sales = round(last12), Next_12M_Forecast = round(sum(f$Forecast)),
    Expected_Growth_Percent = round(100 * (sum(f$Forecast) / last12 - 1), 1),
    Next_3M_Forecast = round(sum(f$Forecast[1:3])),
    Safety_Buffer_3M = round(1.2816 * r * sqrt(3)),     # ~90% cover for a 3-month stock plan
    Peak_Month = format(f$Month[which.max(f$Forecast)], "%b %Y"))
}
plan <- do.call(rbind, plan)
plan$Recommended_3M_Stock_Budget <- plan$Next_3M_Forecast + plan$Safety_Buffer_3M
write.csv(plan, "outputs/tables/planning_insights_by_product.csv", row.names = FALSE)
write.csv(do.call(rbind, all_fc) %>% mutate(across(where(is.numeric), round)),
          "outputs/tables/forecast_next_12_months_by_product.csv", row.names = FALSE)
cat("\nPlanning insights by product:\n"); print(plan, row.names = FALSE)

fc_all <- do.call(rbind, all_fc)
pp <- ggplot() +
  geom_line(data = monthly_prod, aes(as.Date(Month), Sales), colour = PAL[["navy"]], linewidth = 0.8) +
  geom_ribbon(data = fc_all, aes(Month, ymin = pmax(Lo80, 0), ymax = Hi80), fill = PAL[["orange"]], alpha = 0.25) +
  geom_line(data = fc_all, aes(Month, Forecast), colour = PAL[["orange"]], linewidth = 1, linetype = "dashed") +
  facet_wrap(~Product, scales = "free_y") + scale_y_continuous(labels = comma) +
  labs(title = "12-Month Forecast by Product", subtitle = "Best model chosen separately for each product",
       x = NULL, y = "Sales (INR)") + theme_sf()
save_plot(pp, "10_forecast_by_product.png", 10, 6)

# ---- 4. markdown report ---------------------------------------------------------------------------------
md_table <- function(d) {
  d <- as.data.frame(d)
  paste(c(paste0("| ", paste(names(d), collapse = " | "), " |"),
          paste0("|", paste(rep("---", ncol(d)), collapse = "|"), "|"),
          apply(d, 1, function(r) paste0("| ", paste(trimws(r), collapse = " | "), " |"))), collapse = "\n")
}
spec <- results$Total$descriptions[best_total]
tot12 <- sum(fc_total$Forecast); last12 <- sum(tail(monthly_total$Sales, 12))
snaive_rmse <- met_total$RMSE[met_total$Model == "SNaive"]; best_rmse <- met_total$RMSE[met_total$Model == best_total]
report <- c(
  "# Sales Forecasting for Small Business Using R - Results Report", "",
  sprintf("Generated automatically on %s.", format(Sys.Date(), "%d %B %Y")), "",
  "## 1. Accuracy of the models (hold-out test)", "",
  "Total monthly sales, models trained on earlier months and tested on the last 6 months.", "",
  md_table(met_out), "",
  sprintf("**Best model: %s** (%s), lowest RMSE among Moving Average, Exponential Smoothing and ARIMA. %s",
          best_total, spec,
          if (best_rmse < snaive_rmse) "It also beats the seasonal-naive benchmark."
          else "Note: the seasonal-naive benchmark is as good or better, so treat the forecasts with care."), "",
  "![Accuracy](figures/08_model_accuracy.png)", "",
  "## 2. Forecast for the next 12 months (total sales)", "",
  sprintf("Expected sales over the next 12 months: **INR %s**, compared with INR %s in the last 12 months (%+.1f%%).",
          money(tot12), money(last12), 100 * (tot12 / last12 - 1)), "",
  md_table(transform(fc_total, Month = format(Month, "%b %Y"))[, c("Month", "Forecast", "Lo80", "Hi80")]), "",
  "![Forecast](figures/09_forecast_next_12_months.png)", "",
  "## 3. Planning insights by product", "",
  md_table(plan[, c("Product", "Best_Model", "Expected_Growth_Percent", "Peak_Month",
                    "Next_3M_Forecast", "Recommended_3M_Stock_Budget")]), "",
  "*Recommended 3M stock budget = forecast for the next 3 months + a safety buffer (about 90% cover).*", "",
  "![By product](figures/10_forecast_by_product.png)", "",
  "## 4. How to use these results", "",
  "- Order stock for the next quarter using the *Recommended_3M_Stock_Budget* column.",
  "- Prepare extra stock and staff before each product's peak month.",
  "- Re-run the project every month with new sales data so the forecasts stay current.", "",
  "## 5. Limitations", "",
  "- Forecast accuracy depends on data quality and on future patterns resembling the past.",
  "- Only about three years of monthly data is available, so seasonal patterns are estimated from few cycles.",
  "- External events (price changes, new competitors, promotions) are not modelled.")
writeLines(report, "outputs/Sales_Forecast_Report.md")
cat("\nModule 3 complete. Report -> outputs/Sales_Forecast_Report.md\n")

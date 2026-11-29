# =============================================================================
# plots.R - plot/table builders shared by the dashboard (app.R) and the
# PowerPoint image exporter (R/04_module_images.R)
# =============================================================================
source("scripts/utils.R")

load_results <- function() {
  rd <- function(f) read.csv(f, stringsAsFactors = FALSE)
  bundle <- readRDS("outputs/models/backtest_results.rds")
  d <- list(
    clean   = rd("data/processed/clean_sales.csv"),
    mt      = rd("data/processed/monthly_total.csv"),
    mp      = rd("data/processed/monthly_by_product.csv"),
    cleaning = rd("outputs/tables/cleaning_log.csv"),
    overall  = rd("outputs/tables/descriptive_overall.csv"),
    by_prod  = rd("outputs/tables/descriptive_by_product.csv"),
    yearly   = rd("outputs/tables/yearly_growth.csv"),
    specs    = rd("outputs/tables/model_specifications_total.csv"),
    holdout  = rd("outputs/tables/backtest_forecasts_total.csv"),
    acc      = rd("outputs/tables/accuracy_total_sales.csv"),
    acc_prod = rd("outputs/tables/accuracy_by_product.csv"),
    fc_total = rd("outputs/tables/forecast_next_12_months_total.csv"),
    fc_prod  = rd("outputs/tables/forecast_next_12_months_by_product.csv"),
    plan     = rd("outputs/tables/planning_insights_by_product.csv"),
    bt       = bundle$results$Total)
  d$mt$Month <- as.Date(d$mt$Month); d$mp$Month <- as.Date(d$mp$Month)
  d$clean$Date <- as.Date(d$clean$Date)
  d$fc_total$Month <- as.Date(d$fc_total$Month); d$fc_prod$Month <- as.Date(d$fc_prod$Month)
  d$holdout$Month <- as.Date(d$holdout$Month)
  d$best <- d$acc$Model[d$acc$Model %in% c("MA","ES","ARIMA")][which.min(d$acc$RMSE[d$acc$Model %in% c("MA","ES","ARIMA")])]
  d
}

# ---------------- Module 1 ----------------
p_trend <- function(d) {
  m <- d$mt; m$MA3 <- rollmean(m$Sales, 3, fill = NA, align = "right")
  ggplot(m, aes(Month)) +
    geom_line(aes(y = Sales, colour = "Monthly sales"), linewidth = 0.9) +
    geom_line(aes(y = MA3, colour = "3-month moving average"), linewidth = 1.2, na.rm = TRUE) +
    scale_colour_manual(values = c("Monthly sales" = PAL[["grey"]], "3-month moving average" = PAL[["navy"]])) +
    scale_y_continuous(labels = comma) +
    labs(title = "Monthly Sales Trend", x = NULL, y = "Sales (INR)", colour = NULL) + theme_sf()
}
p_season <- function(d) {
  s <- d$clean %>% mutate(M = as.integer(format(Date, "%m")), Y = format(Date, "%Y")) %>%
    group_by(Y, M) %>% summarise(Sales = sum(Sales), .groups = "drop") %>%
    group_by(M) %>% summarise(Avg = mean(Sales), .groups = "drop")
  ggplot(s, aes(factor(M, labels = month.abb), Avg)) + geom_col(fill = PAL[["navy"]]) +
    scale_y_continuous(labels = comma) +
    labs(title = "Seasonality: Avg Sales by Month", x = NULL, y = "Avg monthly sales (INR)") + theme_sf()
}
p_weekday <- function(d) {
  w <- d$clean %>% mutate(wd = as.POSIXlt(Date)$wday) %>% group_by(wd, Date) %>%
    summarise(S = sum(Sales), .groups = "drop") %>% group_by(wd) %>% summarise(Avg = mean(S), .groups = "drop")
  ggplot(w, aes(factor(wd, levels = 0:6, labels = c("Sun","Mon","Tue","Wed","Thu","Fri","Sat")), Avg)) +
    geom_col(fill = PAL[["orange"]]) + scale_y_continuous(labels = comma) +
    labs(title = "Day-of-Week Pattern", x = NULL, y = "Avg daily sales (INR)") + theme_sf()
}
p_product <- function(d) {
  ggplot(d$mp, aes(Month, Sales, fill = Product)) + geom_area(alpha = 0.9) +
    scale_fill_manual(values = unname(PAL[c("navy", "orange", "green", "blue")])) +
    scale_y_continuous(labels = comma) +
    labs(title = "Sales Contribution by Product", x = NULL, y = "Sales (INR)", fill = NULL) + theme_sf()
}

# ---------------- Module 2 ----------------
p_backtest <- function(d) {
  bt <- d$bt
  long <- rbind(data.frame(Month = bt$test_months, Model = "MA", Forecast = bt$forecasts$MA),
                data.frame(Month = bt$test_months, Model = "ES", Forecast = bt$forecasts$ES),
                data.frame(Month = bt$test_months, Model = "ARIMA", Forecast = bt$forecasts$ARIMA))
  long$Month <- as.Date(long$Month)
  ggplot() +
    geom_line(data = d$mt, aes(Month, Sales), colour = PAL[["grey"]], linewidth = 1) +
    geom_line(data = long, aes(Month, Forecast, colour = Model), linewidth = 1.2, linetype = "dashed") +
    geom_point(data = long, aes(Month, Forecast, colour = Model), size = 2) +
    scale_colour_manual(values = c(MA = PAL[["green"]], ES = PAL[["orange"]], ARIMA = PAL[["navy"]])) +
    scale_y_continuous(labels = comma) +
    labs(title = "Model Forecasts vs Actual (Hold-out Period)",
         subtitle = "Grey = actual sales; dashed = forecasts", x = NULL, y = "Sales (INR)", colour = NULL) + theme_sf()
}

# ---------------- Module 3 ----------------
p_accuracy <- function(d) {
  m <- d$acc
  long <- data.frame(Model = rep(m$Model, 2), Metric = rep(c("MAE", "RMSE"), each = nrow(m)),
                     Value = c(m$MAE, m$RMSE))
  ggplot(long, aes(factor(Model, levels = c("MA", "ES", "ARIMA", "SNaive")), Value, fill = Metric)) +
    geom_col(position = position_dodge(0.8), width = 0.7) +
    geom_text(aes(label = comma(round(Value))), position = position_dodge(0.8), vjust = -0.4, size = 3) +
    scale_fill_manual(values = c(MAE = PAL[["navy"]], RMSE = PAL[["orange"]])) +
    scale_y_continuous(labels = comma, expand = expansion(mult = c(0, 0.12))) +
    labs(title = "Forecast Error by Model (lower is better)", x = NULL, y = "Error (INR)", fill = NULL) + theme_sf()
}
p_forecast <- function(hist_df, fc, title = "12-Month Sales Forecast") {
  g <- ggplot()
  if (all(c("Lo95", "Hi95") %in% names(fc)))
    g <- g + geom_ribbon(data = fc, aes(Month, ymin = Lo95, ymax = Hi95), fill = PAL[["orange"]], alpha = 0.18) +
      geom_ribbon(data = fc, aes(Month, ymin = Lo80, ymax = Hi80), fill = PAL[["orange"]], alpha = 0.28)
  g + geom_line(data = hist_df, aes(Month, Sales), colour = PAL[["navy"]], linewidth = 1) +
    geom_line(data = fc, aes(Month, Forecast), colour = PAL[["orange"]], linewidth = 1.3, linetype = "dashed") +
    geom_point(data = fc, aes(Month, Forecast), colour = PAL[["orange"]], size = 2) +
    scale_y_continuous(labels = comma) +
    labs(title = title, subtitle = "Dark band = 80% interval, light band = 95% interval", x = NULL, y = "Sales (INR)") + theme_sf()
}
p_total_forecast <- function(d) p_forecast(d$mt[, c("Month", "Sales")], d$fc_total,
                                           sprintf("12-Month Sales Forecast (%s model)", d$best))
p_byproduct <- function(d) {
  ggplot() +
    geom_line(data = d$mp, aes(Month, Sales), colour = PAL[["navy"]], linewidth = 0.8) +
    geom_ribbon(data = d$fc_prod, aes(Month, ymin = pmax(Lo80, 0), ymax = Hi80), fill = PAL[["orange"]], alpha = 0.25) +
    geom_line(data = d$fc_prod, aes(Month, Forecast), colour = PAL[["orange"]], linewidth = 1, linetype = "dashed") +
    facet_wrap(~Product, scales = "free_y") + scale_y_continuous(labels = comma) +
    labs(title = "12-Month Forecast by Product", x = NULL, y = "Sales (INR)") + theme_sf()
}

# ---------------- tables for images ----------------
fmt_df <- function(df) {
  df[] <- lapply(df, function(x) if (is.numeric(x)) format(round(x, if (max(abs(x), na.rm = TRUE) >= 1000) 0 else 2),
                                                          big.mark = ",", trim = TRUE) else as.character(x))
  df
}
tbl_panel <- function(title, df, cex = 0.8) {
  cex <- cex * 1.45   # larger text so tables stay readable on a slide
  th <- gridExtra::ttheme_default(
    base_size = 10,
    core = list(fg_params = list(cex = cex), bg_params = list(fill = c("white", "#EAF0F8"), col = "#C9D6E8")),
    colhead = list(fg_params = list(col = "white", fontface = "bold", cex = cex), bg_params = list(fill = PAL[["navy"]], col = "white")))
  tg <- gridExtra::tableGrob(fmt_df(df), rows = NULL, theme = th)
  tg$vp <- grid::viewport(x = 0.02, y = 1, just = c("left", "top"),
                          width = sum(tg$widths), height = sum(tg$heights))
  gridExtra::arrangeGrob(grid::textGrob(title, x = 0.02, hjust = 0, gp = grid::gpar(fontface = "bold", col = PAL[["navy"]], fontsize = 14)),
                         tg, ncol = 1, heights = grid::unit.c(grid::unit(1, "cm"), grid::unit(1, "null")))
}

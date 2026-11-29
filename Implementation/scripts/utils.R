# =============================================================================
# utils.R  -  shared helpers for the Sales Forecasting project
# Run every script from the PROJECT ROOT folder (e.g. Rscript main.R)
# =============================================================================
suppressPackageStartupMessages({
  library(forecast)
  library(ggplot2)
  library(dplyr)
  library(zoo)
  library(scales)
})

for (d in c("data/processed", "outputs/figures", "outputs/tables", "outputs/models"))
  if (!dir.exists(d)) dir.create(d, recursive = TRUE)

PAL <- c(navy = "#1F4E79", orange = "#ED7D31", green = "#2E7D32",
         grey = "#7F7F7F", blue = "#4472C4")

theme_sf <- function() {
  theme_minimal(base_size = 12) +
    theme(plot.title = element_text(face = "bold", colour = PAL[["navy"]]),
          plot.subtitle = element_text(colour = PAL[["grey"]]),
          panel.grid.minor = element_blank(),
          legend.position = "bottom")
}

save_plot <- function(p, name, w = 9, h = 5) {
  ggsave(file.path("outputs/figures", name), p, width = w, height = h, dpi = 150, bg = "white")
}

# ---- accuracy metrics --------------------------------------------------------
mae  <- function(actual, pred) mean(abs(actual - pred))
rmse <- function(actual, pred) sqrt(mean((actual - pred)^2))
mape <- function(actual, pred) mean(abs((actual - pred) / actual)) * 100

# ---- time-series helpers -----------------------------------------------------
to_ts <- function(months, values) {
  months <- as.Date(months)
  ts(values, start = c(as.integer(format(months[1], "%Y")),
                       as.integer(format(months[1], "%m"))), frequency = 12)
}

# Moving Average forecast: the next value is the mean of the last k values,
# applied recursively for multi-step horizons.
ma_forecast <- function(y, h, k = 3) {
  x <- as.numeric(y); out <- numeric(h)
  for (i in seq_len(h)) { out[i] <- mean(tail(x, k)); x <- c(x, out[i]) }
  out
}

# Fit all candidate models on series y and forecast h steps ahead.
fit_all_models <- function(y, h, k = 3) {
  ets_fit   <- ets(y)
  arima_fit <- auto.arima(y, seasonal = TRUE, stepwise = FALSE, approximation = FALSE)
  ord <- arimaorder(arima_fit)
  arima_name <- if (length(ord) == 7)
    sprintf("ARIMA(%d,%d,%d)(%d,%d,%d)[%d]", ord[1], ord[2], ord[3], ord[4], ord[5], ord[6], ord[7])
  else sprintf("ARIMA(%d,%d,%d)", ord[1], ord[2], ord[3])
  list(
    forecasts = list(
      MA     = ma_forecast(y, h, k),
      ES     = as.numeric(forecast(ets_fit, h = h)$mean),
      ARIMA  = as.numeric(forecast(arima_fit, h = h)$mean),
      SNaive = as.numeric(snaive(y, h = h)$mean)),
    fits = list(ES = ets_fit, ARIMA = arima_fit),
    descriptions = c(MA = sprintf("%d-month moving average", k),
                     ES = paste("ETS", ets_fit$method),
                     ARIMA = arima_name,
                     SNaive = "Seasonal naive (benchmark)"))
}

money <- function(x) format(round(x), big.mark = ",", scientific = FALSE, trim = TRUE)

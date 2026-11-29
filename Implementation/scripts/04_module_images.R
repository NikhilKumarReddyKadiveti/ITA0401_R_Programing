# =============================================================================
# 04_module_images.R - exports one presentation-ready image per module
#   outputs/ppt_images/Module1_Sales_Data_Analysis.png
#   outputs/ppt_images/Module2_Sales_Forecasting.png
#   outputs/ppt_images/Module3_Results_Evaluation.png
# All are 16:10 images (2490 x 1500 px) with white background.
# =============================================================================
source("scripts/plots.R")
cat("\n=== EXPORTING MODULE IMAGES FOR POWERPOINT ===\n")
dir.create("outputs/ppt_images", showWarnings = FALSE, recursive = TRUE)
d <- load_results()

banner <- function(txt) {
  grid::grobTree(grid::rectGrob(gp = grid::gpar(fill = PAL[["navy"]], col = NA)),
                 grid::textGrob(txt, gp = grid::gpar(col = "white", fontface = "bold", fontsize = 22)))
}
export_panel <- function(file, title, grobs, layout, heights = rep(1, nrow(layout))) {
  body <- gridExtra::arrangeGrob(grobs = grobs, layout_matrix = layout, heights = grid::unit(heights, "null"))
  full <- gridExtra::arrangeGrob(banner(title), body, ncol = 1,
                                 heights = grid::unit.c(grid::unit(1.6, "cm"), grid::unit(1, "null")))
  ggsave(file.path("outputs/ppt_images", file), full, width = 16.6, height = 10, dpi = 150, bg = "white")
  cat("  saved", file, "\n")
}

# ---- Module 1 ----
export_panel("Module1_Sales_Data_Analysis.png", "MODULE 1 - SALES DATA ANALYSIS",
  list(ggplotGrob(p_trend(d)), ggplotGrob(p_season(d)), ggplotGrob(p_weekday(d)),
       ggplotGrob(p_product(d)),
       tbl_panel("Sales by Product", d$by_prod[, c("Product", "Total_Sales", "Units_Sold", "Share_Percent")], 0.85),
       tbl_panel("Data Cleaning Summary", d$cleaning, 0.85)),
  rbind(c(1, 2, 3), c(4, 5, 6)), heights = c(1, 1))

# ---- Module 2 ----
rm_tbl <- d$acc_prod[d$acc_prod$Model %in% c("MA", "ES", "ARIMA"), c("Series", "Model", "RMSE")]
rm_wide <- reshape(rm_tbl, idvar = "Series", timevar = "Model", direction = "wide")
names(rm_wide) <- sub("RMSE.", "", names(rm_wide)); rm_wide <- rm_wide[, c("Series", "MA", "ES", "ARIMA")]
export_panel("Module2_Sales_Forecasting.png", "MODULE 2 - SALES FORECASTING (MA | ES | ARIMA)",
  list(ggplotGrob(p_backtest(d)),
       tbl_panel("Models Fitted", d$specs, 0.9),
       tbl_panel("Hold-out Forecasts (last 6 months)", d$holdout %>% mutate(Month = format(Month, "%b %Y")), 0.85),
       tbl_panel("RMSE by Product (INR)", rm_wide, 0.9)),
  rbind(c(1, 1, 2), c(3, 3, 4)), heights = c(1.7, 1))

# ---- Module 3 ----
plan_t <- d$plan[, c("Product", "Best_Model", "Expected_Growth_Percent", "Peak_Month", "Recommended_3M_Stock_Budget")]
names(plan_t) <- c("Product", "Model", "Growth %", "Peak", "3M Stock Budget")
export_panel("Module3_Results_Evaluation.png", "MODULE 3 - RESULTS & EVALUATION (MAE | RMSE | FORECAST)",
  list(ggplotGrob(p_accuracy(d)), ggplotGrob(p_total_forecast(d)),
       ggplotGrob(p_byproduct(d)), tbl_panel("Planning Insights", plan_t, 0.72)),
  rbind(c(1, 2, 2), c(3, 3, 4)), heights = c(1, 1.1))

cat("Module images saved in outputs/ppt_images/\n")

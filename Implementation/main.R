# =============================================================================
# main.R - runs the complete Sales Forecasting pipeline
# Usage (from the project root):   Rscript main.R
# =============================================================================
cat("SALES FORECASTING FOR SMALL BUSINESS USING R\n")
if (!file.exists("data/sales_data.csv")) source("scripts/00_generate_sample_data.R")
source("scripts/01_data_analysis.R")
source("scripts/02_forecasting.R")
source("scripts/03_evaluation.R")
source("scripts/04_module_images.R")
cat("\nPipeline finished. Open outputs/Sales_Forecast_Report.md and outputs/figures/\n")

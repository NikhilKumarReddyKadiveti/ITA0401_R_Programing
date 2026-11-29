# Sales Forecasting for Small Business Using R

**SDG 8 – Decent Work and Economic Growth** · Capstone Project  
Team: Nikhil Kumar Reddy Kadiveti (192425031) · D. Rakshith (192312607) · C. Balaji (192425052)

A complete, reproducible R pipeline that turns a small shop's historical sales into
forecasts and stock-planning advice. It follows the three project modules:

| Module | Script | Owner | What it does |
|---|---|---|---|
| 1 – Sales Data Analysis | `scripts/01_data_analysis.R` | Nikhil Kumar Reddy Kadiveti | Cleans data, descriptive statistics, trend / seasonality plots, monthly aggregation |
| 2 – Sales Forecasting | `scripts/02_forecasting.R` | D. Rakshith | Moving Average, Exponential Smoothing (ETS), ARIMA (+ seasonal-naive benchmark) with a hold-out back-test |
| 3 – Results & Evaluation | `scripts/03_evaluation.R` | C. Balaji | MAE / RMSE / MAPE, best-model choice, 12-month forecast, planning insights, auto-generated report |

## Quick start
```bash
Rscript install_packages.R   # once: forecast, ggplot2, dplyr, zoo, scales
Rscript main.R               # run from the project root; takes under a minute
```
Then open `outputs/Sales_Forecast_Report.md`, `outputs/figures/` and `outputs/tables/`.

## Interactive dashboard (R Shiny)
```bash
Rscript run_app.R            # opens the dashboard in your browser
```
(or open `app.R` in RStudio and click **Run App**). Tabs:
- **Overview** - key numbers (total sales, growth, best model, next-12-month forecast) + trend and forecast charts
- **Module 1 / 2 / 3** - the charts and tables of each module; every chart has a *Download PNG* button
- **Forecast Studio** - pick a product, a model (ES / ARIMA / MA) and a horizon (3-24 months) and get a live forecast with a CSV / PNG download
- **Data & Upload** - upload your own sales CSV and re-run the whole analysis, or reset to the sample data

## Images for PowerPoint
`Rscript main.R` (or `Rscript scripts/04_module_images.R`) creates one 16:10 image per module in `outputs/ppt_images/`:
`Module1_Sales_Data_Analysis.png`, `Module2_Sales_Forecasting.png`, `Module3_Results_Evaluation.png`.
Insert them with *Insert > Pictures*. For screenshots of the dashboard itself, run the app and use your screen-capture tool.
In RStudio: open the folder as a project, then `source("main.R")`.

## Folder structure
```
sales_forecasting_r/
├── main.R                      run the whole pipeline
├── app.R / run_app.R           R Shiny dashboard
├── install_packages.R
├── scripts/
│   ├── utils.R                 shared helpers, metrics, model wrapper
│   ├── plots.R                 plot/table builders (dashboard + images)
│   ├── 00_generate_sample_data.R   builds the SAMPLE dataset
│   ├── 01_data_analysis.R      Module 1
│   ├── 02_forecasting.R        Module 2
│   ├── 03_evaluation.R         Module 3
│   └── 04_module_images.R      exports the 3 PowerPoint images
├── data/
│   ├── sales_data.csv          input (sample, synthetic)
│   └── processed/              cleaned data + monthly series
└── outputs/
    ├── Sales_Forecast_Report.md
    ├── ppt_images/             3 module images for the presentation
    ├── figures/                10 charts (PNG)
    ├── tables/                 11 result tables (CSV)
    └── models/                 back-test results (RDS)
```

## Using your own data
Replace `data/sales_data.csv` with real records using these columns:
`Date (YYYY-MM-DD), Product, Category, Unit_Price, Quantity, Sales`. Keep at least
**3 years** of data so the seasonal models have enough history, then run `Rscript main.R`.
> The bundled dataset is **synthetic** (a made-up shop with 4 product groups, Jan 2022–Dec 2024),
> generated so the project runs out of the box. State this clearly in your report and
> replace it with real sales data if you have it.

## Method
1. **Cleaning** – remove duplicates, impute missing quantities (product × weekday median), cap extreme values (Q3 + 3×IQR), recompute sales.
2. **Analysis** – descriptive statistics, yearly growth, monthly trend with 3-month moving average, seasonality, weekday pattern, product contribution, STL decomposition.
3. **Models** – *Moving Average* (3-month, recursive), *Exponential Smoothing* (`forecast::ets`, automatic error/trend/season selection), *ARIMA* (`forecast::auto.arima`, seasonal), plus a *seasonal-naive* benchmark.
4. **Evaluation** – train on all months except the last 6, forecast those 6, compare with actuals using **MAE**, **RMSE** (and MAPE). Best model = lowest RMSE among MA / ES / ARIMA.
5. **Planning** – the best model (re-fitted on all data) forecasts the next 12 months with 80 % / 95 % intervals, overall and per product. Stock budget = next-3-month forecast + safety buffer (~90 % cover).

## Results on the sample data
| Model | MAE | RMSE | MAPE |
|---|---|---|---|
| Moving Average | 65,611 | 69,942 | 11.8 % |
| **Exponential Smoothing (ETS M,A,M)** | **11,239** | **14,053** | **1.9 %** |
| ARIMA(0,1,1)(0,1,0)[12] | 16,379 | 19,167 | 3.0 % |
| Seasonal naive (benchmark) | 80,431 | 82,254 | 14.0 % |

Moving Average is weakest because it ignores trend and seasonality. Exponential Smoothing
is best on the sample data; ARIMA is close behind. These numbers describe the **synthetic**
data and will change with real data.

## Output files
- Figures: monthly trend, seasonality, weekday pattern, product contribution, STL decomposition, daily sales, hold-out forecasts, model accuracy, 12-month forecast, forecast by product.
- Tables: cleaning log, descriptive statistics, yearly growth, model specifications, accuracy (total and per product), 12-month forecasts, planning insights.

## Limitations
Forecasts assume future patterns resemble the past; about three years of monthly data gives few seasonal cycles; promotions, price changes and competitors are not modelled.

## References
Hyndman & Athanasopoulos (2021), *Forecasting: Principles and Practice* (3rd ed.), OTexts · Hyndman & Khandakar (2008), *Automatic time series forecasting: the forecast package for R*, J. Statistical Software 27(3) · Hyndman & Koehler (2006), *Another look at measures of forecast accuracy*, Int. J. Forecasting 22(4) · Box et al. (2015), *Time Series Analysis: Forecasting and Control* (5th ed.), Wiley.

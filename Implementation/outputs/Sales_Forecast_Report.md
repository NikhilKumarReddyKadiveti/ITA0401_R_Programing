# Sales Forecasting for Small Business Using R - Results Report

Generated automatically on 29 November 2026.

## 1. Accuracy of the models (hold-out test)

Total monthly sales, models trained on earlier months and tested on the last 6 months.

| Model | MAE | RMSE | MAPE | Rank_by_RMSE |
|---|---|---|---|---|
| MA | 65610.68 | 69942.38 | 11.79 | 3 |
| ES | 11238.76 | 14053.30 | 1.86 | 1 |
| ARIMA | 16378.56 | 19166.75 | 3.02 | 2 |
| SNaive | 80431.17 | 82253.62 | 13.98 | 4 |

**Best model: ES** (ETS ETS(M,A,M)), lowest RMSE among Moving Average, Exponential Smoothing and ARIMA. It also beats the seasonal-naive benchmark.

![Accuracy](figures/08_model_accuracy.png)

## 2. Forecast for the next 12 months (total sales)

Expected sales over the next 12 months: **INR 7,705,456**, compared with INR 6,871,035 in the last 12 months (+12.1%).

| Month | Forecast | Lo80 | Hi80 |
|---|---|---|---|
| Jan 2025 | 666281 | 647454 | 685108 |
| Feb 2025 | 574496 | 555549 | 593443 |
| Mar 2025 | 674566 | 648713 | 700419 |
| Apr 2025 | 666523 | 637094 | 695953 |
| May 2025 | 689903 | 655158 | 724649 |
| Jun 2025 | 646074 | 609328 | 682819 |
| Jul 2025 | 621546 | 581995 | 661097 |
| Aug 2025 | 578461 | 537626 | 619297 |
| Sep 2025 | 536765 | 495047 | 578483 |
| Oct 2025 | 724939 | 663328 | 786550 |
| Nov 2025 | 719845 | 653350 | 786339 |
| Dec 2025 | 606057 | 545536 | 666577 |

![Forecast](figures/09_forecast_next_12_months.png)

## 3. Planning insights by product

| Product | Best_Model | Expected_Growth_Percent | Peak_Month | Next_3M_Forecast | Recommended_3M_Stock_Budget |
|---|---|---|---|---|---|
| Beverages | ARIMA | 14.7 | May 2025 | 397419 | 409643 |
| Household | ARIMA | 9.2 | Oct 2025 | 376020 | 387621 |
| Snacks | ES | 19.1 | Oct 2025 | 417719 | 427784 |
| Staples | ARIMA | 10.1 | Nov 2025 | 713173 | 738591 |

*Recommended 3M stock budget = forecast for the next 3 months + a safety buffer (about 90% cover).*

![By product](figures/10_forecast_by_product.png)

## 4. How to use these results

- Order stock for the next quarter using the *Recommended_3M_Stock_Budget* column.
- Prepare extra stock and staff before each product's peak month.
- Re-run the project every month with new sales data so the forecasts stay current.

## 5. Limitations

- Forecast accuracy depends on data quality and on future patterns resembling the past.
- Only about three years of monthly data is available, so seasonal patterns are estimated from few cycles.
- External events (price changes, new competitors, promotions) are not modelled.

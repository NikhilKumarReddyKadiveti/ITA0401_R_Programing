# =============================================================================
# app.R - interactive dashboard (R Shiny) for the Sales Forecasting project
# Run from the project root:   Rscript -e "shiny::runApp('app.R')"
#                         or   click "Run App" in RStudio
# =============================================================================
library(shiny)
library(shinydashboard)
library(DT)
source("scripts/plots.R")

# make sure results exist (first run builds them from the sample data)
if (!file.exists("outputs/models/backtest_results.rds")) {
  if (!file.exists("data/sales_data.csv")) source("scripts/00_generate_sample_data.R")
  invisible(capture.output({ source("scripts/01_data_analysis.R"); source("scripts/02_forecasting.R"); source("scripts/03_evaluation.R") }))
}
if (!file.exists("data/sales_data_sample.csv")) file.copy("data/sales_data.csv", "data/sales_data_sample.csv")

# plot registry: id -> (title, builder, width, height)
PLOTS <- list(
  trend    = list("Monthly sales trend",        function(d, i) p_trend(d)),
  season   = list("Seasonality by month",       function(d, i) p_season(d)),
  weekday  = list("Day-of-week pattern",        function(d, i) p_weekday(d)),
  product  = list("Product contribution",       function(d, i) p_product(d)),
  backtest = list("Models vs actual (hold-out)", function(d, i) p_backtest(d)),
  accuracy = list("Model accuracy (MAE / RMSE)", function(d, i) p_accuracy(d)),
  fctotal  = list("12-month forecast",          function(d, i) p_total_forecast(d)),
  fcprod   = list("Forecast by product",        function(d, i) p_byproduct(d)))

plot_box <- function(id, width = 6, height = "340px") {
  box(title = PLOTS[[id]][[1]], width = width, solidHeader = TRUE, status = "primary",
      plotOutput(paste0("plot_", id), height = height),
      downloadButton(paste0("dl_", id), "Download PNG", class = "btn-xs"))
}

ui <- dashboardPage(
  skin = "blue",
  dashboardHeader(title = "Sales Forecasting | SDG 8", titleWidth = 300),
  dashboardSidebar(width = 300, sidebarMenu(id = "tabs",
    menuItem("Overview", tabName = "overview", icon = icon("gauge")),
    menuItem("Module 1: Data Analysis", tabName = "m1", icon = icon("chart-line")),
    menuItem("Module 2: Forecasting", tabName = "m2", icon = icon("wand-magic-sparkles")),
    menuItem("Module 3: Results & Evaluation", tabName = "m3", icon = icon("bullseye")),
    menuItem("Forecast Studio (interactive)", tabName = "studio", icon = icon("sliders")),
    menuItem("Data & Upload", tabName = "data", icon = icon("database")))),
  dashboardBody(
    tags$head(tags$style(HTML(".skin-blue .main-header .navbar,.skin-blue .main-header .logo{background-color:#1F4E79}
      .skin-blue .main-header .logo:hover{background-color:#1F4E79}.box.box-solid.box-primary>.box-header{background:#1F4E79}
      .box.box-solid.box-primary{border-color:#1F4E79}"))),
    tabItems(
      tabItem("overview",
        fluidRow(valueBoxOutput("vb_total", 3), valueBoxOutput("vb_growth", 3),
                 valueBoxOutput("vb_best", 3), valueBoxOutput("vb_next", 3)),
        fluidRow(plot_box("trend"), plot_box("fctotal")),
        fluidRow(box(title = "Project summary", width = 12, solidHeader = TRUE, status = "primary",
          p("This dashboard shows the results of the project ", strong("Sales Forecasting for Small Business Using R"),
            " (SDG 8: Decent Work and Economic Growth). Use the menu to open each module's results, or the ",
            strong("Forecast Studio"), " to build your own forecast."),
          tags$ul(tags$li(strong("Module 1"), " - clean the data, explore trends and seasonality"),
                  tags$li(strong("Module 2"), " - Moving Average, Exponential Smoothing and ARIMA forecasts"),
                  tags$li(strong("Module 3"), " - MAE / RMSE evaluation, 12-month forecast and planning insights"))))),
      tabItem("m1",
        fluidRow(plot_box("trend"), plot_box("season")),
        fluidRow(plot_box("weekday"), plot_box("product")),
        fluidRow(box(title = "Data cleaning summary", width = 4, solidHeader = TRUE, status = "primary", DTOutput("t_cleaning")),
                 box(title = "Sales by product", width = 8, solidHeader = TRUE, status = "primary", DTOutput("t_byprod"))),
        fluidRow(box(title = "Year-on-year growth", width = 6, solidHeader = TRUE, status = "primary", DTOutput("t_yearly")),
                 box(title = "Overall statistics", width = 6, solidHeader = TRUE, status = "primary", DTOutput("t_overall")))),
      tabItem("m2",
        fluidRow(plot_box("backtest", 12, "400px")),
        fluidRow(box(title = "Models fitted", width = 5, solidHeader = TRUE, status = "primary", DTOutput("t_specs")),
                 box(title = "Hold-out forecasts vs actual (last 6 months)", width = 7, solidHeader = TRUE, status = "primary", DTOutput("t_holdout")))),
      tabItem("m3",
        fluidRow(plot_box("accuracy"), plot_box("fctotal")),
        fluidRow(plot_box("fcprod", 12, "420px")),
        fluidRow(box(title = "Accuracy of each model (total sales)", width = 6, solidHeader = TRUE, status = "primary", DTOutput("t_acc")),
                 box(title = "Planning insights by product", width = 6, solidHeader = TRUE, status = "primary", DTOutput("t_plan"))),
        fluidRow(box(title = "Next 12 months forecast (total sales)", width = 12, solidHeader = TRUE, status = "primary",
                     DTOutput("t_fc"), br(), downloadButton("dl_fc_csv", "Download forecast CSV", class = "btn-xs")))),
      tabItem("studio",
        fluidRow(
          box(title = "Choose settings", width = 3, solidHeader = TRUE, status = "primary",
              selectInput("st_series", "Series", c("Total sales", "Staples", "Snacks", "Beverages", "Household")),
              selectInput("st_model", "Model", c("Exponential Smoothing (ES)" = "ES", "ARIMA" = "ARIMA", "Moving Average (MA)" = "MA")),
              sliderInput("st_h", "Months to forecast", 3, 24, 12, step = 1),
              conditionalPanel("input.st_model == 'MA'", sliderInput("st_k", "Moving-average window (months)", 2, 12, 3, step = 1)),
              helpText("Forecast bands (80% / 95%) are shown for ES and ARIMA.")),
          box(title = "Your forecast", width = 9, solidHeader = TRUE, status = "primary",
              plotOutput("st_plot", height = "380px"),
              downloadButton("st_dl_png", "Download PNG", class = "btn-xs"),
              downloadButton("st_dl_csv", "Download CSV", class = "btn-xs"))),
        fluidRow(box(title = "Forecast values", width = 12, solidHeader = TRUE, status = "primary", DTOutput("st_table")))),
      tabItem("data",
        fluidRow(box(title = "Use your own sales data", width = 5, solidHeader = TRUE, status = "primary",
          p("Upload a CSV with columns: ", code("Date, Product, Category, Unit_Price, Quantity, Sales"),
            ". Keep at least 3 years of data. Dates must be YYYY-MM-DD."),
          fileInput("upload", "Choose CSV file", accept = ".csv"),
          actionButton("run_new", "Run analysis on uploaded data", class = "btn-primary"),
          actionButton("reset", "Reset to sample data"), br(), br(), verbatimTextOutput("status")),
          box(title = "Cleaned data (first rows)", width = 7, solidHeader = TRUE, status = "primary", DTOutput("t_clean")))))))

server <- function(input, output, session) {
  rv <- reactiveValues(d = load_results(), msg = "Using the sample (synthetic) dataset.")

  # ---------- plots + downloads ----------
  for (id in names(PLOTS)) local({
    id <- id; builder <- PLOTS[[id]][[2]]
    output[[paste0("plot_", id)]] <- renderPlot(builder(rv$d, id), res = 96)
    output[[paste0("dl_", id)]] <- downloadHandler(
      filename = function() paste0("sales_", id, ".png"),
      content = function(file) ggsave(file, builder(rv$d, id), width = 10, height = 6, dpi = 150, bg = "white"))
  })

  # ---------- value boxes ----------
  output$vb_total <- renderValueBox(valueBox(paste0("INR ", format(round(sum(rv$d$mt$Sales) / 1e6, 2)), " M"),
                                             "Total sales in data", icon = icon("indian-rupee-sign"), color = "blue"))
  output$vb_growth <- renderValueBox({
    y <- rv$d$yearly; g <- tail(y$Growth_Percent[!is.na(y$Growth_Percent)], 1)
    valueBox(paste0(g, " %"), "Latest year-on-year growth", icon = icon("arrow-trend-up"), color = "green") })
  output$vb_best <- renderValueBox({
    a <- rv$d$acc[rv$d$acc$Model == rv$d$best, ]
    valueBox(rv$d$best, paste0("Best model (MAPE ", round(a$MAPE, 1), " %)"), icon = icon("trophy"), color = "yellow") })
  output$vb_next <- renderValueBox({
    nxt <- sum(rv$d$fc_total$Forecast); last <- sum(tail(rv$d$mt$Sales, 12))
    valueBox(paste0("INR ", format(round(nxt / 1e6, 2)), " M"),
             sprintf("Next 12 months forecast (%+.1f%%)", 100 * (nxt / last - 1)), icon = icon("chart-line"), color = "orange") })

  # ---------- tables ----------
  dt <- function(x, n = 10) datatable(x, rownames = FALSE, options = list(dom = "tp", pageLength = n, scrollX = TRUE))
  output$t_cleaning <- renderDT(dt(rv$d$cleaning, 10))
  output$t_byprod   <- renderDT(dt(rv$d$by_prod))
  output$t_yearly   <- renderDT(dt(rv$d$yearly))
  output$t_overall  <- renderDT(dt(rv$d$overall, 10))
  output$t_specs    <- renderDT(dt(rv$d$specs))
  output$t_holdout  <- renderDT(dt(transform(rv$d$holdout, Month = format(Month, "%b %Y"))))
  output$t_acc      <- renderDT(dt(rv$d$acc))
  output$t_plan     <- renderDT(dt(rv$d$plan))
  output$t_fc       <- renderDT(dt(transform(rv$d$fc_total, Month = format(Month, "%b %Y")), 12))
  output$t_clean    <- renderDT(dt(head(rv$d$clean, 200), 8))
  output$dl_fc_csv  <- downloadHandler("forecast_next_12_months.csv", function(f) write.csv(rv$d$fc_total, f, row.names = FALSE))

  # ---------- Forecast Studio ----------
  studio <- reactive({
    d <- rv$d
    s <- if (input$st_series == "Total sales") d$mt[, c("Month", "Sales")] else
      d$mp[d$mp$Product == input$st_series, c("Month", "Sales")]
    y <- to_ts(s$Month, s$Sales); h <- input$st_h
    fut <- seq(max(s$Month), by = "month", length.out = h + 1)[-1]
    if (input$st_model == "MA") {
      f <- ma_forecast(y, h, input$st_k); fc <- data.frame(Month = fut, Forecast = f)
    } else {
      fit <- if (input$st_model == "ES") ets(y) else auto.arima(y, seasonal = TRUE)
      o <- forecast(fit, h = h, level = c(80, 95))
      fc <- data.frame(Month = fut, Forecast = as.numeric(o$mean), Lo80 = as.numeric(o$lower[, 1]), Hi80 = as.numeric(o$upper[, 1]),
                       Lo95 = as.numeric(o$lower[, 2]), Hi95 = as.numeric(o$upper[, 2]))
    }
    list(hist = s, fc = fc, title = sprintf("%s: %d-month forecast (%s)", input$st_series, h, input$st_model))
  })
  output$st_plot  <- renderPlot(p_forecast(studio()$hist, studio()$fc, studio()$title), res = 96)
  output$st_table <- renderDT(dt(transform(studio()$fc, Month = format(Month, "%b %Y")) %>% mutate(across(where(is.numeric), round)), 12))
  output$st_dl_png <- downloadHandler("my_forecast.png", function(f)
    ggsave(f, p_forecast(studio()$hist, studio()$fc, studio()$title), width = 10, height = 6, dpi = 150, bg = "white"))
  output$st_dl_csv <- downloadHandler("my_forecast.csv", function(f) write.csv(studio()$fc, f, row.names = FALSE))

  # ---------- upload / re-run ----------
  run_pipeline <- function() {
    withProgress(message = "Running analysis...", value = 0.1, {
      for (s in c("scripts/01_data_analysis.R", "scripts/02_forecasting.R", "scripts/03_evaluation.R")) {
        capture.output(source(s, local = new.env())); incProgress(0.3)
      }
      try(capture.output(source("scripts/04_module_images.R", local = new.env())), silent = TRUE)
    })
    rv$d <- load_results()
  }
  observeEvent(input$run_new, {
    req(input$upload)
    new <- tryCatch(read.csv(input$upload$datapath, stringsAsFactors = FALSE), error = function(e) NULL)
    need <- c("Date", "Product", "Category", "Unit_Price", "Quantity", "Sales")
    if (is.null(new) || !all(need %in% names(new))) { rv$msg <- paste("Upload failed. Required columns:", paste(need, collapse = ", ")); return() }
    write.csv(new, "data/sales_data.csv", row.names = FALSE)
    ok <- tryCatch({ run_pipeline(); TRUE }, error = function(e) { rv$msg <- paste("Analysis failed:", conditionMessage(e)); FALSE })
    if (ok) rv$msg <- sprintf("Done. Analysed %d uploaded rows.", nrow(new))
  })
  observeEvent(input$reset, {
    file.copy("data/sales_data_sample.csv", "data/sales_data.csv", overwrite = TRUE)
    run_pipeline(); rv$msg <- "Reset to the sample (synthetic) dataset."
  })
  output$status <- renderText(rv$msg)
}

shinyApp(ui, server)

# Run once:  Rscript install_packages.R
pkgs <- c("forecast", "ggplot2", "dplyr", "zoo", "scales", "gridExtra", "shiny", "shinydashboard", "DT")
missing <- pkgs[!sapply(pkgs, requireNamespace, quietly = TRUE)]
if (length(missing)) install.packages(missing, repos = "https://cloud.r-project.org")
cat("All required packages are installed.\n")

# Experiment 16: Explore USArrests dataset & visualizations
data(USArrests)

cat("--- Summary Statistics of USArrests ---\n")
print(summary(USArrests))

# State with largest Rape arrests
max_rape_state <- rownames(USArrests)[which.max(USArrests$Rape)]
cat("\nState with largest Rape arrests:", max_rape_state, "(", max(USArrests$Rape), ")\n")

# Max & Min Murder rates
cat("Max Murder rate:", max(USArrests$Murder), "in", rownames(USArrests)[which.max(USArrests$Murder)], "\n")
cat("Min Murder rate:", min(USArrests$Murder), "in", rownames(USArrests)[which.min(USArrests$Murder)], "\n")

# Correlation matrix among features
cat("\n--- Correlation Matrix ---\n")
print(round(cor(USArrests), 3))

# States above median Assault arrests AND in bottom 25% for Murder
med_assault <- median(USArrests$Assault)
q25_murder <- quantile(USArrests$Murder, 0.25)
filtered_states <- subset(USArrests, Assault > med_assault & Murder <= q25_murder)
cat("\n--- States Above Median Assault & Bottom 25% Murder ---\n")
print(filtered_states)

# Visualizations: Histogram, Density, Scatterplot, Bar Graph
png("Exp16_USArrests_Plots.png", width = 1200, height = 900, res = 130)
par(mfrow = c(2, 2))

hist(USArrests$Murder, col = "steelblue", main = "Histogram of Murder Rates", xlab = "Murder Arrests (per 100k)")
plot(density(USArrests$Assault), col = "darkred", lwd = 2, main = "Density Plot of Assault Arrests", xlab = "Assault Arrests")
plot(USArrests$UrbanPop, USArrests$Rape, pch = 19, col = "darkgreen",
     main = "UrbanPop vs. Rape Arrests", xlab = "Urban Population (%)", ylab = "Rape Arrests")
abline(lm(Rape ~ UrbanPop, data = USArrests), col = "red", lwd = 2)

top10_murder <- head(USArrests[order(-USArrests$Murder), ], 10)
barplot(top10_murder$Murder, names.arg = rownames(top10_murder), las = 2, col = "coral",
        main = "Top 10 States by Murder Rate", ylab = "Murder Rate")

dev.off()
cat("\nSaved visualizations to Exp16_USArrests_Plots.png\n")

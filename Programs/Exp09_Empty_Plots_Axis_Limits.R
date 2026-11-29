# Experiment 9: Create empty plots with specified axis limits
png("Exp09_Empty_Plots.png", width = 1000, height = 500, res = 120)
par(mfrow = c(1, 2))

# Empty Plot 1: Standard Cartesian range
plot.new()
plot.window(xlim = c(0, 100), ylim = c(0, 50))
axis(1); axis(2); box()
title(main = "Empty Plot 1 (xlim: 0-100, ylim: 0-50)", xlab = "X-Axis", ylab = "Y-Axis")
grid()

# Empty Plot 2: Using plot(..., type = 'n') with negative-to-positive limits
plot(1, type = "n", xlim = c(-20, 20), ylim = c(-10, 10),
     main = "Empty Plot 2 (xlim: -20 to 20, ylim: -10 to 10)",
     xlab = "Horizontal Axis", ylab = "Vertical Axis")
abline(h = 0, v = 0, lty = 2, col = "gray50")

dev.off()
cat("Empty plots created successfully and saved to Exp09_Empty_Plots.png\n")

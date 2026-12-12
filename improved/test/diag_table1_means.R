# Diagnostic only (nothing chosen from it): Table 1 employment and establishment means under other weightings.
suppressMessages(library(data.table)); cfg <- commandArgs(TRUE)[1]; WORK <- dirname(normalizePath(cfg)); source(cfg)
p <- fread(file.path(P$out, "panel_qcew_g10.csv"), colClasses = list(character = "n3")); p[, `:=`(emp = as.numeric(emp), estab = as.numeric(estab))]
wm <- function(x, w) sum(x * w) / sum(w)
p[, high := E_beta > median(E_beta)]
e19 <- p[year == 2019, .(cell, e19 = emp)]; p <- merge(p, e19, by = "cell", all.x = TRUE)
p[, n := .N, by = cell]
cat("unweighted mean emp, estab:", round(mean(p$emp)), round(mean(p$estab)), " sd emp:", round(sd(p$emp)), "\n")
cat("emp-weighted:", round(p[, wm(emp, emp)]), round(p[, wm(estab, emp)]), "\n")
cat("2019-emp-weighted:", round(p[!is.na(e19), wm(emp, e19)]), round(p[!is.na(e19), wm(estab, e19)]), "\n")
cat("emp-weighted, balanced cells only:", round(p[n == 8, wm(emp, emp)]), " N:", p[n == 8, .N], "\n")
cat("high / low emp-weighted emp:", round(p[high == TRUE, wm(emp, emp)]), round(p[high == FALSE, wm(emp, emp)]), " (paper 89,991 / 211,838)\n")
cat("high / low unweighted emp:", round(p[high == TRUE, mean(emp)]), round(p[high == FALSE, mean(emp)]), "\n")
cat("weighted-emp sd:", round(sqrt(p[, wm((emp - wm(emp, emp))^2, emp)])), " (paper sd 236,444)\n")
cat("total private emp 2019 in panel (millions):", round(p[year == 2019, sum(emp)] / 1e6, 1), "\n")

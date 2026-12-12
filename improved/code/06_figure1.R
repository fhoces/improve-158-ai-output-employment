# Action 13: Figure 1, event study of log real output (equation 3) on the frozen choices, run once; match rule.
# Usage: Rscript code/06_figure1.R config.R [panel=panel_output.csv] [w=same|emp2019] [label=past_failed_gate]
suppressMessages({library(data.table); library(fixest); library(ggplot2)})
a <- commandArgs(trailingOnly = TRUE); cfg <- a[1]; WORK <- dirname(normalizePath(cfg)); source(cfg)
opt <- list(panel = "panel_output.csv", w = "same", label = "past_failed_gate")
for (kv in a[-1]) { k <- sub("=.*", "", kv); v <- sub("^[^=]*=", "", kv); if (!k %in% names(opt)) stop("unknown switch ", k); opt[[k]] <- v }
p <- fread(file.path(P$out, opt$panel), colClasses = list(character = "n3"))
for (v in c("emp", "gdp")) set(p, j = v, value = as.numeric(p[[v]]))
if (opt$w == "emp2019") p <- merge(p, p[year == 2019, .(cell, wt = emp)], by = "cell") else p[, wt := emp]
c1 <- p[, .(x = E_beta[1], w = mean(emp)), by = cell]                 # z-score as in action 10 (CHOICES.md)
mu <- sum(c1$x * c1$w) / sum(c1$w); s <- sqrt(sum(c1$w * (c1$x - mu)^2) / sum(c1$w))
p[, Ez := (E_beta - mu) / s]
m <- feols(log(gdp) ~ i(year, Ez, ref = 2020) | cell + STATEFIP^year + n3^year, data = p, weights = ~wt, cluster = ~STATEFIP)
ct <- as.data.table(coeftable(m), keep.rownames = "term"); setnames(ct, c("term", "b", "se", "t", "p"))
ct[, year := as.integer(sub(".*::([0-9]{4}).*", "\\1", term))]
ct <- rbind(ct[, .(year, b, se)], data.table(year = 2020L, b = 0, se = 0))[order(year)]
ct[, `:=`(lo95 = b - qnorm(0.975) * se, hi95 = b + qnorm(0.975) * se, N = nobs(m), label = opt$label)]
cat(sprintf("z-score mean %.5f sd %.5f; N %d; R2 %.4f\n", mu, s, nobs(m), r2(m, "r2")))
dr <- data.table(year = c(2017:2019, 2021:2024), drawing = c(-0.027, 0.004, -0.018, 0.068, 0.089, 0.097, 0.094))
out <- merge(ct, dr, by = "year", all.x = TRUE)
out[, pct := round(100 * (exp(b) - 1), 2)]
print(out[, .(year, b = round(b, 4), se = round(se, 4), lo95 = round(lo95, 4), hi95 = round(hi95, 4), pct, drawing)])
b21 <- out[year == 2021, b]; b24 <- out[year == 2024, b]
pre_cross <- out[year %in% 2017:2019, all(lo95 <= 0 & hi95 >= 0)]
r_main <- round(100 * (exp(b21) - 1)) == 7 && b21 > 0 && pre_cross
cat("\nMatch rule (plan, L6 proposal): exp(b2021) - 1 rounds to 7 percent (b2021 in [0.0630, 0.0723]), positive, and the",
    "2017-2019 intervals cross zero.\n")
cat(sprintf("  b2021 = %.4f (%.2f percent); positive: %s; pre-period intervals cross zero: %s -> %s\n",
    b21, 100 * (exp(b21) - 1), b21 > 0, pre_cross, if (r_main) "MATCH" else "NO MATCH"))
cat(sprintf("Alternative (L6): exp(b2024) - 1 rounds to 10 percent: b2024 = %.4f (%.2f percent) -> %s\n",
    b24, 100 * (exp(b24) - 1), if (round(100 * (exp(b24) - 1)) == 10) "MATCH" else "NO MATCH"))
cat(sprintf("Brief's band (1.07 within 4 percent, 1.027 to 1.113): exp(b2021) = %.4f -> %s\n", exp(b21),
    if (exp(b21) >= 1.07 * 0.96 && exp(b21) <= 1.07 * 1.04) "inside" else "outside"))
cat("Diagnostic: text values 2021 about 0.065, 2022 0.085, 2023-2024 0.095 to 0.10 (PAPER lines 472-475).\n")
out[, `:=`(match_rule = r_main)]
fwrite(out, file.path(P$out, "figure1_coefs.csv"))
g <- ggplot(out, aes(year, b)) + geom_hline(yintercept = 0, colour = "grey50") +
  geom_errorbar(aes(ymin = lo95, ymax = hi95), width = 0.15) + geom_point(size = 2) +
  geom_point(aes(y = drawing), shape = 4, colour = "firebrick", na.rm = TRUE) +
  scale_x_continuous(breaks = 2017:2024) +
  labs(x = "Year (reference 2020)", y = "Effect on log real output (per 1 s.d. exposure)",
       title = "Row 158 improvement: Figure 1 built from public data (past a failed gate)",
       subtitle = "Dots and 95% intervals: ours. Crosses: values read from the paper's drawing.") + theme_minimal(base_size = 11)
ggsave(file.path(P$out, "figure1.png"), g, width = 7, height = 4.5, dpi = 150)
cat("written:", file.path(P$out, "figure1_coefs.csv"), file.path(P$out, "figure1.png"), "\n")

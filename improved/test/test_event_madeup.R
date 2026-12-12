# Code check only, made-up rows: 04_event.R must recover known year effects. No number from this is kept.
suppressMessages(library(data.table)); set.seed(1)
cells <- CJ(STATEFIP = 1:20, n3 = sprintf("%03d", 101:140))
cells[, `:=`(cell = paste(STATEFIP, n3), E_beta = rnorm(.N, 0.35, 0.1), E_alpha = 0, E_aug = 0)]
p <- cells[, .(year = 2017:2024), by = .(STATEFIP, n3, cell, E_beta, E_alpha, E_aug)]
true <- c(`2017` = 0, `2018` = 0, `2019` = 0, `2020` = 0, `2021` = .02, `2022` = .04, `2023` = .06, `2024` = .06)
z <- (p$E_beta - mean(cells$E_beta)) / sd(cells$E_beta)
p[, emp := round(exp(8 + as.integer(factor(cell)) %% 7 + 0.01 * STATEFIP * (year - 2017) + true[as.character(year)] * z + rnorm(.N, 0, 0.01)))]
fwrite(p, file.path("test", "madeup_panel.csv"))
cat("true post effects per 1 sd: .02 .04 .06 .06 (pre 0)\n")

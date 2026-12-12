# Diagnostic for the action 7 questions: industry and occupation codes in IPUMS extract 13. No Block 1 output.
suppressMessages(library(data.table))
cfg <- commandArgs(trailingOnly = TRUE)[1]; WORK <- dirname(normalizePath(cfg)); source(cfg)
d <- readRDS(file.path(P$out, "ipums_slim.rds"))
d[, n3 := substr(INDNAICS, 1, 3)]
d[, n3ok := grepl("^[0-9]{3}$", n3)]
cat("share of PERWT with a numeric 3-digit INDNAICS, by sample:\n")
print(d[, .(share_ok = round(sum(PERWT * n3ok) / sum(PERWT), 4)), by = SAMPLE])
cat("INDNAICS codes without a 3-digit reading (top 25 by PERWT, all samples):\n")
print(d[n3ok == FALSE, .(perwt = sum(PERWT)), by = INDNAICS][order(-perwt)][1:25])
cat("distinct numeric NAICS-3 by sample:\n"); print(d[n3ok == TRUE, .(n3 = uniqueN(n3)), by = SAMPLE])
cat("state x NAICS-3 cells (numeric only), any sample:", uniqueN(d[n3ok == TRUE, .(STATEFIP, n3)]), "\n")
cat("cells with private wage and salary workers (CLASSWKR 2, CLASSWKRD 22 or 23):",
    uniqueN(d[n3ok == TRUE & CLASSWKRD %in% c(22, 23), .(STATEFIP, n3)]), "\n")
cat("CLASSWKRD by PERWT share:\n"); print(d[, .(sh = round(sum(PERWT) / d[, sum(PERWT)], 4)), by = CLASSWKRD][order(CLASSWKRD)])
cat("OCCSOC format examples by sample:\n"); print(d[, .(ex = paste(head(unique(OCCSOC), 6), collapse = " "), n = uniqueN(OCCSOC)), by = SAMPLE])
cat("OCC2010 distinct:", uniqueN(d$OCC2010), " share PERWT with OCC2010 = 9920 (unemployed or not classified):",
    round(d[OCC2010 == 9920, sum(PERWT)] / d[, sum(PERWT)], 5), "\n")
cat("distinct NAICS-3 list:\n"); print(sort(unique(d[n3ok == TRUE, n3])))

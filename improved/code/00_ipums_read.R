# Action 3 checks on IPUMS USA extract 13, and a slim copy of the columns later scripts use.
# Usage: Rscript code/00_ipums_read.R config.R
suppressMessages(library(data.table))
cfg <- commandArgs(trailingOnly = TRUE)[1]
WORK <- dirname(normalizePath(cfg)); source(cfg)
keep <- c("YEAR","MULTYEAR","SAMPLE","STATEFIP","GQ","PERWT","EMPSTAT","CLASSWKR","CLASSWKRD",
          "OCC","OCC2010","OCCSOC","IND","INDNAICS")
d <- fread(cmd = paste("gzip -dc", shQuote(P$ipums_csv)), select = keep,
           colClasses = list(character = c("OCCSOC","INDNAICS")), showProgress = FALSE)
d[, OCCSOC := trimws(OCCSOC)][, INDNAICS := trimws(INDNAICS)]
cat("rows read:", nrow(d), "\n")
cat("EMPSTAT values:", paste(names(table(d$EMPSTAT)), table(d$EMPSTAT), collapse = "; "), "\n")
chk <- d[, .(rows = .N, sum_perwt = sum(PERWT), states = uniqueN(STATEFIP)), by = SAMPLE][order(SAMPLE)]
print(chk)
cat("MULTYEAR by SAMPLE (rows):\n"); print(dcast(d[, .N, by = .(SAMPLE, MULTYEAR)], MULTYEAR ~ SAMPLE, value.var = "N", fill = 0))
fwrite(chk, file.path(P$out, "ipums_check.csv"))
saveRDS(d, file.path(P$out, "ipums_slim.rds"), compress = FALSE)
cat("saved", file.path(P$out, "ipums_slim.rds"), "\n")

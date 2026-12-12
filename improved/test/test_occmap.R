suppressMessages(library(data.table)); cfg <- commandArgs(TRUE)[1]; WORK <- dirname(normalizePath(cfg)); source(cfg)
source(file.path(WORK, "code", "lib_occ.R"))
sc <- fread(file.path(P$out, "occ5_scores.csv"), colClasses = list(character = "broad"))
m <- census2010_map(P$xw_census, P$xw_soc, sc$broad)
cat("census 2010 codes mapped:", uniqueN(m$code), " pairs:", nrow(m), " codes with >1 broad:", sum(m[, .N, by = code]$N > 1), "\n")
d <- readRDS(file.path(P$out, "ipums_slim.rds"))
u <- d[, .(perwt = sum(PERWT)), by = OCC2010]
u[, mapped := OCC2010 %in% m$code]
cat("OCC2010 codes:", nrow(u), " unmapped:", sum(!u$mapped), " PERWT share unmapped:", round(u[mapped == FALSE, sum(perwt)] / sum(u$perwt), 4), "\n")
print(u[mapped == FALSE][order(-perwt)][1:30])
print(m[code %in% c(50, 1000, 1010, 1020, 4550, 5000)])
cat("broad codes reached:", uniqueN(m$broad), "\n")
o <- d[, .(perwt = sum(PERWT)), by = .(SAMPLE, OCCSOC)]
om <- occsoc_map(unique(o$OCCSOC), P$xw_soc, sc$broad)
o[, mapped := OCCSOC %in% om$code]
print(o[, .(share_unmapped = round(sum(perwt * !mapped) / sum(perwt), 4)), by = SAMPLE])
print(o[mapped == FALSE, .(perwt = sum(perwt)), by = OCCSOC][order(-perwt)][1:15])

# Diagnostic for action 7 (d): QCEW private NAICS-3 cell-years whose code and state meet an ACS 3-digit cell.
suppressMessages(library(data.table))
cfg <- commandArgs(trailingOnly = TRUE)[1]; WORK <- dirname(normalizePath(cfg)); source(cfg)
d <- readRDS(file.path(P$out, "ipums_slim.rds"))
acs <- unique(d[grepl("^[0-9]{3}", INDNAICS), .(state = STATEFIP, n3 = substr(INDNAICS, 1, 3))])
acs1519 <- unique(d[SAMPLE == 201903 & grepl("^[0-9]{3}", INDNAICS), .(state = STATEFIP, n3 = substr(INDNAICS, 1, 3))])
q <- readRDS(file.path(P$out, "qcew_slim.rds"))[agglvl_code == "55" & own_code == "5" & disclosure_code != "N" & annual_avg_emplvl > 0]
q[, n3 := industry_code]
f <- function(cells, lab) { m <- merge(q, cells, by.x = c("state","n3"), by.y = c("state","n3"))
  cat(lab, ": N =", nrow(m), " cells =", uniqueN(m[, .(state, n3)]), " per year:", paste(m[, .N, by = year][order(year)]$N, collapse = " "), "\n") }
f(acs, "ACS cells from any sample, code as is")
f(acs1519, "ACS cells from 2015-2019 only, code as is")
stable <- setdiff(unique(q$n3), c("442","443","446","447","448","451","452","453","454","511","515","449","455","456","457","458","459","513","516"))
f(acs[n3 %in% stable], "ACS cells, codes that never change")
cat("ACS state x NAICS-3 cells (any sample):", nrow(acs), " (2015-2019):", nrow(acs1519), "\n")

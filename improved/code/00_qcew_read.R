# Action 5 checks on the QCEW annual single files, and a slim copy of state rows by ownership at
# NAICS sector (agglvl 54) and NAICS 3-digit (agglvl 55), 2017 to 2024.
# Usage: Rscript code/00_qcew_read.R config.R
suppressMessages(library(data.table))
cfg <- commandArgs(trailingOnly = TRUE)[1]; WORK <- dirname(normalizePath(cfg)); source(cfg)
cols <- c("area_fips","own_code","industry_code","agglvl_code","year","disclosure_code",
          "annual_avg_estabs","annual_avg_emplvl","total_annual_wages")
q <- rbindlist(lapply(2017:2024, function(y) {
  f <- file.path(P$qcew_dir, paste0(y, "_annual_singlefile.zip"))
  if (!file.exists(f)) stop("missing QCEW file for ", y)
  x <- fread(cmd = paste("unzip -p", shQuote(f), "| awk -F, 'NR==1 || $4==\"\\\"54\\\"\" || $4==\"\\\"55\\\"\"'"),
             select = cols, colClasses = list(character = c("area_fips","own_code","industry_code","agglvl_code","disclosure_code")))
  x
}))
q[, state := as.integer(substr(area_fips, 1, 2))]
q <- q[substr(area_fips, 3, 5) == "000" & state >= 1 & state <= 56]
cat("areas:", uniqueN(q$area_fips), "\n")
cat("rows by year, aggregation level and ownership (1 federal, 2 state, 3 local, 5 private):\n")
print(dcast(q[, .N, by = .(year, agglvl_code, own_code)], year ~ agglvl_code + own_code, value.var = "N"))
cat("private NAICS-3 rows: suppressed (disclosure N) by year:\n")
print(q[agglvl_code == "55" & own_code == "5", .(rows = .N, suppressed = sum(disclosure_code == "N"),
        zero_emp = sum(annual_avg_emplvl == 0), n3 = uniqueN(industry_code)), by = year])
cat("NAICS-3 codes in 2021 not in 2022 and the reverse (private):\n")
a21 <- q[agglvl_code == "55" & own_code == "5" & year == 2021, unique(industry_code)]
a22 <- q[agglvl_code == "55" & own_code == "5" & year == 2022, unique(industry_code)]
cat(" only 2021:", sort(setdiff(a21, a22)), "\n only 2022:", sort(setdiff(a22, a21)), "\n")
saveRDS(q, file.path(P$out, "qcew_slim.rds"))
cat("saved", file.path(P$out, "qcew_slim.rds"), nrow(q), "rows\n")

# Action 12: real GDP (BEA SAGDP9, millions of chained 2017 dollars) by state x NAICS-3 x year, joined to the frozen
# panel; Table 1 output checks. Usage: Rscript code/05_output.R config.R [panel=g10] [map=line|split]
suppressMessages(library(data.table))
a <- commandArgs(trailingOnly = TRUE); cfg <- a[1]; WORK <- dirname(normalizePath(cfg)); source(cfg)
opt <- list(panel = "g10", map = "line")
for (kv in a[-1]) { k <- sub("=.*", "", kv); v <- sub("^[^=]*=", "", kv); if (!k %in% names(opt)) stop("unknown switch ", k); opt[[k]] <- v }
cat("switches:", paste(names(opt), unlist(opt), sep = "=", collapse = " "), "\n")
raw <- readLines(pipe(paste("unzip -p", shQuote(P$bea_zip), "SAGDP9__ALL_AREAS_1997_2025.csv")))
b <- fread(text = raw[!grepl('^"(Note|SAGDP9|Last updated|U.S. Bureau)', raw)], colClasses = "character")
b[, GeoFIPS := as.integer(trimws(GeoFIPS))]
b <- b[GeoFIPS %% 1000 == 0 & GeoFIPS > 0 & GeoFIPS < 90000][, STATEFIP := GeoFIPS / 1000]
b <- b[IndustryClassification != "..." & as.integer(LineCode) <= 86]   # lines 87-92 are cross-sector groups
q <- readRDS(file.path(P$out, "qcew_slim.rds"))[agglvl_code == "55" & own_code == "5"]
univ <- sort(unique(q$industry_code))
# 3-digit codes of the universe contained in a line's classification (4-digit parts contain no 3-digit code).
covers <- function(cls) {
  cls <- sub("3364-3466", "3364-3366", cls)   # BEA's label typo for line 22
  out <- character(0)
  for (part in strsplit(cls, ",")[[1]]) {
    r <- strsplit(trimws(part), "-")[[1]]; n <- nchar(r[1])
    if (n == 2) { lo <- as.integer(r[1]); hi <- as.integer(r[length(r)]); out <- c(out, univ[as.integer(substr(univ, 1, 2)) >= lo & as.integer(substr(univ, 1, 2)) <= hi]) }
    if (n == 3) { lo <- as.integer(r[1]); hi <- as.integer(r[length(r)]); out <- c(out, univ[as.integer(univ) >= lo & as.integer(univ) <= hi]) }
  }
  unique(out)
}
lines <- unique(b[, .(LineCode, IndustryClassification)])
lines[, cov := lapply(IndustryClassification, covers)][, size := lengths(cov)]
lm <- lines[size > 0, .(n3 = unlist(cov), size = rep(size, size)), by = .(LineCode, IndustryClassification)]
lm <- lm[order(n3, size)][, .SD[1], by = n3]          # most detailed containing line
cat("NAICS-3 codes mapped:", nrow(lm), " to own 3-digit line:", lm[size == 1, .N], "\n")
print(lm[, .(n3s = paste(n3, collapse = " ")), by = .(LineCode, IndustryClassification)])
yrs <- as.character(2017:2024)
g <- melt(b[, c("STATEFIP", "LineCode", yrs), with = FALSE], id.vars = c("STATEFIP", "LineCode"), variable.name = "year", value.name = "v")
g[, `:=`(year = as.integer(as.character(year)), gdp_line = suppressWarnings(as.numeric(trimws(v))))][, v := NULL]
pan <- fread(file.path(P$out, paste0("panel_qcew_", opt$panel, ".csv")), colClasses = list(character = "n3"))
for (v in c("emp", "estab", "wages")) set(pan, j = v, value = as.numeric(pan[[v]]))
pan <- merge(pan, lm[, .(n3, LineCode)], by = "n3")
pan <- merge(pan, g, by = c("STATEFIP", "LineCode", "year"), all.x = TRUE)
if (opt$map == "line") pan[, gdp := gdp_line] else {
  qs <- q[disclosure_code != "N", .(STATEFIP = state, n3 = industry_code, year, e = as.numeric(annual_avg_emplvl))]
  qs <- merge(qs, lm[, .(n3, LineCode)], by = "n3")[, tot := sum(e), by = .(STATEFIP, LineCode, year)]
  pan <- merge(pan, qs[, .(STATEFIP, n3, year, e, tot)], by = c("STATEFIP", "n3", "year"), all.x = TRUE)
  pan[, gdp := gdp_line * e / tot][, c("e", "tot") := NULL]
}
cat("cell-years without GDP (suppressed or unmapped):", pan[is.na(gdp) | gdp <= 0, .N], "of", nrow(pan), "\n")
pan <- pan[!is.na(gdp) & gdp > 0]
setorder(pan, STATEFIP, n3, year)
wm <- function(x, w) sum(x * w) / sum(w); wsd <- function(x, w) sqrt(sum(w * (x - wm(x, w))^2) / sum(w))
pan[, high := E_beta > median(E_beta)]
res <- data.table(map = opt$map, N = nrow(pan), lgdp_mean = pan[, wm(log(gdp), emp)], lgdp_sd = pan[, wsd(log(gdp), emp)],
  lgdp_high = pan[high == TRUE, wm(log(gdp), emp)], lgdp_low = pan[high == FALSE, wm(log(gdp), emp)],
  gdp_mean = pan[, wm(gdp, emp)])
res[, pass := abs(lgdp_mean - 9.32) <= 0.05 & abs(lgdp_sd - 1.41) <= 0.05 & abs(lgdp_high - 9.55) <= 0.05 & abs(lgdp_low - 9.20) <= 0.05]
print(res[, lapply(.SD, function(x) if (is.numeric(x)) round(x, 3) else x)])
cat("Paper (Table 1, lines 801-817): log real output 9.32 (sd 1.41), high 9.55, low 9.20; real output 25,935 (labelled billions).\n")
of <- file.path(P$out, if (opt$map == "line") "panel_output.csv" else paste0("panel_output_", opt$map, ".csv"))
fwrite(pan, of); rf <- file.path(P$out, "output_checks.csv"); fwrite(res, rf, append = file.exists(rf))
cat("written:", of, "\n")

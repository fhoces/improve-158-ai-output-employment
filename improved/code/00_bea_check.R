# Action 4 checks on BEA SAGDP9 (real GDP by state and industry, millions of chained 2017 dollars).
# Usage: Rscript code/00_bea_check.R config.R
suppressMessages(library(data.table))
cfg <- commandArgs(trailingOnly = TRUE)[1]
WORK <- dirname(normalizePath(cfg)); source(cfg)
raw <- readLines(pipe(paste("unzip -p", shQuote(P$bea_zip), "SAGDP9__ALL_AREAS_1997_2025.csv")))
cat("trailer lines:\n"); print(tail(raw, 4))
b <- fread(text = raw[!grepl('^"(Note|SAGDP9|Last updated|U.S. Bureau)', raw)], colClasses = "character")
b[, GeoFIPS := trimws(GeoFIPS)]
st <- b[as.integer(GeoFIPS) %% 1000 == 0 & as.integer(GeoFIPS) > 0 & as.integer(GeoFIPS) < 90000]
cat("areas (states and DC):", uniqueN(st$GeoFIPS), "\n")
cat("unit:", unique(st$Unit), "\n")
cat("lines per area:", paste(unique(st[, .N, by = GeoFIPS]$N), collapse = ","), "\n")
cat("industry classification of each line code:\n")
print(unique(st[, .(LineCode, IndustryClassification, Description = trimws(Description))]), nrows = 200)
yrs <- as.character(2017:2024)
m <- melt(st, id.vars = c("GeoFIPS","LineCode","IndustryClassification"), measure.vars = yrs, variable.name = "year")
m[, flag := fifelse(grepl("^[-0-9.]+$", trimws(value)), "number", trimws(value))]
cat("cells by year and flag (states and DC, all lines):\n")
print(dcast(m[, .N, by = .(year, flag)], year ~ flag, value.var = "N", fill = 0))

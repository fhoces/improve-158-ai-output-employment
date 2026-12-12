# Action 9: state x NAICS-3 x year panel, 2017-2024, from QCEW, joined to cell exposure; Table 1 checks.
# Usage: Rscript code/03_qcew.R config.R [exp=<tag of 02 output>] [own=private|all] [codes=asis|stable] [tag=name]
#   own=private (default): QCEW private ownership (own_code 5). own=all: sum of unsuppressed rows of all ownerships.
#   codes=asis (default): codes as published; cells with codes changed by NAICS 2022 end in 2021, new codes have no
#   ACS cell and leave the panel. codes=stable: retail (44x, 45x) and the changed information codes (511, 513, 515,
#   516, 519) pooled into two groups on both sides; group exposure = ACS-PERWT-weighted mean of its cells' exposure.
# Suppressed cells (disclosure N) and zero employment dropped.
suppressMessages(library(data.table))
a <- commandArgs(trailingOnly = TRUE); cfg <- a[1]; WORK <- dirname(normalizePath(cfg)); source(cfg)
opt <- list(exp = "default", own = "private", codes = "asis", tag = "")
for (kv in a[-1]) { k <- sub("=.*", "", kv); v <- sub("^[^=]*=", "", kv); if (!k %in% names(opt)) stop("unknown switch ", k); opt[[k]] <- v }
tag <- if (opt$tag != "") opt$tag else paste(opt$exp, opt$own, opt$codes, sep = "_")
cat("switches:", paste(names(opt), unlist(opt), sep = "=", collapse = " "), "\n")
E <- fread(file.path(P$out, paste0("exposure_cells_", opt$exp, ".csv")), colClasses = list(character = "n3"))
q <- readRDS(file.path(P$out, "qcew_slim.rds"))[agglvl_code == "55" & disclosure_code != "N" & annual_avg_emplvl > 0]
q <- if (opt$own == "private") q[own_code == "5"] else q
pan <- q[, .(emp = sum(as.numeric(annual_avg_emplvl)), estab = sum(as.numeric(annual_avg_estabs)), wages = sum(as.numeric(total_annual_wages))),
         by = .(STATEFIP = state, n3 = industry_code, year)]
grp <- function(x) fifelse(substr(x, 1, 2) %in% c("44", "45"), "44R",
                   fifelse(x %in% c("511", "513", "515", "516", "519"), "51G", x))
if (opt$codes == "stable") {
  pan[, n3 := grp(n3)]
  pan <- pan[, .(emp = sum(emp), estab = sum(estab), wages = sum(wages)), by = .(STATEFIP, n3, year)]
  ec <- grep("^E", names(E), value = TRUE)
  E[, n3 := grp(n3)]
  E <- E[, c(lapply(.SD, function(v) sum(v * perwt) / sum(perwt)), list(perwt = sum(perwt))), by = .(STATEFIP, n3), .SDcols = ec]
}
pan <- merge(pan, E[, c("STATEFIP", "n3", grep("^E", names(E), value = TRUE)), with = FALSE], by = c("STATEFIP", "n3"))
pan[, cell := paste(STATEFIP, n3)]
setorder(pan, STATEFIP, n3, year)
pf <- file.path(P$out, paste0("panel_qcew_", tag, ".csv")); fwrite(pan, pf)
wm <- function(x, w) sum(x * w) / sum(w); wsd <- function(x, w) sqrt(sum(w * (x - wm(x, w))^2) / sum(w))
med <- median(pan$E_beta); pan[, high := E_beta > med]
n_nosingle <- pan[, n := .N, by = cell][n > 1, .N]
res <- data.table(tag = tag, exp = opt$exp, own = opt$own, codes = opt$codes, N = nrow(pan), N_no_singletons = n_nosingle,
  cells = uniqueN(pan$cell), N_high = sum(pan$high), N_low = sum(!pan$high),
  emp_mean = round(pan[, wm(emp, emp)]), estab_mean = round(pan[, wm(estab, emp)]),
  Ebeta_mean_raw = round(pan[, wm(E_beta, emp)], 4), Ebeta_sd = round(pan[, wsd(E_beta, emp)], 4),
  Eocc_beta_mean = round(pan[, wm(Eocc_beta, emp)], 4), Eocc_beta_sd = round(pan[, wsd(Eocc_beta, emp)], 4),
  high_minus_low = round(pan[high == TRUE, wm(E_beta, emp)] - pan[high == FALSE, wm(E_beta, emp)], 4),
  Eocc_high = round(pan[high == TRUE, wm(Eocc_beta, emp)], 4), Eocc_low = round(pan[high == FALSE, wm(Eocc_beta, emp)], 4),
  high_sd = round(pan[high == TRUE, wsd(E_beta, emp)], 4), low_sd = round(pan[high == FALSE, wsd(E_beta, emp)], 4),
  Eocc_alpha_mean = round(pan[, wm(Eocc_alpha, emp)], 4), Ealpha_sd = round(pan[, wsd(E_alpha, emp)], 4),
  Eocc_aug_mean = round(pan[, wm(Eocc_aug, emp)], 4), Eaug_sd = round(pan[, wsd(E_aug, emp)], 4),
  cor_beta_alpha = round(pan[!duplicated(cell), cor(E_beta, E_alpha)], 3), cor_aug_alpha = round(pan[!duplicated(cell), cor(E_aug, E_alpha)], 3))
print(t(res))
cat("Paper (Table 1, lines 769-879): N 30,243 (15,115 high, 15,128 low); employment 166,296; establishments 13,404;",
    "combined -0.007 (sd 0.101), high 0.070 (sd 0.049), low -0.053 (sd 0.096); automating -0.051 (sd 0.075);",
    "augmentative 0.039 (sd 0.132). Table 2 N 30,221. Figure A.6 correlation 0.31; text r = -0.06 (aug, auto).\n")
rf <- file.path(P$out, "grid_block2.csv"); fwrite(res, rf, append = file.exists(rf))
cat("written:", pf, "\n")

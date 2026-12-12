# Action 8: cell exposure E(j) = sum_o s(j,o) b(o), cell j = state x NAICS-3, o = SOC 2018 broad code,
# and the Section A.2 diagnostics (theta, Herfindahl).
# Usage: Rscript code/02_exposure.R config.R [occ=occ2010|occsoc] [waves=fn4|notes] [pool=persons|wavemean]
#        [ind=drop|spread2] [wins=clip|renorm] [fallback=yes|no] [tag=name]
# Defaults and the paper lines they rest on: WORK/CHOICES.md.
suppressMessages(library(data.table))
a <- commandArgs(trailingOnly = TRUE); cfg <- a[1]; WORK <- dirname(normalizePath(cfg)); source(cfg)
source(file.path(WORK, "code", "lib_occ.R"))
opt <- list(occ = "occ2010", waves = "fn4", pool = "persons", ind = "drop", wins = "clip", fallback = "yes", tag = "")
for (kv in a[-1]) { k <- sub("=.*", "", kv); v <- sub("^[^=]*=", "", kv); if (!k %in% names(opt)) stop("unknown switch ", k); opt[[k]] <- v }
tag <- if (opt$tag != "") opt$tag else paste(opt$occ, opt$waves, opt$pool, opt$ind, opt$wins, opt$fallback, sep = "_")
cat("switches:", paste(names(opt), unlist(opt), sep = "=", collapse = " "), "\n")

sc <- fread(file.path(P$out, "occ5_scores.csv"), colClasses = list(character = "broad"))

# 1. Persons aggregated once (cached): sample x multyear x state x industry x occupation codes.
agg_f <- file.path(P$out, "ipums_agg.rds")
if (!file.exists(agg_f)) {
  d <- readRDS(file.path(P$out, "ipums_slim.rds"))
  g <- d[, .(perwt = sum(PERWT), n = .N), by = .(SAMPLE, MULTYEAR, STATEFIP, INDNAICS, OCC2010, OCCSOC)]
  saveRDS(g, agg_f); rm(d)
}
g <- readRDS(agg_f)

# 2. Waves. fn4: footnote 4 (lines 260-261). notes: table notes (lines 871, 1251).
if (opt$waves == "fn4") { g <- g[SAMPLE %in% c(200001, 200905, 201403, 201903)]
} else { g <- g[SAMPLE %in% c(200001, 200905, 201503) | (SAMPLE == 201903 & MULTYEAR >= 2016)] }
g[, wave := SAMPLE]

# 3. Industry to NAICS-3.
g[, n3 := fifelse(grepl("^[0-9]{3}", INDNAICS), substr(INDNAICS, 1, 3), NA_character_)]
g[SAMPLE == 200001 & n3 == "421", n3 := "423"][SAMPLE == 200001 & n3 == "422", n3 := "424"]
g[SAMPLE == 200001 & n3 %in% c("513", "514"), n3 := NA_character_]
q <- readRDS(file.path(P$out, "qcew_slim.rds"))
q17 <- sort(unique(q[agglvl_code == "55" & own_code == "5" & year == 2017, industry_code]))
if (opt$ind == "spread2") {
  un <- unique(g[is.na(n3) & !(SAMPLE == 200001 & substr(INDNAICS, 1, 3) %in% c("513", "514")), INDNAICS])
  sp <- rbindlist(lapply(un, function(cd) { p <- sub("[^0-9].*$", "", cd)
    if (p == "4" || nchar(p) == 0) return(NULL)
    tg <- if (p == "3") q17[substr(q17, 1, 2) %in% c("31","32","33")] else q17[startsWith(q17, p)]
    if (length(tg)) data.table(INDNAICS = cd, n3s = tg, k = length(tg)) else NULL }))
  gs <- merge(g[is.na(n3)], sp, by = "INDNAICS", allow.cartesian = TRUE)
  gs[, `:=`(n3 = n3s, perwt = perwt / k, n = n / k)][, c("n3s", "k") := NULL]
  g <- rbind(g[!is.na(n3)], gs)
} else g <- g[!is.na(n3)]

# 4. Occupation to broad code, PERWT split evenly over the broad codes a code reaches.
if (opt$occ == "occ2010") {
  m <- census2010_map(P$xw_census, P$xw_soc, sc$broad, fallback = opt$fallback == "yes")
  m[, w := 1 / .N, by = code]; g <- merge(g, m, by.x = "OCC2010", by.y = "code", allow.cartesian = TRUE)
} else {
  m <- occsoc_map(unique(g$OCCSOC), P$xw_soc, sc$broad, fallback = opt$fallback == "yes")
  m[, w := 1 / .N, by = code]; g <- merge(g, m, by.x = "OCCSOC", by.y = "code", allow.cartesian = TRUE)
}
g[, pw := perwt * w]

# 5. Shares by cell. persons: pooled with PERWT; wavemean: mean of each wave's shares (waves present in the cell).
co <- g[, .(pw = sum(pw)), by = .(STATEFIP, n3, wave, broad)]
cells_by_wave <- co[, .(pw = sum(pw)), by = .(STATEFIP, n3, wave)]
nw <- uniqueN(co$wave)
cellinfo <- g[, .(perwt = sum(perwt), resp = sum(n), waves = uniqueN(wave)), by = .(STATEFIP, n3)]
if (opt$pool == "persons") {
  s <- co[, .(pw = sum(pw)), by = .(STATEFIP, n3, broad)][, s := pw / sum(pw), by = .(STATEFIP, n3)]
} else {
  s <- co[, s := pw / sum(pw), by = .(STATEFIP, n3, wave)][, .(s = sum(s)), by = .(STATEFIP, n3, broad)]
  s <- merge(s, cellinfo[, .(STATEFIP, n3, waves)], by = c("STATEFIP","n3"))[, s := s / waves][, waves := NULL]
}
# 6. Winsorizing at the 1st and 99th percentiles of positive shares (line 262).
lo <- quantile(s$s, 0.01); hi <- quantile(s$s, 0.99)
s[, s := pmin(pmax(s, lo), hi)]
if (opt$wins == "renorm") s[, s := s / sum(s), by = .(STATEFIP, n3)]
cat(sprintf("winsorizing bounds: %.6f %.6f\n", lo, hi))

# 7. Cell indexes. center=occ diagnostic: occupation scores minus their unweighted mean over the 440 broad codes.
s <- merge(s, sc[, .(broad, beta, alpha, aug)], by = "broad")
mb <- mean(sc$beta); ma <- mean(sc$alpha); mg <- mean(sc$aug)
E <- s[, .(E_beta = sum(s * beta), E_alpha = sum(s * alpha), E_aug = sum(s * aug),
           Eocc_beta = sum(s * (beta - mb)), Eocc_alpha = sum(s * (alpha - ma)), Eocc_aug = sum(s * (aug - mg)),
           share_sum = sum(s), n_occ = .N), by = .(STATEFIP, n3)]
E <- merge(E, cellinfo, by = c("STATEFIP","n3"))
setorder(E, STATEFIP, n3)

# 8. Cells that meet QCEW private NAICS-3 rows (unsuppressed, employment above 0, any year 2017-2024).
qp <- unique(q[agglvl_code == "55" & own_code == "5" & disclosure_code != "N" & annual_avg_emplvl > 0, .(STATEFIP = state, n3 = industry_code)])
E[, in_qcew := paste(STATEFIP, n3) %in% paste(qp$STATEFIP, qp$n3)]

# 9. Theta (Section A.2, lines 1519-1553): b standardized over broad codes; complete panel with zeros, so
# theta_o = sum_j c_jo (E_j - Ebar) / sum_j (E_j - Ebar)^2 over the cell set J.
sc[, bz := (beta - mean(beta)) / sd(beta)]
theta_on <- function(cellset) {
  ss <- merge(s[paste(STATEFIP, n3) %in% cellset], sc[, .(broad, bz)], by = "broad")
  ss[, c := s * bz]; Ej <- ss[, .(E = sum(c)), by = .(STATEFIP, n3)]; Ej[, dev := E - mean(E)]
  ss <- merge(ss, Ej[, .(STATEFIP, n3, dev)], by = c("STATEFIP","n3"))
  th <- ss[, .(theta = sum(c * dev)), by = broad][, theta := theta / sum(Ej$dev^2)]
  merge(sc[, .(broad, titles)], th, by = "broad", all.x = TRUE)[is.na(theta), theta := 0][order(-theta)]
}
th <- theta_on(E[in_qcew == TRUE, paste(STATEFIP, n3)])
th_all <- theta_on(E[, paste(STATEFIP, n3)])
H <- sum(th$theta^2); H_all <- sum(th_all$theta^2)
top_p <- c("37201","11302","11202","11102","31112","15125","13201","11303","35201","31901")
bot_p <- c("11905","41401","11305","11908","11902","11914","11913","43507","49905","51101")
top_o <- th$broad[1:10]; bot_o <- rev(th$broad)[1:10]

ef <- file.path(P$out, paste0("exposure_cells_", tag, ".csv")); tf <- file.path(P$out, paste0("theta_", tag, ".csv"))
fwrite(E, ef); fwrite(th, tf)
res <- data.table(tag = tag, occ = opt$occ, waves = opt$waves, pool = opt$pool, ind = opt$ind, wins = opt$wins,
  fallback = opt$fallback, cells = nrow(E), cells_all_waves = E[waves == nw, .N], cells_in_qcew = E[in_qcew == TRUE, .N],
  cells_all_waves_in_qcew = E[waves == nw & in_qcew == TRUE, .N],
  theta_sum = round(sum(th$theta), 6), herfindahl = round(H, 4), herfindahl_allcells = round(H_all, 4),
  top10_overlap = length(intersect(top_o, top_p)), bottom10_overlap = length(intersect(bot_o, bot_p)),
  share_sum_mean = round(mean(E$share_sum), 4))
print(res)
cat("our top 10 by theta:", paste(top_o, collapse = " "), "\nour bottom 10 by theta:", paste(bot_o, collapse = " "), "\n")
cat("paper top 10 at our ranks:", paste(match(top_p, th$broad), collapse = " "), "\n")
cat("paper bottom 10 at our ranks:", paste(match(bot_p, th$broad), collapse = " "), "of", nrow(th), "\n")
rf <- file.path(P$out, "grid_block1.csv"); fwrite(res, rf, append = file.exists(rf))
cat("written:", ef, tf, "\n")

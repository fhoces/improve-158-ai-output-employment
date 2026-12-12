# Pick rule of action 8 (WORK/CHOICES.md, written before the grid ran): smallest sum of absolute relative gaps over
# seven checks; ties to the default (g01). Usage: Rscript code/pick_grid.R config.R
suppressMessages(library(data.table))
cfg <- commandArgs(trailingOnly = TRUE)[1]; WORK <- dirname(normalizePath(cfg)); source(cfg)
b1 <- fread(file.path(P$out, "grid_block1.csv")); b2 <- fread(file.path(P$out, "grid_block2.csv"))
b1 <- b1[grepl("^g", tag)]
b2[, exp_tag := exp]
x <- merge(b2, b1[, .(exp_tag = tag, occ, waves, pool, ind, wins, cells_all_waves, herfindahl, top10_overlap, bottom10_overlap)], by = "exp_tag")
x[, gap := abs(cells_all_waves / 3933 - 1) + abs(herfindahl / 0.0356 - 1) + abs(N / 30243 - 1) + abs(Ebeta_sd / 0.101 - 1) +
         abs(high_minus_low / 0.123 - 1) + abs(emp_mean / 166296 - 1) + abs(estab_mean / 13404 - 1)]
setorder(x, gap, tag)
print(x[, .(tag, occ, waves, pool, ind, wins, own, codes, cells_all_waves, herf = herfindahl, N, N_no_singletons, emp_mean, estab_mean,
            sd = Ebeta_sd, hml = high_minus_low, occ_mean = Eocc_beta_mean, occ_sd = Eocc_beta_sd, top = top10_overlap, bot = bottom10_overlap, gap = round(gap, 3))], width = 250)
fwrite(x, file.path(P$out, "grid_scored.csv"))
cat("pick:", x$tag[1], "\n")

# Action 10 (and action 13 through dep=): event study of equation 3 (PAPER lines 414-437) with fixest.
# log(Y) on year dummies (2020 omitted) x z-scored exposure; FE state x industry, state x year, industry x year;
# weights employment; SE clustered by state (lines 437-438, Table 2 notes lines 958-964).
# Usage: Rscript code/04_event.R config.R [panel=<tag>] [dep=emp|estab|gdp] [w=same|emp2019] [zs=cells|unw|cellyears]
#        [index=E_beta|E_alpha|E_aug] [out=<file name>]
suppressMessages({library(data.table); library(fixest)})
a <- commandArgs(trailingOnly = TRUE); cfg <- a[1]; WORK <- dirname(normalizePath(cfg)); source(cfg)
opt <- list(panel = "g10", dep = "emp", w = "same", zs = "cells", index = "E_beta", out = "", file = "")
for (kv in a[-1]) { k <- sub("=.*", "", kv); v <- sub("^[^=]*=", "", kv); if (!k %in% names(opt)) stop("unknown switch ", k); opt[[k]] <- v }
cat("switches:", paste(names(opt), unlist(opt), sep = "=", collapse = " "), "\n")
pf <- if (opt$file != "") file.path(P$out, opt$file) else file.path(P$out, paste0("panel_qcew_", opt$panel, ".csv"))
p <- fread(pf, colClasses = list(character = "n3"))
for (v in intersect(c("emp","estab","wages","gdp"), names(p))) set(p, j = v, value = as.numeric(p[[v]]))
p <- p[!is.na(get(opt$dep)) & get(opt$dep) > 0]
if (opt$w == "emp2019") { e19 <- p[year == 2019, .(cell, wt = emp)]; p <- merge(p, e19, by = "cell") } else p[, wt := emp]
x <- p[[opt$index]]
if (opt$zs == "cells") { c1 <- p[, .(x = get(opt$index)[1], w = mean(emp)), by = cell]
  mu <- sum(c1$x * c1$w) / sum(c1$w); s <- sqrt(sum(c1$w * (c1$x - mu)^2) / sum(c1$w))
} else if (opt$zs == "unw") { c1 <- p[, .(x = get(opt$index)[1]), by = cell]; mu <- mean(c1$x); s <- sd(c1$x)
} else { mu <- sum(x * p$emp) / sum(p$emp); s <- sqrt(sum(p$emp * (x - mu)^2) / sum(p$emp)) }
p[, Ez := (get(opt$index) - mu) / s]
p[, y := log(get(opt$dep))]
cat(sprintf("z-score: mean %.5f sd %.5f (raw units)\n", mu, s))
m <- feols(y ~ i(year, Ez, ref = 2020) | cell + STATEFIP^year + n3^year, data = p, weights = ~wt, cluster = ~STATEFIP)
ct <- as.data.table(coeftable(m), keep.rownames = "term")
setnames(ct, c("term","b","se","t","p"))
ct[, year := as.integer(sub(".*::([0-9]{4}).*", "\\1", term))]
ct[, `:=`(lo95 = b - qnorm(0.975) * se, hi95 = b + qnorm(0.975) * se, N = nobs(m), r2 = r2(m, "r2"))]
ct[, `:=`(dep = opt$dep, w = opt$w, zs = opt$zs, index = opt$index, panel = basename(pf))]
print(ct[, .(year, b = round(b, 4), se = round(se, 4), lo95 = round(lo95, 4), hi95 = round(hi95, 4))])
cat("N:", nobs(m), " R2:", round(r2(m, "r2"), 4), "\n")
# Gate of action 10 (Table 2, lines 881-964), for dep=emp and dep=estab.
paper <- list(emp = data.table(year = c(2017:2019, 2021:2024), pb = c(.005,.016,.013,.010,.032,.040,.039), pse = c(.015,.014,.014,.004,.005,.008,.012)),
              estab = data.table(year = c(2017:2019, 2021:2024), pb = c(.011,.017,.013,.011,.022,.026,.026), pse = c(.016,.016,.017,.006,.011,.014,.014)))
if (opt$dep %in% names(paper)) {
  g <- merge(ct[, .(year, b, se)], paper[[opt$dep]], by = "year")
  g[, within_1se := abs(b - pb) <= pse][, same_sign := sign(b) == sign(pb)]
  print(g[, .(year, ours = round(b, 4), our_se = round(se, 4), paper = pb, paper_se = pse, within_1se, same_sign)])
  post <- g[year >= 2021]
  pass <- all(post$within_1se & post$same_sign) && abs(nobs(m) / 30221 - 1) <= 0.01
  cat("GATE (2021-2024 within one printed SE, same sign; N within 1 percent of 30,221):", if (pass) "PASS" else "FAIL", "\n")
  ct[, gate := pass]
}
of <- if (opt$out != "") opt$out else paste0("event_", opt$dep, "_", opt$w, "_", opt$zs, "_", opt$index, ".csv")
fwrite(ct, file.path(P$out, of)); cat("written:", file.path(P$out, of), "\n")

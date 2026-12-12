# Action 6: Eloundou et al. occupation scores (O*NET-SOC) to 5-digit SOC 2018 broad codes.
# Usage: Rscript code/01_scores.R config.R [agg=mean|onet00]
#   agg=mean   (default) unweighted mean over the O*NET codes within a broad code
#   agg=onet00 switch: only the ".00" O*NET codes (the SOC detailed codes themselves), then their mean
# Paper: combined exposure is beta (Figure 1 note, PAPER line 1257; footnote 3, lines 255-258);
# automating is alpha, augmentative is (beta - alpha) x 2 (Table 1 note, lines 874-876).
suppressMessages(library(data.table))
a <- commandArgs(trailingOnly = TRUE); cfg <- a[1]
agg <- sub("^agg=", "", grep("^agg=", a, value = TRUE)); if (!length(agg)) agg <- "mean"
WORK <- dirname(normalizePath(cfg)); source(cfg)
e <- fread(P$elou)
setnames(e, c("onet","title","alpha","beta","gamma","h_alpha","h_beta","h_gamma"))
e[, broad := gsub("-", "", substr(onet, 1, 6))]
e[, detailed := gsub("-", "", substr(onet, 1, 7))]
if (agg == "onet00") e <- e[grepl("\\.00$", onet)]
s <- e[, .(beta = mean(beta), alpha = mean(alpha), aug = mean(2 * (beta - alpha)),
           n_onet = .N, titles = paste(unique(title), collapse = " | ")), by = broad]
setorder(s, -beta, broad)
s[, rank_beta := frank(-beta, ties.method = "min")]
out <- file.path(P$out, if (agg == "mean") "occ5_scores.csv" else paste0("occ5_scores_", agg, ".csv"))
fwrite(s, out)
cat("aggregation:", agg, " broad codes:", nrow(s), " written:", out, "\n")
# Check: top 20 against the Figure A.5 note (PAPER lines 1709-1716), in the note's order.
paper20 <- c("15202","43908","43402","27309","43202","15209","15125","43305","43904","43911",
             "41904","43902","15124","43303","43302","27304","43407","15129","15204","43415")
top <- s[1:25, .(rank_beta, broad, beta = round(beta, 4), in_paper_top20 = broad %in% paper20,
                 paper_pos = match(broad, paper20), titles = substr(titles, 1, 60))]
print(top)
cat("paper top-20 codes found in our top 20:", sum(paper20 %in% s$broad[1:20]), "of 20\n")
miss <- setdiff(paper20, s$broad[1:20])
if (length(miss)) print(s[broad %in% miss, .(broad, rank_beta, beta, titles = substr(titles, 1, 60))])

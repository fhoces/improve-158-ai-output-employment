# Occupation code maps to SOC 2018 broad codes (5 digits, hyphen removed), used by 02_exposure.R.
# Inputs are the two XW42 files (Census 2010 to 2018 occupation crosswalk; BLS SOC 2010 to 2018 crosswalk).
suppressMessages({library(data.table); library(readxl)})
# A SOC 2018 code (or an aggregate such as 15-12XX or 11-2030) to the ELOU broad codes it covers.
# fallback=TRUE: a code with no ELOU score (the "All Other" codes, which O*NET does not rate) takes the broad
# codes that share its first 4 digits, else its first 3 digits (minor group). Unstated choice, recorded.
soc_to_broad <- function(soc, broad_list, fallback = TRUE) {
  s <- gsub("[^0-9X]", "", toupper(soc))
  if (nchar(s) < 2) return(character(0))
  b5 <- substr(s, 1, 5)
  if (!grepl("X", b5) && b5 %in% broad_list) return(b5)
  p <- if (grepl("X", b5)) sub("X.*$", "", b5) else sub("0+$", "", b5)
  if (nchar(p) >= 3 && p != b5) { r <- broad_list[startsWith(broad_list, p)]; if (length(r)) return(r) }
  if (!fallback) return(character(0))
  for (k in 4:3) { p <- substr(sub("X.*$", "", s), 1, k); if (nchar(p) == k) { r <- broad_list[startsWith(broad_list, p)]; if (length(r)) return(r) } }
  character(0)
}
bls_table <- function(xlsx) {
  b <- as.data.table(read_excel(xlsx, col_names = FALSE, skip = 9, .name_repair = "minimal"))
  setnames(b, c("soc10","t10","soc18","t18")); b <- b[!is.na(soc10) & !is.na(soc18)]
  b[, s10 := gsub("-", "", soc10)]; b
}
# SOC 2010 code (6 characters, may hold X or end in zeros for an aggregate) to broad codes through the BLS file.
soc10_to_broad <- function(cd, b, broad_list, fallback = TRUE) {
  cd <- gsub("[^0-9X]", "", toupper(cd))
  if (!grepl("X", cd) && cd %in% b$s10) socs <- b[s10 == cd, soc18]
  else { p <- if (grepl("X", cd)) sub("X.*$", "", cd) else sub("0+$", "", cd)
         socs <- if (nchar(p) >= 3) b[startsWith(s10, p), soc18] else character(0) }
  br <- unique(unlist(lapply(socs, soc_to_broad, broad_list = broad_list, fallback = fallback)))
  if (!length(br)) br <- soc_to_broad(cd, broad_list, fallback = fallback)
  br
}
# Default map: IPUMS OCC2010 read as a 2010 Census code; its SOC 2010 code from XW42's Census sheet (column 1);
# then the BLS SOC 2010 to 2018 file; then the broad code.
census2010_map <- function(xlsx_census, xlsx_bls, broad_list, fallback = TRUE) {
  x <- as.data.table(read_excel(xlsx_census, sheet = "2010 to 2018 Crosswalk ", col_names = FALSE, .name_repair = "minimal"))
  setnames(x, c("soc10","c10","t10","soc18","c18","t18"))
  x <- x[-(1:4)][!is.na(c10) & grepl("^[0-9]{4}$", trimws(c10)) & !is.na(soc10) & grepl("[0-9]", soc10)]
  b <- bls_table(xlsx_bls)
  m <- x[, .(broad = soc10_to_broad(soc10, b, broad_list, fallback)), by = .(c10, soc10)]
  unique(m[, .(code = as.integer(c10), broad)])
}
# Switch occ=occsoc: IPUMS OCCSOC (SOC 2010 based in most samples, as far as I know) through the BLS file.
occsoc_map <- function(codes, xlsx_bls, broad_list, fallback = TRUE) {
  b <- bls_table(xlsx_bls)
  rbindlist(lapply(unique(codes), function(cd) { br <- soc10_to_broad(cd, b, broad_list, fallback)
    if (length(br)) data.table(code = cd, broad = br) else NULL }))
}

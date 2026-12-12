# Paths for the row 158 improvement. Every script is run as
#   Rscript code/<script>.R <path to this file>
# and sets WORK to the folder that holds this file before sourcing it. All paths are relative to WORK.
FETCHED <- file.path(dirname(WORK), "materials-fetched")
P <- list(
  ipums_csv  = file.path(FETCHED, "ipums", "usa_00013.csv.gz"),
  bea_zip    = file.path(FETCHED, "bea", "SAGDP.zip"),
  qcew_dir   = file.path(FETCHED, "qcew"),
  elou       = file.path(WORK, "inputs", "occ_level.csv"),
  xw_census  = file.path(WORK, "inputs", "2018-occupation-code-list-and-crosswalk.xlsx"),
  xw_soc     = file.path(WORK, "inputs", "soc_2010_to_2018_crosswalk.xlsx"),
  out        = file.path(WORK, "out"),
  test       = file.path(WORK, "test")
)

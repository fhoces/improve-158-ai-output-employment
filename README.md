# Improvement of "AI, Output, and Employment" (Johnston and Makridis)

Andrew Johnston and Christos A. Makridis, "AI, Output, and Employment", CESifo Working Paper 12579, 2026.

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds the code of one improvement made by the census of quantitative analyses of AI and the US economy.
It was carried out on 11 December 2026. It holds code, notes, a test and our own small result tables. It holds no
input data.

## What is original and what is improved

| Folder | What it holds | Who wrote it |
|---|---|---|
| `original/` | A README: the authors published no code or data, and where we looked | (nothing of the authors' to copy) |
| `improved/` | R code for the whole chain from public raw data to the paper's Figure 1 (exposure index, state by industry panels, event studies), every unstated choice a switch, our result tables and checks | the census project |

## How to get the data

All inputs are public. None is in this repository. Addresses and sha256 of the copies used are in
`improved/inputs/SOURCES.tsv`.

- **IPUMS USA** (free registration at usa.ipums.org): an extract with samples 2000 5%, ACS 5-year 2005-2009,
  2010-2014, 2011-2015 and 2015-2019; employed persons only (EMPSTAT = 1); variables STATEFIP, PERWT, EMPSTAT,
  CLASSWKR, OCC, OCC2010, OCCSOC, IND, INDNAICS, MULTYEAR (IPUMS adds the rest); CSV.
- **BEA** state GDP by industry, the SAGDP zip (vintage of 30 September 2026 was used; the paper used an earlier one).
- **BLS QCEW** annual averages, one zip per year, 2017 to 2024.
- **Eloundou et al.'s** occupation scores (occ_level.csv of their public package), the **Census** 2018 occupation
  code list and crosswalk, and the **BLS** SOC 2010 to 2018 crosswalk, in `improved/inputs/`.

Layout: put the IPUMS, BEA and QCEW files in a folder `materials-fetched/` beside `improved/`, as `ipums/`, `bea/`
and `qcew/` (see `improved/config.R`).

## Running

R with data.table, fixest and readxl. The scripts and their order are in `improved/README.md`.

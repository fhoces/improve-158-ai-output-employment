# Row 158 improvement: "AI, Output, and Employment" (Johnston and Makridis, CESifo WP 12579, March 25, 2026)

Code in R, written from the paper (the authors published no code and no data), that builds the state by NAICS-3
AI exposure index from Eloundou et al.'s occupation scores and IPUMS ACS occupation shares, assembles the state by
industry by year panel of QCEW employment and BEA real GDP, and estimates the paper's event study (equation 3).
Built 2026-12-11 by an Opus 5.5 implementer under the plan improve/plans/158.md of the census project.

Result: level 5 of 7. The chain runs to Figure 1 and does not match. Marks: our code; sample not pinned (Table 2
gate failed; Table 1 cell means +36 percent employment, +57 percent establishments); output mapping not pinned (S7);
BEA vintage later than the paper (S6); past a failed gate; unstated choices listed below.

Paper lines below are lines of the paper's text file in the census database (database/text/158/4.txt).

## Folders
- WORK (this folder): config.R, CHOICES.md (every choice and result, dated, in the order made), inputs/, code/,
  out/, test/.
- FETCHED = ../materials-fetched/: ipums/, bea/, qcew/, each with SHA256.txt and SOURCE.txt (fetched by the
  coordinating agent; IPUMS through the project lead's account).

## Inputs, sources and sha256
| File | Source | sha256 |
|---|---|---|
| inputs/occ_level.csv | Eloundou, Manning, Mishkin and Rock, public package (census row 29) | 40c74f53de40aec91c0017d80690cbba915f83a8bb414bcf2f884692f1749acb |
| inputs/2018-occupation-code-list-and-crosswalk.xlsx | US Census Bureau (copy from census row 42's package) | fee29336908faaf9ae2f255c721dca6815cb910af0fe1dab699c83f6d8833716 |
| inputs/soc_2010_to_2018_crosswalk.xlsx | BLS, November 2017 (copy from census row 42's package) | f3a847561562d3e5a30eb848f2902a5f7b02e9c48b3d7f2cc8879899fbc242a7 |
| FETCHED/ipums/usa_00013.csv.gz | IPUMS USA extract 13: 2000 5%, ACS 5-year 2005-09, 2010-14, 2011-15, 2015-19; employed persons; 21 columns | 6c4ef4da594a41050ff6926792fab30e7a9fd34b5f35eac0232a459120df5d02 |
| FETCHED/ipums/usa_00013.xml | IPUMS DDI | bf6d89b31cac78130fe6433a604cc5465b17e848c050c19cb8ce1def9acc4ef0 |
| FETCHED/ipums/usa_00013.cbk | IPUMS codebook | c6385d17da059c7e0b5c9ea1cff95a2628cefed7e9e6fcfe6d98d7ff6df546f5 |
| FETCHED/bea/SAGDP.zip | apps.bea.gov/regional/zip/SAGDP.zip, fetched 2026-12-12T05:08Z; SAGDP9 "Last updated: September 30, 2026" | 3d3c5bc7bd243138cd4ec07d6f5e862bdb533683a538c3a6db61aa2fbc7085ef |
| FETCHED/qcew/<year>_annual_singlefile.zip, 2017-2024 | BLS QCEW annual single files, fetched 2026-12-12T05:11Z | in FETCHED/qcew/SHA256.txt |

All hashes were checked against SHA256.txt before use (and the three copies against their originals,
inputs/SOURCES.txt).

## Scripts, in order (run from WORK: `Rscript code/<script> config.R [switch=value ...]`)
| Script | Plan action | What it does | Main output |
|---|---|---|---|
| config.R | | all paths, relative to WORK | |
| code/00_ipums_read.R | 3 | rows and summed PERWT per sample; slim copy | out/ipums_check.csv, out/ipums_slim.rds |
| code/00_bea_check.R | 4 | areas, lines, industry classification, flags per year | printed |
| code/00_qcew_read.R | 5 | rows per year and ownership, suppressed cells, NAICS 2022 code change; slim copy | out/qcew_slim.rds |
| code/01_scores.R | 6 | ELOU to 440 SOC 2018 broad codes (beta, alpha, 2 x (beta - alpha)) | out/occ5_scores.csv |
| code/lib_occ.R | 8 | occupation code maps to broad codes | |
| code/02_exposure.R | 8 | shares by cell, winsorizing, cell indexes, theta and Herfindahl | out/exposure_cells_<tag>.csv, out/theta_<tag>.csv, out/grid_block1.csv |
| code/03_qcew.R | 9 | QCEW panel joined to exposure; Table 1 checks | out/panel_qcew_<tag>.csv, out/grid_block2.csv |
| code/run_grid.sh | 8, 9 | the 12 grid runs (bash code/run_grid.sh) | out/log_02_*.txt, out/log_03_*.txt |
| code/pick_grid.R | 8 | the pick rule fixed before the grid | out/grid_scored.csv |
| code/04_event.R | 10 | equation 3 with fixest; Table 2 gate | out/table2_col2.csv, out/table2_col2_w2019.csv, out/table2_col3.csv |
| code/05_output.R | 12 | BEA real GDP by cell and year; Table 1 output checks | out/panel_output.csv, out/panel_output_split.csv, out/output_checks.csv |
| code/06_figure1.R | 13 | Figure 1 event study, run once; match rule | out/figure1_coefs.csv, out/figure1.png |

Tests and diagnostics (test/): test_occmap.R (crosswalk coverage), diag_ipums_codes.R and diag_n_codes.R (industry
codes, panel size), diag_table1_means.R (Table 1 means under other weightings, diagnostic only),
test_event_madeup.R (made-up rows; checks that 04_event.R recovers known effects; no number from it is kept).

## Switches (default first) and the paper lines they rest on
| Script | Switch | Values | Paper |
|---|---|---|---|
| 01 | agg | mean (unweighted over O*NET codes in a broad code), onet00 | Figure A.5 note, lines 1709-1716 (5-digit codes); not stated |
| 02 | occ | occ2010 (2010 Census code, its SOC 2010 code from the Census sheet, BLS SOC 2010 to 2018, broad code), occsoc | not stated |
| 02 | fallback | yes ("All Other" codes take their 4-digit, else minor-group broad codes), no | not stated |
| 02 | waves | fn4 (2000, 2005-09, 2010-14, 2015-19), notes (2000, 2005-09, 2011-15, 2016-19) | footnote 4, lines 260-261; table notes, lines 871, 1251 (the two disagree) |
| 02 | pool | persons (PERWT pooled across waves), wavemean | line 260 ("we pool multiple ACS waves") |
| 02 | ind | drop (digit-only NAICS-3; 2000: 421 to 423, 422 to 424, 513 and 514 dropped), spread2 | line 290 (state x 3-digit NAICS); not stated |
| 02 | wins | clip (1st and 99th percentiles of positive shares, not renormalized), renorm | line 262 |
| 03 | own | private, all | not stated |
| 03 | codes | asis (NAICS 2022 codes as published, unbalanced panel), stable | not stated |
| 04, 06 | zs | cells (employee-weighted mean and sd across cells), unw, cellyears | line 1253 ("Exposure z-scored") |
| 04, 06 | w | same (same-year employment), emp2019 | line 1260 (year not stated) |
| 04 | index | E_beta, E_alpha, E_aug | line 1257 (beta); Table 1 note, lines 874-876 |
| 05 | map | line (most detailed BEA line containing the cell), split (line GDP by QCEW employment share) | lines 2760-2761 (another BEA series); not stated |
Also not stated, fixed: all employed persons, every class of worker; a person reaching k broad codes counts PERWT/k
in each.

## Frozen choices
Grid run g10: occ2010, fallback yes, waves fn4, pool persons, ind drop, wins renorm, QCEW private, codes as is;
z-score zs=cells (mean 0.3617, sd 0.1024 in raw units); weights same-year employment; FE state x industry,
state x year, industry x year; SE clustered by state; BEA map=line. g10 was picked by the pick rule (sum of
absolute relative gaps over seven Block 1 and 2 checks), written in CHOICES.md before the grid ran.

## Checks, ours (frozen choices) against the paper
| Check | Ours | Paper | Result |
|---|---|---|---|
| IPUMS samples and areas | 5 samples, 51 areas each, 34.8 million rows | | pass |
| BEA SAGDP9 | 51 areas, 92 lines, 1 to 7 (L) cells per year | | pass |
| QCEW | 51 areas, 4,457 to 4,612 private NAICS-3 rows per year | | pass |
| Broad codes | 440 | 440 (plan) | pass |
| Top 20 by beta (Figure A.5) | top 5 in order; 18 of 20 | lines 1709-1716 | near |
| Cells in all four waves (Table A.2) | 4,087 | 3,933 (lines 1813-1815) | +3.9 percent (plan band 2, S3 band 5) |
| Theta sum | 1 | 1 | pass |
| Herfindahl | 0.0179 | 0.0356 (line 1555) | miss |
| Theta top 10 / bottom 10 by name | 3 / 3 of 10 | lines 1557-1567 | miss |
| Panel N | 30,391 (30,369 without singletons) | 30,243 (line 867); 30,221 (line 943) | +0.5 percent, pass |
| Combined exposure sd | 0.1034 | 0.101 | pass |
| High minus low exposure | 0.160 | 0.123 | miss |
| Exposure mean, center=occ diagnostic | 0.013 (high 0.088, low -0.072) | -0.007 (0.070, -0.053) | miss |
| Employment, employee-weighted mean | 225,895 | 166,296 (lines 783-790) | +36 percent, fail |
| Establishments, employee-weighted mean | 21,018 | 13,404 | +57 percent, fail |
| Correlation of beta and alpha cell exposure | 0.93 | 0.31 (Figure A.6, line 1732) | miss (diagnostic) |
| Table 2 col 2, 2021-2024 | -0.020, -0.033, -0.027, -0.040 | .010, .032, .040, .039 | GATE FAIL |
| Same, 2019 weights | -0.022, -0.037, -0.033, -0.044 | | FAIL |
| Table 2 col 3, 2021-2024 | 0.003, -0.005, -0.000, -0.001 | .011, .022, .026, .026 | FAIL |
| Log real output mean, sd, high, low | 9.62, 1.43, 10.02, 9.16 | 9.32, 1.41, 9.55, 9.20 (lines 811-817) | FAIL (S7); map=split 9.25, 1.47, 9.59, 8.86, also FAIL |
| Real output level | 35,433 | 25,935 (line 804) | miss |

Unresolved: Table 1's automating (-0.051) and augmentative (0.039) means (lines 843-851) do not follow from a
common centering of the combined mean; this may be an unstated normalization. The paper's high and low exposure
groups have very different mean employment (89,991 and 211,838); ours do not (203,751 and 251,449).

Note: the Table 2 rows list industry x state, state x year and industry x year fixed effects (lines 946, 950, 954)
while its note says "conditional on state × industry and year fixed effects" (line 963); the same holds for lines
1214-1231. Equation 3 (lines 414-437) and Figure 1's axis note (line 1253) have all three; we ran the three.

## Gate failure and ruling
The hard gate of action 10 (Table 2 column 2, 2021-2024 within one printed standard error, same sign, N within
1 percent of 30,221) failed under the frozen choices and under the weight switch (Stop S5). The regression code
recovers known effects on made-up rows. Ruling of the project lead, 2026-12-11: "Go on, mark the gap". Actions 11
to 13 then ran once on the frozen choices, labelled "past a failed gate"; nothing was chosen after seeing a result.

## Figure 1 and the verdict
| Year | Ours b [se] | exp(b) - 1 | Paper's drawing | Paper's text |
|---|---|---|---|---|
| 2017 | -0.056 [0.017] | -5.5% | -0.027 | |
| 2018 | -0.044 [0.014] | -4.3% | 0.004 | |
| 2019 | -0.039 [0.013] | -3.8% | -0.018 | |
| 2021 | -0.027 [0.010] | -2.6% | 0.068 | about 0.065 |
| 2022 | -0.040 [0.013] | -4.0% | 0.089 | 0.085 |
| 2023 | -0.030 [0.015] | -2.9% | 0.097 | 0.095 to 0.10 |
| 2024 | -0.037 [0.019] | -3.6% | 0.094 | 0.095 to 0.10 |
N 30,367. Drawing values read by the triage (census wiki page of the row); text values at lines 472-475.

Match rule (plan, L6 proposal): exp(b2021) - 1 rounds to 7 percent (the abstract's number, lines 102-103), positive,
and the 2017-2019 intervals cross zero. Ours: -2.65 percent, negative, no pre-period interval crosses zero:
NO MATCH. L6 alternative (2024 rounds to 10 percent): -3.6 percent, NO MATCH. Brief's 4 percent band: outside.
Level: 5 of 7.

## Not built
Table 2 column 1 (needs the PCE deflator, line 292); the ACS wage regressions (Table 3); the other figures and
appendix tables. No archived BEA vintage was looked for.

## Rerun
```
cd <WORK>
Rscript code/00_ipums_read.R config.R      # 30 s, 5 GB of memory
Rscript code/00_bea_check.R config.R
Rscript code/00_qcew_read.R config.R
Rscript code/01_scores.R config.R
bash code/run_grid.sh                       # remove out/grid_block1.csv and out/grid_block2.csv first
Rscript code/pick_grid.R config.R
Rscript code/04_event.R config.R dep=emp out=table2_col2.csv
Rscript code/04_event.R config.R dep=emp w=emp2019 out=table2_col2_w2019.csv
Rscript code/04_event.R config.R dep=estab out=table2_col3.csv
Rscript code/05_output.R config.R           # remove out/output_checks.csv first; add map=split for the switch
Rscript code/06_figure1.R config.R
Rscript test/test_event_madeup.R            # then copy test/madeup_panel.csv to out/ and run
                                            # Rscript code/04_event.R config.R file=madeup_panel.csv zs=unw out=zz.csv
```

# Improvement report: AI, Output, and Employment

| | |
|---|---|
| Study | AI, Output, and Employment |
| Authors | Andrew Johnston and Christos A. Makridis, 2026 |
| Version used | CESifo Working Paper 12579 (55 pages with the online appendix) |
| Census score before | 3 of 7: method described in detail; no code or data published |
| Census score after | 5 of 7: the chain runs from public raw data and misses the paper's result; marks "our code", "sample not pinned", "output mapping not pinned", "later BEA vintage", "past a failed gate" |
| Date | 11 December 2026 |
| Done by | Claude Opus 5.5 (implementer) and Claude Opus 5.5 (coordination, adviser and data downloads), under the census project's improvement protocol |
| Cost | About 10 dollars at list prices (implementer 5.48; coordination, downloads and filing about 4) |

## 1. Summary

The paper finds that state by industry cells more exposed to AI saw real output rise about 7 percent after 2020
relative to less exposed cells, but the authors published no code and no data. This repository rebuilds the whole
chain in R from public raw data: the exposure index from occupation scores and census occupation shares, the
employment and output panels, and the event studies of Table 2 and Figure 1. The chain runs and misses: our 2021
output coefficient is -0.027 against the paper's +0.065, so the result is not reproduced; the score of 5 records a
chain that runs, with its gaps named.

## 2. What the authors published

The working paper and an earlier edition. No code, no data. Where we searched, on 9 December 2026, is in
`original/README.md`.

## 3. What was improved

`improved/code/` holds, in order: readers and checks for the IPUMS, BEA and QCEW files; the occupation scores at
5-digit SOC (`01_scores.R`); the occupation shares by state by 3-digit industry and the exposure index
(`02_exposure.R`); the employment panel from QCEW (`03_qcew.R`); a grid of the unstated choices with a pick rule fixed
before any result (`run_grid.sh`, `pick_grid.R`); the event study with its gate against Table 2 (`04_event.R`); the
output panel from BEA (`05_output.R`); and Figure 1 (`06_figure1.R`). `improved/out/` holds our result tables and
the figure.

## 4. How it was checked

Against the paper's printed values (`improved/README.md` has the full table): the occupation scores give the paper's
top 5 occupations in order and 18 of its top 20; the panel has 30,391 cell-years against 30,243 (+0.5 percent); the
exposure index has a standard deviation of 0.103 against 0.101. Two checks failed: Table 1's average cell employment
is 36 percent higher than the paper's (establishments 57 percent), and the Table 2 event study, the plan's hard gate,
has the opposite sign (our post-2020 employment coefficients are about -0.02 to -0.04, the paper's +0.01 to +0.04).
The census project's lead ruled to go on once on the frozen choices and mark the gap. Figure 1 then misses: -0.027 in
2021 against +0.065. The event-study code recovers known effects on made-up rows. The coordinating agent reran
Figure 1 from a fresh copy and got the same file byte for byte.

## 5. What it does not do

It does not reproduce the paper's result. It does not explain the gap: the most likely source is a different set or
composition of state by industry cells, which no listed choice reaches. It does not use the BEA vintage the paper
used. It does not build Table 2 column 1 (it needs a price deflator) or the paper's other tables.

## 6. Choices the paper does not state

Each is a switch with a default, listed with the paper line it rests on in `improved/README.md` and
`improved/CHOICES.md`: the occupation crosswalk; the fallback for "All Other" occupations; the survey waves (the
paper names two different lists); pooling across waves; the 3-digit industry codes, including the 2022 NAICS change
in QCEW; winsorizing; ownership; the z-score; the weights; and the BEA line mapping. The paper's notes to Tables 2 and
4 name different fixed effects from the rows of the same tables; the code uses the three of the paper's equation 3.

## 7. How to get the data

All inputs are public: IPUMS USA (free registration), BEA state GDP by industry, BLS QCEW, Eloundou et al.'s
occupation scores, and the Census and BLS occupation crosswalks. Addresses, the IPUMS extract's definition and the
sha256 of each file used are in `improved/inputs/SOURCES.tsv`. The repository holds no input data.

## 8. How to run it

R with data.table, fixest and readxl. Put the downloaded files as described in `README.md`, then run the scripts in
the order of `improved/README.md` (each as `Rscript code/<script>.R config.R`).

## 9. Files

`original/`: a README on what the authors published and where we searched. `improved/`: `code/` (the scripts and
`config.R`), `test/` (the made-up test and diagnostics), `out/` (our tables: the Table 2 and Figure 1 results, the
grid, the checks, the figure), `inputs/SOURCES.tsv`, `CHOICES.md` (every choice and ruling, in order) and `README.md`.

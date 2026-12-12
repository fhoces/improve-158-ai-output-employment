# Row 158 improvement: choices and progress

## Action 1 (L looks)
The coordinating agent's brief of 2026-12-11: the gate of 9 December is done; the looks L1 to L4 in the
project lead's Chrome do not block the build. Taken as "go".

## Done before the stop at action 7 (2026-12-11)
- Action 2: WORK and its folders made; inputs copied, three sha256 equal the plan's (inputs/SOURCES.txt). Disk: 2.6 TB free.
- Action 3: IPUMS extract 13, sha256 of the three files OK. Codebook lists the 21 variables and the five samples.
  Rows and summed PERWT per sample in out/ipums_check.csv (51 areas in each sample).
- Action 4: BEA SAGDP.zip sha256 OK. SAGDP9: 51 areas, 92 lines each, industry classification per line,
  unit millions of chained 2017 dollars, (L) cells only (1 to 7 per year, 2017-2024), no (D). Vintage: "Last updated:
  September 30, 2026-- revised statistics for 2018-2025" (later than the paper's March 25, 2026; mark, S6).
- Action 5: QCEW 2017-2024 sha256 OK. 51 areas. Private NAICS-3 rows 4,457 to 4,612 per year, 190 to 253
  suppressed. NAICS 2022 code change: 442 443 446 447 448 451 452 453 454 511 515 end in 2021; 449 455 456 457 458
  459 513 516 start in 2022.
- Action 6: out/occ5_scores.csv, 440 broad codes. Top 5 by beta in the paper's order; 18 of the paper's top 20 in
  our top 20; the other two (15204, 43415) at our ranks 21 and 22; ours has 43401 (rank 18) and 17206 (rank 20).

## Action 7: waiting for the coordinating agent's answers
Answered by the coordinating agent, 2026-12-11. Every alternative stays a switch.

(a) Occupation codes. Default: IPUMS OCC2010 read as a 2010 Census code, XW42's Census 2010 to 2018 crosswalk to
2018 SOC code(s), then the broad code (first 6 characters, hyphen removed). An aggregate SOC entry takes every ELOU
broad code it covers; a code reaching several broad codes takes the unweighted mean. Switch occ=occsoc: IPUMS OCCSOC
per sample with the BLS SOC 2010 to 2018 file. Unstated choice: the paper states no crosswalk.
(b) Waves. Default: footnote 4 (PAPER lines 260-261), 2000, 2005-2009, 2010-2014, 2015-2019 (samples 200001,
200905, 201403, 201903). Switch waves=notes: the table notes' list (lines 871, 1251), 2000, 2005-2009, 2011-2015,
2016-2019 (201903 restricted to MULTYEAR 2016-2019). The two passages of the paper name different waves; the
footnote is the sentence that defines the construction.
(c) Pooling. Default: persons pooled with PERWT across waves, one set of shares per cell. Switch pool=wavemean: the
mean of each wave's shares.
(d) Industry. Default: NAICS-3 = first 3 characters of INDNAICS when all digits; 2-digit and letter codes dropped;
2000 sample 421 to 423 and 422 to 424, its 513 and 514 (NAICS 1997) dropped; QCEW codes as they are, so cells with
codes changed in 2022 end in 2021 and the new codes leave the panel (unbalanced). Switch ind=spread2: a 2-digit or
letter ACS code's persons spread to every NAICS-3 under it. Switch codes=stable (panel stage): 2022 codes mapped
back to groups stable over 2017-2024. Unstated: the paper does not mention the NAICS 2022 change.
(e) Winsorizing. Default: shares clipped at the 1st and 99th percentiles over positive cell x occupation shares,
not renormalized. Switch wins=renorm: renormalized to sum 1 within cell after clipping.
(f) Centering. Regressions: exposure centered on the employee-weighted mean and divided by the employee-weighted sd
over the cells of the estimation sample (z-score). Table 1 check, diagnostic only, two centerings reported against
-0.007 and 0.101: the default (employee-weighted mean removed, raw units) and center=occ (beta minus its unweighted
mean over the 440 broad codes before aggregation, no division). Nothing is chosen after seeing a regression result.
Unresolved: Table 1's automating (-0.051) and augmentative (0.039) means do not equal what a common centering would
give from the combined mean (lines 843-851); this may be an unstated normalization.

## Choices made while writing action 8 (unstated in the paper), 2026-12-11
- Occupation path, refined from (a): XW42's Census sheet has merged 2018 rows above the 2010 rows they absorb, so
  its 2018 columns cannot be read row by row. The default uses, for each 2010 Census code, its SOC 2010 code
  (column 1 of the same sheet), then XW42's BLS SOC 2010 to 2018 file, then the broad code. Coverage: all OCC2010
  codes but the four military codes (0.25 percent of PERWT; no Eloundou score).
- "All Other" SOC codes (for example 43-9199) have no O*NET rating. Default fallback=yes: they take the broad codes
  sharing their first 4 digits, else first 3 (minor group). Switch fallback=no: such persons are dropped. Not in the grid.
- A person whose code reaches k broad codes counts PERWT/k in each (so the cell index equals the unweighted mean
  score of (a), and shares are by broad code for the theta diagnostics and the winsorizing).
- Persons: all employed (EMPSTAT 1), every class of worker. Unstated in the paper.
- ind=spread2: a code with no 3-digit reading spreads its persons evenly over the QCEW private NAICS-3 codes of 2017
  that start with its leading digits (23 to 236, 237, 238; 52M1 to 52x; 3MS to 31x-33x); a leading "4" alone (4MS, 4M)
  is ambiguous and dropped; 92 has no private QCEW code.

## Grid of action 8 and the pick rule (written before any grid run)
Runs (12): 1 default; 2 waves=notes; 3 pool=wavemean; 4 waves=notes pool=wavemean; 5 ind=spread2;
6 ind=spread2 waves=notes; 7 ind=spread2 pool=wavemean; 8 ind=spread2 waves=notes pool=wavemean; 9 occ=occsoc;
10 wins=renorm; 11 own=all (QCEW all ownerships, panel stage); 12 codes=stable (panel stage).
Pick rule: the combination with the smallest sum of absolute relative gaps over seven checks: cells present in all
four waves against 3,933 (Table A.2); Herfindahl against 0.0356; panel N against 30,243; employee-weighted sd of
combined exposure against 0.101; high minus low group mean of combined exposure against 0.123 (0.070 - (-0.053));
employee-weighted mean employment against 166,296; establishments against 13,404. Ties go to the default.
The theta name lists are reported, not scored. Regression results play no part.

## Grid result and pick (action 8, before action 10)
Scored by code/pick_grid.R (out/grid_scored.csv). Pick: g10 = occ2010, waves fn4, pool persons, ind drop,
wins renorm, QCEW private, codes as is (sum of gaps 1.793; next g04 2.070, default g01 2.073).
g10 against the paper: cells in all four waves 4,087 (3,933; +3.9 percent, outside the plan's 2 percent, inside S3's
5 percent); Herfindahl 0.0179 (0.0356); theta sum 1; top 10 by theta 3 of the paper's 10, bottom 10 3 of 10;
N 30,391 (30,243; +0.5 percent), 30,369 without singletons (30,221); combined exposure sd 0.1034 (0.101);
high minus low 0.160 (0.123); center=occ mean 0.0134 (-0.007), high 0.088 (0.070), low -0.072 (-0.053);
employee-weighted mean employment 225,895 (166,296; +36 percent) and establishments 21,018 (13,404; +57 percent):
these two fail the plan's 5 percent check under all 12 runs and under the other weightings tried in
test/diag_table1_means.R (diagnostic only). The paper's high and low group employment (89,991 and 211,838) are far
apart; ours are 203,751 and 251,449. Not resolved; may be a different cell set or weighting in the paper.
No stop: S3 and S4 are not triggered.

## Action 10 choices (z-score and weights), written before the regression ran
- z-score (default): E_beta of g10 minus its employee-weighted mean, divided by its employee-weighted sd, across
  the cells of the estimation sample; the cell weight is the cell's mean employment over its panel years.
  Switches zs=unw (cells unweighted) and zs=cellyears (cell-years weighted by same-year employment).
- Weights (switch 11): default same-year employment; w=emp2019 the cell's 2019 employment (cells with no 2019 row
  dropped under that switch).

## Action 10 result: gate FAILS, Stop S5 (2026-12-11)
Frozen choices g10, z-score over cells (employee-weighted; mean 0.3617, sd 0.1024 in raw units), weights same-year
employment, SE clustered by state, N 30,369 (22 singletons removed by fixest). Ours against Table 2 column 2:
2017 -0.064 [0.012] vs .005 [.015]; 2018 -0.060 [0.011] vs .016 [.014]; 2019 -0.052 [0.008] vs .013 [.014];
2021 -0.020 [0.006] vs .010 [.004]; 2022 -0.033 [0.011] vs .032 [.005]; 2023 -0.027 [0.012] vs .040 [.008];
2024 -0.040 [0.015] vs .039 [.012]. Weight switch (2019 employment, N 30,201): the same pattern, 2021 to 2024 from
-0.022 to -0.044. Gate: FAIL under both. Column 3 (establishments, frozen choices): 2017-2019 within one printed SE
(0.004, 0.008, 0.006); 2021 to 2024 0.003, -0.005, -0.000, -0.001 against .011, .022, .026, .026: FAIL.
Code check on made-up rows (test/test_event_madeup.R) recovers known effects; no number from it is kept.
Per the plan, the build stops before output (actions 11 to 13 not run).

## Ruling on S5 (project lead, through the coordinating agent, 2026-12-11): "Go on, mark the gap"
Actions 11 to 13 run once on the frozen choices (g10 and the defaults above), labelled "past a failed gate". No new
switch, no new reading, nothing chosen after seeing a result. Marks: our code; sample not pinned (Table 2 gate
failed; Table 1 cell means +36 percent employment, +57 percent establishments); BEA vintage later than the paper (S6).
Note (not a reading): the Table 2 rows list industry x state, state x year and industry x year fixed effects (PAPER
lines 946, 950, 954) while its note says "conditional on state × industry and year fixed effects" (line 963); the
same holds for lines 1214-1231. Equation 3 (lines 414-437) and Figure 1's axis note (line 1253) have all three; we
ran the three.

## Action 11 (BEA mapping), default taken without stopping, at the ruling
Default map=line: each NAICS-3 cell takes the real GDP of the most detailed BEA SAGDP9 line that contains it (its own
line where BEA has one, else the smallest containing line, after PAPER lines 2760-2761). A line made of 4-digit parts
(3361-3363, 3364-3366/3369, 5411, 5415, 5412-5419) does not contain a 3-digit code, so 336 takes durable goods (line
13) and 541 takes line 60 (54). Switch map=split: the containing line's real GDP split across its NAICS-3 cells by
their QCEW private employment share in that state and year. Under the ruling the default is kept whatever the Table 1
output checks of action 12 give; both mappings are reported. Cells with (L) are dropped.

## Action 12 result (past a failed gate)
Employee-weighted log real output, ours against Table 1 (9.32, sd 1.41, high 9.55, low 9.20; level 25,935):
map=line (default, kept at the ruling) 9.62, sd 1.43, high 10.02, low 9.16, level 35,433: FAIL.
map=split (switch) 9.25, sd 1.47, high 9.59, low 8.86, level 27,607: FAIL. Neither passes (S7); marked, not stopped,
under the ruling. 2 of 30,391 cell-years have no GDP ((L)).

## Action 13 result (past a failed gate), run once on the frozen choices (g10, map=line, same-year weights)
N 30,367 (22 singletons removed). Coefficients on log real output per 1 sd of exposure, 2020 = 0:
2017 -0.056 [0.017]; 2018 -0.044 [0.014]; 2019 -0.039 [0.013]; 2021 -0.027 [0.010]; 2022 -0.040 [0.013];
2023 -0.030 [0.015]; 2024 -0.037 [0.019]. Paper's drawing: -0.027, 0.004, -0.018, 0.068, 0.089, 0.097, 0.094.
Match rule (L6 proposal): b2021 = -0.0268 (-2.65 percent), not positive, pre-period intervals do not cross zero:
NO MATCH. L6 alternative (2024 rounds to 10 percent): -3.60 percent, NO MATCH. Brief's band: outside.
(The figure title was edited once after the run, from "rebuilt" to "built"; the second run gave identical coefficients.)

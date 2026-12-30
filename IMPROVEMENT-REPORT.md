# Improvement report: ICT and the demand for college workers in eleven countries, in R

| | |
|---|---|
| Study | Has ICT Polarized Skill Demand? Evidence from Eleven Countries over Twenty-Five Years |
| Authors | Guy Michaels, Ashwini Natraj and John Van Reenen, 2014 |
| Version used | Review of Economics and Statistics 96(1), 60-77, https://doi.org/10.1162/rest_a_00366, for the authors' files. The printed numbers come from the working paper of June 2010 (NBER Working Paper 16138, https://www.nber.org/papers/w16138), because the journal's page refused an automatic request |
| Census score before | 3 of 6: code and data are public, and the code needs Stata, a licensed program |
| Census score after | 5 of 6: the main result runs again with free software from the authors' processed data; marks "our translation; our code for the last step; the authors' processed data" |
| Date | 24 December 2026 |
| Done by | Claude Opus 5.6 (claude-opus-5-6), under the census project's improvement protocol |
| Cost | 2.93 dollars at API list prices: 1.75 for the searches, the code and its checks and 1.18 for the second check and this repository |

## 1. Summary

The authors published their data, their Stata code and their results, but the code needs a Stata licence, and the step from the regressions to the share of growth explained by technology has no script. This improvement translates the six regressions to R and adds a script for that last step. All coefficients and errors have the digits of the authors' result file, and the share explained by information and communication technology (ICT) comes out as 22.33 percent with full controls (22.14 printed) and 27.96 percent with no controls (27.72 printed).

## 2. What the authors published

- **The package.** Harvard Dataverse, https://doi.org/10.7910/DVN/25496, public domain (CC0), one archive of 5.6 MB. It holds the data files, the Stata code and the result files of the article. The table used here is Table 6 of the working paper. In the package it is Appendix Table A4.
- **The working paper**, from NBER. The journal's page refused an automatic request on 1 December 2026, so the printed article was not read. The coefficients in the package are the ones printed in the working paper.
- **What the package does not hold.** A script for the last step of the table, and a script that builds the data file with all sectors from EU KLEMS and the other sources.
- **Other places.** Searches by title on GitHub and Zenodo on 1 December 2026 found nothing. OSF was not searched: its search was down on 1 December and refused an automatic request on 24 December 2026.

## 3. What was improved

- **The estimator.** One R function does weighted least squares, the same with country terms taken out, and two-stage least squares, all with robust errors. It uses only base R. It replaces the Stata commands `reg`, `areg` and `ivreg`.
- **The six regressions** of the authors' file `mnvr_taba4.do`, the two first stages, and the instrument, which is built from ICT use 24 years before.
- **The last step of Table 6.** The share explained is the coefficient times the mean change of ICT, divided by the mean change of the college share of the wage bill. The authors' package has no script for it. Ours computes the means from the data.
- **The tables of means** by country and by industry (Tables 1 and 2 of the working paper), as a further check of the weights.

The code is in `code`, the printed numbers in `test`, and the results in `out`.

## 4. How it was checked

The checks were run by the model that made the translation, and then again by a second agent. `out/checks.txt` lists each one with its pair of numbers.

- **Rule set before the first run.** The six ICT coefficients must round to the authors' result file, and the percents of columns 5 and 6 must lie within 4 percent of the print. Both columns had to pass.
- **Column 6, the headline.** Coefficient 121.63 against 121.63. Share 22.33 percent against 22.14, a gap of 0.85 percent. Passed.
- **Column 5.** Coefficient 152.30 against 152.30. Share 27.96 percent against 27.72, a gap of 0.86 percent. Passed.
- **All six regressions.** The 30 coefficients, 30 standard errors, 6 numbers of observations and 5 R squared have the digits of the authors' result file. So do the 36 numbers of the two first stages.
- **The instrument.** All 208 values equal the file that the authors saved in the middle of the chain.
- **The two means.** 10.0181 against 10.02 printed, and 0.01839 against 0.018 printed. The first is also the intercept of a regression in the authors' results, 10.02.
- **Printed digits of Table 6.** The rule does not ask for them. In columns 3 and 4, 16 of 18 cells have the printed digits, and the other two differ by 0.01. In columns 1, 2, 5 and 6, 13 of 20 do. The seven others are products and percents, and all seven depend on the ICT mean (section 6).
- **The tables of means.** All 586 cells agree with the authors' stored files to five digits. In the first run the two tables by country failed, because our comparison paired the countries in the wrong order. This was corrected. The regressions and Table 6 did not change.
- **Tests that must fail.** Least squares in place of instruments, no weights, no country terms, and an instrument from the wrong year. All seven cases fail the rule.
- **Planted errors.** Seven errors were put in copies of the code, one at a time. The checks caught each one (`log/clean_copy_and_planted.txt`).
- **Second check.** A new agent wrote its own version of the two regressions with instruments and of the two means, in Python, before reading this code. It found 22.33 and 27.96 percent as well. Its version takes the instrument by country, sector and year, not by position. It planted three more errors. One was not caught at first: the 1980 level of ICT in place of its change. The two have nearly the same mean (0.0179 and 0.0184), so the wrong one met the rule by chance, with 21.69 percent. A check was added that the mean used is the 2004 mean less the 1980 mean. No result changed.
- **Clean copy.** A run from a new folder gave identical output files.

## 5. What it does not do

- It does not build the data file of the regressions. The authors made it from EU KLEMS and other sources, with no script for that step in the package. It is used here as published.
- It does not cover the other tables and figures of the study.
- It was not compared with the printed article of 2014, only with the working paper and the authors' files.
- It does not judge the instrument. The authors themselves call this table a "back of the envelope" calculation.
- The study is about computers and communication technology, not about artificial intelligence.

## 6. Choices the paper does not state

The full list is in `out/choices.tsv`. The ones that matter:

- **Weights of the two means.** The table does not state them. We used each sector's 1980 share of its country's employment, on the 208 rows of the regressions. This was fixed in writing before our code computed the means. It was not a blind choice: an earlier reading of the study in the census had already computed the two means this way. The support is in the paper: Table 3, column 1, a regression on a constant alone with these weights, has the intercept 10.02 of Table 6. Without weights the share of column 6 would be 27.85 percent.
- **The file the ICT mean comes from.** The regressions use the finest sectors each country has. The tables of means use 27 industries in every country. The mean change of ICT is 0.01839 in the first file and 0.01824 in the second, and both print as 0.018. With the second, the shares of columns 1, 2, 5 and 6 are 13.16, 8.54, 27.72 and 22.14, against 13.16, 8.50, 27.72 and 22.14 printed. The printed table was probably made with this second mean, although column 2 does not fit it exactly. This was seen after our main number was computed, so the main number stays 22.33.
- **Which column is the main result.** The abstract says "up to a quarter". Columns 5 and 6 are the two estimates with instruments. Both are reported, and column 6, with full controls, is the headline.

## 7. How to get the data

Download the archive from https://doi.org/10.7910/DVN/25496 (no sign-in) and unpack it with any program that reads 7z files. Put these 11 files in one folder:

- from `dta`: `mnvr_fully_disaggregated_tables_dataset.dta`, `mnvr_anberd99_tables.dta`, `mnvr_ict_va_inst.dta`, `mnvr_taba4_intermediate.dta`, `mnvr_reshaped_variables_country_industry_means.dta`;
- from `results`: `mnvr_taba4.txt`, `mnvr_taba4firststage.txt`, `mnvr_tab5_labhs.txt`, `mnvr_tab3_panel_a.dta`, `mnvr_tab3_panel_b.dta`, `mnvr_tab4.dta`.

Their sha256 values are in `inputs/SOURCES.tsv`. This repository holds no data file and no code file of the authors.

## 8. How to run it

R 4.4.0 with the package haven 2.5.4 (to read the Stata files). The run takes a few seconds.

From the folder `improved/`:

    Rscript code/run_all.R <folder with the 11 files>

The command prints the checks and writes the results to `out`. It stops with a message if a file is missing. A failed check gives exit code 1. Lines that start with NOTE are for information and are not checks.

## 9. Files

All paths start in the folder `improved/`.

- `code/run_all.R`: runs everything. `code/estimator.R`: the estimator. `code/models.R`: the instrument and the regressions. `code/table6.R`: the last step. `code/means_tables.R`: the tables of means.
- `test/printed_table6.tsv`: the numbers of Table 6 as printed.
- `inputs/SOURCES.tsv`: files, addresses and checksums.
- `log/frozen.txt`: what was fixed before the first run. `log/run_notes.txt`: what changed after it. `log/clean_copy_and_planted.txt`: the run from a new folder and the planted errors.
- `out/checks.txt`: every check with its pair of numbers. `out/table6.tsv`: Table 6 from our run beside the print.
- `out/regressions_against_stored.tsv`: every coefficient and error beside the authors' result file. `out/means_against_stored.tsv`: the count of cells that agree in the tables of means.
- `out/choices.tsv`: the choices.

## Note of 29 December 2026: the 10 percent match rule

On 29 December 2026 the project lead changed the census project's match rule: a re-run number matches when it is within 10 percent of the printed number and in the same direction. The condition that it also round to the printed digits was dropped, and a printed bound is compared as the printed number. The rules for a match stated in this file are those in force when it was written (within 4 percent, and in some cases rounding to the printed digits). Under the new rule the level of this study, 5 of 6, does not change.

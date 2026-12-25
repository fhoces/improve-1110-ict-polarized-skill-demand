# Improvement of "Has ICT Polarized Skill Demand? Evidence from Eleven Countries over Twenty-Five Years" (Michaels, Natraj and Van Reenen)

Review of Economics and Statistics 96(1), 2014.

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds one improvement made by the census of quantitative analyses of AI and the US economy. The authors published their data,
their code and their results, but the code needs Stata, and the last step of the main table has no script. This work translates the six
regressions behind that table to R and adds a script for the last step: the share of the growth in demand for college workers that information
and communication technology (ICT) accounts for. Every coefficient and standard error has the digits of the authors' result file. The share is
22.33 percent with full controls (22.14 printed) and 27.96 percent with no controls (27.72 printed). Section 6 of the report gives the probable
source of the small gap. Everything is in `improved/`. It holds none of the authors' files.

## Where to get the original materials

- **The paper**: https://doi.org/10.1162/rest_a_00366. The printed numbers used here come from the working paper of June 2010,
  https://www.nber.org/papers/w16138.
- **The authors' data, code and results** (public, no sign-in, CC0): https://doi.org/10.7910/DVN/25496, one archive, `mnvr_data_post.7z`.
  Files and checksums: `improved/inputs/SOURCES.tsv`.

## Running

Download the archive and unpack it. Put the 11 files listed in section 7 of the report in one folder. Then, from the folder `improved/`:

```
Rscript code/run_all.R <the folder with the 11 files>
```

R with the package haven. It takes a few seconds. The result of every check is in `improved/out/checks.txt`.

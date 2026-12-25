# The improvement

The report is [../IMPROVEMENT-REPORT.md](../IMPROVEMENT-REPORT.md).

- `code/run_all.R`: the one command, `Rscript code/run_all.R <inputs folder>`. `code/estimator.R`: weighted least squares and two-stage least
  squares with robust errors. `code/models.R`: the instrument and the six regressions. `code/table6.R`: the last step of Table 6.
  `code/means_tables.R`: the tables of means by country and by industry.
- `test/printed_table6.tsv`: the numbers of Table 6 as printed.
- `inputs/SOURCES.tsv`: the files to download, with addresses and checksums.
- `log/`: what was fixed before the first run, what changed after it, and the planted errors.
- `out/`: the checks, the choices, Table 6 from our run, and the comparisons with the authors' stored results.

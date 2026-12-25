# Runs everything: Rscript code/run_all.R <folder with the authors' files>
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) stop("usage: Rscript code/run_all.R <folder with the authors' files>")
me <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]))
root <- dirname(dirname(me)); inputs <- args[1]; out <- file.path(root, "out"); dir.create(out, showWarnings = FALSE)
for (f in c("estimator.R", "models.R", "table6.R", "means_tables.R")) source(file.path(root, "code", f))
if (!requireNamespace("haven", quietly = TRUE)) stop("the R package haven is needed to read the Stata files")
need <- c("mnvr_fully_disaggregated_tables_dataset.dta", "mnvr_anberd99_tables.dta", "mnvr_ict_va_inst.dta", "mnvr_taba4_intermediate.dta",
          "mnvr_reshaped_variables_country_industry_means.dta", "mnvr_tab3_panel_a.dta", "mnvr_tab3_panel_b.dta", "mnvr_tab4.dta",
          "mnvr_taba4.txt", "mnvr_taba4firststage.txt", "mnvr_tab5_labhs.txt")
gone <- need[!file.exists(file.path(inputs, need))]
if (length(gone)) stop("missing in the inputs folder: ", paste(gone, collapse = ", "))
dta <- function(f) as.data.frame(haven::zap_formats(haven::zap_labels(haven::read_dta(file.path(inputs, paste0(f, ".dta"))))))
save_tsv <- function(d, f) write.table(d, file.path(out, f), sep = "\t", quote = FALSE, row.names = FALSE, na = "")
lines <- character(0); failed <- 0
check <- function(ok, text) { ok <- isTRUE(ok); if (!ok) failed <<- failed + 1; lines <<- c(lines, paste0(if (ok) "PASS  " else "FAIL  ", text)) }
note <- function(text) lines <<- c(lines, paste0("NOTE  ", text))
places <- function(s) ifelse(grepl("\\.", s), nchar(sub("^[^.]*\\.", "", s)), 0)
same_digits <- function(ours, target) !is.na(ours) & sprintf("%.*f", places(target), ours) == target   # ours rounded to the digits of the target

# Reader of the authors' result files (tables written by outreg2): one row for each number.
read_results <- function(f) {
  x <- strsplit(readLines(file.path(inputs, f), warn = FALSE), "\t")
  cols <- length(x[[1]]) - 1; name <- ""; res <- NULL
  for (l in x[-(1:2)]) {
    if (length(l) < 2 || !any(nzchar(l[-1]))) next
    is_se <- !nzchar(l[1]); if (!is_se) name <- l[1]
    v <- c(l[-1], rep("", cols))[1:cols]; j <- which(nzchar(v))
    res <- rbind(res, data.frame(column = j, term = name, kind = if (is_se) "error" else if (name %in% c("Observations", "R-squared")) name else "coefficient",
                                 stored = gsub("[()]", "", v[j])))
  }
  res
}
beside <- function(target, models) {
  target$ours <- mapply(function(j, term, kind) { m <- models[[as.character(j)]]
    switch(kind, error = unname(m$se[term]), Observations = m$n, `R-squared` = m$r2, unname(m$coef[term])) }, target$column, target$term, target$kind)
  target$same <- same_digits(target$ours, target$stored); target
}
tally <- function(cmp, models, what) {
  for (k in unique(cmp$kind)) { s <- cmp[cmp$kind == k, ]; check(all(s$same), sprintf("%s: %d of %d numbers of kind '%s' have the stored digits", what, sum(s$same), nrow(s), k)) }
  extra <- sum(sapply(names(models), function(j) length(setdiff(names(models[[j]]$coef), cmp$term[cmp$column == j]))))
  check(extra == 0, sprintf("%s: %d coefficients of ours without a partner in the stored file (0 expected)", what, extra))
}

# 1. Data and regressions
full <- dta("mnvr_fully_disaggregated_tables_dataset")
merged <- add_instrument(full, dta("mnvr_ict_va_inst"))
whole <- sample_rows(merged); traded <- sample_rows(dta("mnvr_anberd99_tables"))
models <- six(whole, traded); first <- first_stage(whole)

mid <- dta("mnvr_taba4_intermediate"); mid <- mid[order(mid$country, mid$ind, mid$year, method = "radix"), ]
check(identical(mid[[IV]], merged[[IV]]) && sum(!is.na(merged[[IV]])) == 208,
      sprintf("instrument beside the file the authors saved mid-chain: %d of 208 values identical, largest gap %g",
              sum(mid[[IV]] == merged[[IV]], na.rm = TRUE), max(abs(mid[[IV]] - merged[[IV]]), na.rm = TRUE)))
e80 <- full[full$year == 1980, ]; sh <- e80$emp / ave(e80$emp, e80$country, FUN = sum)
check(max(abs(sh - e80$wt80)) < 1e-6, sprintf("wt80 is the sector's share of its country's 1980 employment: largest gap %.1e over %d sectors", max(abs(sh - e80$wt80)), nrow(e80)))

reg_cmp <- beside(read_results("mnvr_taba4.txt"), models); fs_cmp <- beside(read_results("mnvr_taba4firststage.txt"), first)
tally(reg_cmp, models, "six regressions against mnvr_taba4.txt")
check(models[["5"]]$r2 < 0, sprintf("column 5: R squared left blank in the stored file; ours is negative, %.3f, which Stata does not print", models[["5"]]$r2))
tally(fs_cmp, first, "first stages against mnvr_taba4firststage.txt")
save_tsv(rbind(cbind(table = "six regressions", reg_cmp), cbind(table = "first stages", fs_cmp)), "regressions_against_stored.tsv")

# 2. Table 6
t6 <- table6(models, whole, traded); t6u <- table6(models, whole, traded, weighted = FALSE)
printed <- read.delim(file.path(root, "test", "printed_table6.tsv"), colClasses = "character", na.strings = "")
long <- do.call(rbind, lapply(names(t6)[-1], function(v) data.frame(column = t6$column, item = v, printed = printed[[v]], ours = t6[[v]], ours_no_weights = t6u[[v]])))
long <- long[!is.na(long$printed), ]; long <- long[order(long$column), ]
long$same_digits <- ifelse(same_digits(long$ours, long$printed), "yes", "no")
long$gap_percent <- round(100 * (long$ours / as.numeric(long$printed) - 1), 2)
save_tsv(long, "table6.tsv")

# The match rule: ICT coefficients round to the stored file, percents of columns 5 and 6 within 4 percent of the print.
stored_ict <- reg_cmp$stored[reg_cmp$term == ICT & reg_cmp$kind == "coefficient"]
rule <- function(j, ict_coefs, percent) all(same_digits(ict_coefs, stored_ict)) && abs(percent / as.numeric(printed$ict_percent[j]) - 1) <= 0.04
check(same_digits(t6$college_change[5], printed$college_change[5]) && same_digits(t6$ict_change[5], printed$ict_change[5]),
      sprintf("means with the frozen weights: %.4f against %s, and %.5f against %s", t6$college_change[5], printed$college_change[5], t6$ict_change[5], printed$ict_change[5]))
# Added at the second check: the 1980 level of ICT has almost the same mean as its change and would meet the match rule by chance.
levels <- sapply(c(1980, 2004), function(y) { d <- full[full$year == y, ]; wmean(d$tcapit_over_va, d$wt80) })
check(abs(t6$ict_change[5] - (levels[2] - levels[1])) < 1e-7,
      sprintf("mean change of ICT is the 2004 mean less the 1980 mean: %.5f against %.5f less %.5f", t6$ict_change[5], levels[2], levels[1]))
st5 <- read_results("mnvr_tab5_labhs.txt"); con <- st5$stored[st5$column == 1 & st5$term == "Constant" & st5$kind == "coefficient"]
only <- fit(whole, Y, weight = "wt80")
check(same_digits(only$coef[["Constant"]], con), sprintf("mean change of the college share as the regression on a constant alone: %.4f against %s in mnvr_tab5_labhs.txt", only$coef[["Constant"]], con))
for (j in 6:5) check(rule(j, t6$ict_coef, t6$ict_percent[j]),
  sprintf("%s, Table 6 column %d (six ICT coefficients at the stored digits, percent within 4 percent of the print): %.2f against %s, gap %.2f percent; coefficient %.2f against %s",
          if (j == 6) "MAIN NUMBER" else "SECOND NUMBER", j, t6$ict_percent[j], printed$ict_percent[j], 100 * (t6$ict_percent[j] / as.numeric(printed$ict_percent[j]) - 1), t6$ict_coef[j], stored_ict[j]))
for (j in 6:5) note(sprintf("column %d without weights in the two means (second weighting, not used): means %.4f and %.5f, percent %.2f against %s", j, t6u$college_change[j], t6u$ict_change[j], t6u$ict_percent[j], printed$ict_percent[j]))

# Tests that must fail the match rule: each puts its own coefficients in the place of columns 5 and 6.
must_fail <- function(what, c5 = NULL, c6 = NULL) for (j in 5:6) {
  co <- list(c5, c6)[[j - 4]]; if (is.null(co)) next
  coefs <- t6$ict_coef; coefs[j] <- co; pct <- 100 * co * t6$ict_change[j] / t6$college_change[j]
  check(!rule(j, coefs, pct), sprintf("must fail, and fails the match rule: %s, column %d: coefficient %.2f against %s, percent %.2f against %s", what, j, co, stored_ict[j], pct, printed$ict_percent[j]))
}
D <- paste0("_Icountry_", 2:11); full_x <- c(ICT, VA, OTHER, D); at <- function(m) m$coef[[ICT]]
must_fail("least squares in place of instruments", at(models[["1"]]), at(models[["2"]]))
must_fail("no weights in the regression", at(fit(whole, Y, ICT, endog = ICT, iv = IV, weight = NULL)), at(fit(whole, Y, full_x, endog = ICT, iv = IV, weight = NULL)))
must_fail("no country dummies", NULL, at(fit(whole, Y, c(ICT, VA, OTHER), endog = ICT, iv = IV, weight = "wt80")))
must_fail("instrument of 2004 in place of 1980", at(fit(whole, Y, ICT, endog = ICT, iv = "tcapit_over_va_inst", weight = "wt80")), at(fit(whole, Y, full_x, endog = ICT, iv = "tcapit_over_va_inst", weight = "wt80")))

# Beyond the rule: the printed digits of Table 6. These lines do not decide the exit code.
for (g in list(c(1, 2, 5, 6), c(3, 4))) { s <- long[long$column %in% g, ]
  note(sprintf("Table 6 columns %s, printed digits: %d of %d cells the same; not the same: %s", paste(g, collapse = ", "), sum(s$same_digits == "yes"), nrow(s),
               if (all(s$same_digits == "yes")) "none" else paste(sprintf("(%d) %s %.*f against %s", s$column, s$item, places(s$printed), s$ours, s$printed)[s$same_digits == "no"], collapse = "; "))) }

# 3. Optional part: the tables of means by country and by industry
mt <- means_tables(dta("mnvr_reshaped_variables_country_industry_means"))
near <- function(ours, target) abs(ours - target) <= 1e-5 * pmax(abs(target), 0.01)
means_cmp <- NULL
pairs <- list(list("Table 1 panel A (1980 levels by country)", mt$panel_a, dta("mnvr_tab3_panel_a")), list("Table 1 panel B (changes by country)", mt$panel_b, dta("mnvr_tab3_panel_b")),
              list("Table 2 (by industry)", mt$by_industry, dta("mnvr_tab4")))
code_of <- c(Austria = "AUT", Denmark = "DNK", Finland = "FIN", France = "FRA", Germany = "GER", Italy = "ITA", Japan = "JPN", Netherlands = "NLD", Spain = "ESP", UK = "UK", USA = "USA")
for (p in pairs) { target <- as.matrix(p[[3]][colnames(p[[2]])]); ours <- p[[2]]
  ours <- ours[if ("country" %in% names(p[[3]])) code_of[p[[3]]$country] else as.character(p[[3]]$key), ]     # pair the rows by name, not by position
  if (!identical(dim(target), dim(ours))) { check(FALSE, paste(p[[1]], "shape differs")); next }
  ok <- (is.na(ours) & is.na(target)) | (!is.na(ours) & !is.na(target) & near(ours, target))
  check(all(ok), sprintf("%s against the stored file: %d of %d cells agree to five digits, blanks included", p[[1]], sum(ok), length(ok)))
  means_cmp <- rbind(means_cmp, data.frame(table = p[[1]], variable = colnames(ours), cells = nrow(ours), agree = colSums(ok))) }
save_tsv(means_cmp, "means_against_stored.tsv")
# For information, not used for the main number: the row "Mean" of Table 1 panel B is the plain mean of the 11 country means, from the file with 27 industries.
college <- mean(mt$panel_b[, Y]); ict <- mean(mt$panel_b[, ICT]); alone <- 100 * t6$ict_coef * ict / college
note(sprintf("means of the row Mean of Table 1 panel B, for information: %.4f and %.5f. With them the percents of columns 1, 2, 5, 6 are %s against %s printed",
             college, ict, paste(sprintf("%.2f", alone[c(1, 2, 5, 6)]), collapse = ", "), paste(printed$ict_percent[c(1, 2, 5, 6)], collapse = ", ")))

lines <- c(lines, sprintf("%d checks failed", failed))
writeLines(lines, file.path(out, "checks.txt")); cat(lines, sep = "\n")
if (failed) quit(status = 1)

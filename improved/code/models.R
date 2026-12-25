# Appendix Table A4 of the package (mnvr_taba4.do), Table 6 of the working paper: data and the six regressions.
ICT <- "diff24_tcapit_over_va"; VA <- "diff24_ln_va"; OTHER <- "diff24_tcapnit_over_va"
RD <- "randd_over_va_1980"; IV <- "lag24_tcapit_over_va_inst"; Y <- "diff24_labhs"

# The instrument (lines 34 to 40 of the do-file): ICT over value added in the file of the instrument, 8 rows back = 24 years back.
add_instrument <- function(full, inst) {
  key <- c("country", "ind", "year")
  if (anyDuplicated(full[key]) || anyDuplicated(inst[key])) stop("a sector appears twice in one year")
  m <- merge(full, inst[c(key, "tcapit_over_va_inst")], by = key, all = TRUE)
  if (nrow(m) != nrow(full) || nrow(m) != nrow(inst)) stop("rows without a partner in the merge with the instrument")
  m <- m[order(m$country, m$ind, m$year, method = "radix"), ]      # the order the lag by position needs
  n <- nrow(m); back <- c(rep(NA, 8), seq_len(n - 8))
  same <- m$country == m$country[back] & m$ind == m$ind[back] & (m$year - 1980) %% 24 == 0
  same[is.na(same)] <- FALSE
  if (any(m$year[back][same] != 1980) || any(m$year[same] != 2004)) stop("8 rows back is not 1980 of the same sector")
  m[[IV]] <- ifelse(same, single(m$tcapit_over_va_inst[back]), NA)
  dummies <- sort(unique(m$country), method = "radix")[-1]        # xi: the first country in the alphabet is left out
  for (i in seq_along(dummies)) m[[paste0("_Icountry_", i + 1)]] <- as.numeric(m$country == dummies[i])
  m
}
sample_rows <- function(d) d[!is.na(d$sample) & d$sample == 1 & d$year == 2004, ]

six <- function(whole, traded) {
  D <- paste0("_Icountry_", 2:11)
  list(
    `1` = fit(whole,  Y, ICT, weight = "wt80"),
    `2` = fit(whole,  Y, c(ICT, VA, OTHER), absorb = "country", weight = "wt80"),
    `3` = fit(traded, Y, c(ICT, RD), weight = "wtt80"),
    `4` = fit(traded, Y, c(ICT, VA, OTHER, RD), absorb = "country", weight = "wtt80"),
    `5` = fit(whole,  Y, ICT, endog = ICT, iv = IV, weight = "wt80"),
    `6` = fit(whole,  Y, c(ICT, VA, OTHER, D), endog = ICT, iv = IV, weight = "wt80"))
}
first_stage <- function(whole) list(
  `1` = fit(whole, ICT, IV, weight = "wt80"),
  `2` = fit(whole, ICT, c(IV, VA, OTHER, paste0("_Icountry_", 2:11)), weight = "wt80"))

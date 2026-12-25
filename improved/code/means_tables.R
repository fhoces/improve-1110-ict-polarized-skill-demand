# Optional part: the tables of means by country and by industry (Tables 1 and 2 of the working paper; Tables 3 and 4 of the package).
# Translation of mnvr_tab3_tab4.do.
means_tables <- function(d) {
  eleven <- c("AUT", "DNK", "ESP", "FIN", "FRA", "GER", "ITA", "JPN", "NLD", "UK", "USA")
  d <- as.data.frame(d[d$country %in% eleven & !d$ind %in% c("23", "E", "C"), ])
  share <- function(in80) {                                     # share of 1980 employment, spread over the years of the sector
    total <- tapply(d$emp[in80], d$country[in80], sum, na.rm = TRUE)
    one <- ifelse(in80, d$emp / total[d$country], NA)
    id <- paste(d$country, d$ind)
    unname(tapply(one, id, mean, na.rm = TRUE)[id])
  }
  d$wt80  <- share(d$year == 1980)
  d$wtt80 <- share(d$year == 1980 & !is.na(d$import_world))     # before zeros are made blank, as in the authors' code
  d$wtt80[is.nan(d$wtt80)] <- NA
  d$ln_va <- log(d$va_USD)
  d$tcapit_over_va <- d$tcapit_USD / d$va_USD
  d$tcapnit_over_va <- d$tcapnit_USD / d$va_USD
  zero <- function(v) ifelse(!is.na(v) & v == 0, NA, v)
  d$trade_world_over_va <- (zero(d$import_world) + zero(d$export_world)) / (d$va_USD * 1e6)
  d <- d[order(d$country, d$ind, d$year, method = "radix"), ]
  a <- d[d$year == 1980, ]; b <- d[d$year == 2004, ]
  stopifnot(identical(paste(a$country, a$ind), paste(b$country, b$ind)))
  vars <- c("labhs", "labms", "labls", "ln_va", "tcapit_over_va", "tcapnit_over_va", "trade_world_over_va")
  for (v in vars) { b[[paste0("lag24_", v)]] <- a[[v]]; b[[paste0("diff24_", v)]] <- b[[v]] - a[[v]] }
  key <- c("AtB", "15t16", "17t19", "20", "21t22", "24", "25", "26", "27t28", "29", "30t33", "34t35", "36t37", "50", "51", "52",
           "60t63", "64", "70", "71t74", "F", "H", "J", "L", "M", "N", "O")
  b$key <- match(b$ind, key)
  by <- function(group, cols, weighted) {
    out <- sapply(cols, function(v) sapply(split(b, b[[group]]), function(s)
      wmean(s[[v]], if (!weighted) rep(1, nrow(s)) else if (grepl("trade", v)) s$wtt80 else s$wt80)))
    out[is.nan(out)] <- NA
    out
  }
  L <- paste0("lag24_", vars); C <- paste0("diff24_", vars)
  list(panel_a = by("country", L, TRUE), panel_b = by("country", C, TRUE), by_industry = by("key", c(L, C, "wt80", "wtt80"), FALSE))
}

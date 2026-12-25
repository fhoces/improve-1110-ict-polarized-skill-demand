# The last step of Table 6, for which the package has no script:
# share explained = 100 x coefficient x mean change of ICT / mean change of the college share.
# The means use the rows and the weight of the regressions of the column. weighted = FALSE gives the second weighting.
table6 <- function(models, whole, traded, weighted = TRUE) {
  do.call(rbind, lapply(names(models), function(j) {
    m <- models[[j]]; is_traded <- j %in% c("3", "4")
    d <- if (is_traded) traded[m$rows, ] else whole[m$rows, ]
    w <- if (!weighted) rep(1, nrow(d)) else if (is_traded) d$wtt80 else d$wt80
    college <- wmean(d[[Y]], w); ict <- wmean(d[[ICT]], w)
    rd <- if (is_traded) wmean(d[[RD]], w) else NA; crd <- if (is_traded) m$coef[[RD]] else NA
    data.frame(column = as.integer(j), college_change = college, ict_change = ict, ict_coef = m$coef[[ICT]],
               ict_product = m$coef[[ICT]] * ict, ict_percent = 100 * m$coef[[ICT]] * ict / college,
               rd_mean = rd, rd_coef = crd, rd_product = crd * rd, rd_percent = 100 * crd * rd / college)
  }))
}

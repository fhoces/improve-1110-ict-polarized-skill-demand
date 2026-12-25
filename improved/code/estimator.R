# Weighted least squares and two-stage least squares with robust errors, in base R.
# One function for the three commands of the authors' file: reg, areg and ivreg, each with [aw=] and rob.

# d: data; y: outcome; x: regressors in order (the constant is added last, as Stata prints it);
# endog: the regressor that is instrumented; iv: its instrument from outside the model;
# absorb: the variable of the terms that areg takes out; weight: analytic weight, or NULL for none.
fit <- function(d, y, x = character(0), endog = character(0), iv = character(0), absorb = NULL, weight) {
  use <- c(y, x, iv, absorb, weight)
  absent <- setdiff(use, names(d))
  if (length(absent)) stop("variables not in the data file: ", paste(absent, collapse = ", "))
  s <- as.data.frame(d)[use]
  keep <- stats::complete.cases(s)             # Stata leaves out rows with a blank in any variable of the command
  s <- s[keep, , drop = FALSE]
  n <- nrow(s)
  w <- if (is.null(weight)) rep(1, n) else s[[weight]] * n / sum(s[[weight]])   # analytic weights are scaled to sum to n
  Y <- s[[y]]
  X <- as.matrix(s[x])
  Z <- as.matrix(s[c(setdiff(x, endog), iv)])
  tss <- sum(w * (Y - sum(w * Y) / n)^2)
  absorbed <- 0
  if (!is.null(absorb)) {                      # areg: take out the weighted means of the group, add back the overall mean
    if (length(endog)) stop("absorb and instruments are not used together here")
    g <- s[[absorb]]
    within <- function(v) v - (rowsum(w * v, g) / rowsum(w, g))[as.character(g), 1] + sum(w * v) / n
    Y <- within(Y)
    X <- apply(X, 2, within)
    Z <- X
    absorbed <- length(unique(g)) - 1
  }
  X <- cbind(X, Constant = 1)
  Z <- cbind(Z, Constant = 1)
  r <- sqrt(w)
  qx <- qr(X * r, tol = 1e-10)
  if (qx$rank < ncol(X)) stop("regressors are collinear in the model of ", y)
  Xhat <- if (length(endog)) qr.fitted(qr(Z * r, tol = 1e-10), X * r) else X * r    # first stage: fitted values
  A <- solve(crossprod(Xhat))
  b <- drop(A %*% crossprod(Xhat, Y * r))
  e <- drop(Y - X %*% b)                       # residuals use the actual regressors, not the fitted ones
  k <- ncol(X) + absorbed
  V <- A %*% crossprod(Xhat * r * e) %*% A * n / (n - k)
  names(b) <- colnames(X)
  list(coef = b, se = setNames(sqrt(diag(V)), colnames(X)), n = n, k = k, r2 = 1 - sum(w * e^2) / tss, rows = which(keep))
}

# Weighted mean that leaves out blanks, as collapse (mean) does.
wmean <- function(v, w = rep(1, length(v))) { ok <- !is.na(v) & !is.na(w); sum(v[ok] * w[ok]) / sum(w[ok]) }

# Single precision, the way Stata's gen stores a number.
single <- function(v) readBin(writeBin(as.double(v), raw(), size = 4), "double", length(v), size = 4)

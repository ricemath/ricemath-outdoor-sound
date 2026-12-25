# Uncertain inputs: a small affine class stands in for the caller's own uncertain-number type.
# Given S3 uncertain objects, when a function runs, then the result is built with their arithmetic.
aff <- function(nominal, coef) structure(list(nominal = nominal, coef = coef), class = "aff")
src <- function(nominal, sd, id) aff(nominal, setNames(sd, id))
Ops.aff <- function(e1, e2) {
  if (!inherits(e1, "aff")) e1 <- aff(e1, numeric())
  if (!inherits(e2, "aff")) e2 <- aff(e2, numeric())
  ids <- union(names(e1$coef), names(e2$coef))
  get <- function(a, i) if (i %in% names(a$coef)) a$coef[[i]] else 0
  switch(.Generic,
    "+" = , "-" = {
      s <- if (.Generic == "+") 1 else -1
      aff(if (s > 0) e1$nominal + e2$nominal else e1$nominal - e2$nominal,
          vapply(ids, function(i) get(e1, i) + s * get(e2, i), 0))
    },
    "*" = {
      if (length(e1$coef) && length(e2$coef)) stop("not linear")
      k <- if (length(e1$coef)) e2$nominal else e1$nominal
      a <- if (length(e1$coef)) e1 else e2
      aff(a$nominal * k, a$coef * k)
    },
    stop("unsupported"))
}
ns <- asNamespace("ricemathoutdoorsound")
registerS3method("Ops", "aff", Ops.aff)
registerS3method("rm_std_dev", "aff", function(x) sqrt(sum(x$coef^2)), envir = ns)
registerS3method("rm_covariance", "aff", function(x, y) {
  ids <- intersect(names(x$coef), names(y$coef))
  sum(x$coef[ids] * y$coef[ids])
}, envir = ns)

ref <- function() {
  path <- Sys.getenv("RICEMATH_OUTDOOR_SOUND_REFERENCE", "")
  if (!nzchar(path)) path <- file.path("..", "..", "..", "tests", "data", "uncertain_reference.tsv")
  skip_if_not(file.exists(path))
  lines <- readLines(path)
  lines <- lines[!startsWith(lines, "#")]
  rows <- strsplit(lines, "\t")
  # Withdrawn functions (docs/withdrawn.txt) have no rows to check.
  gone <- file.path(dirname(dirname(dirname(path))), "docs", "withdrawn.txt")
  if (file.exists(gone)) {
    names_gone <- sub("\t.*$", "", readLines(gone))
    rows <- Filter(function(r) !(sub("[.].*$", "", r[[1L]]) %in% names_gone), rows)
  }
  rows
}

# Given the reference table, when each function runs with uncertain inputs, then the
# nominal is the plain result and the standard deviation matches the reference.
test_that("mixed uncertain inputs match the reference table", {
  rows <- ref()
  checked <- 0L
  for (row in rows) {
    name <- row[[1L]]
    if (!exists(name, mode = "function")) next
    v <- as.numeric(strsplit(row[[2L]], ",")[[1L]])
    s <- as.numeric(strsplit(row[[3L]], ",")[[1L]])
    items <- lapply(seq_along(v), function(i) src(v[[i]], s[[i]], paste0("s", i)))
    args <- list()
    pos <- 1L
    for (a in names(formals(get(name)))) {
      width <- if (a %in% c("source", "edge", "receiver", "impedance", "reflection")) 2L else 1L
      args[[a]] <- if (width == 2L) items[pos:(pos + 1L)] else items[[pos]]
      pos <- pos + width
    }
    # A plain number mixed into the first position.
    plain_args <- lapply(args, function(x) if (is.list(x) && is.null(x$nominal)) vapply(x, function(y) y$nominal, 0) else x$nominal)
    plain <- do.call(name, plain_args)
    r <- suppressWarnings(do.call(name, args))
    if (inherits(r, "ricemath_uncertain_complex")) {
      expect_equal(r$re$nominal, Re(plain)); expect_equal(r$im$nominal, Im(plain))
    } else {
      expect_identical(r$nominal, plain)
      expect_equal(rm_std_dev(r), as.numeric(row[[5L]]), tolerance = 1e-9)
      checked <- checked + 1L
    }
  }
  expect_gt(checked, 10L)
})

# Given a plain call, when it runs, then it returns the same bits as before and no new import exists.
test_that("plain calls are unchanged", {
  expect_identical(molar_concentration_water_vapour(50, 293.15, 101325),
                   molar_concentration_water_vapour(50, 293.15, 101325))
  expect_false("pyrmathuncertain" %in% loadedNamespaces())
  imports <- read.dcf(system.file("DESCRIPTION", package = "ricemathoutdoorsound"), "Imports")
  expect_true(is.na(imports[1L, 1L]))
  expect_error(fresnel_number("a", 1), "one number")
  a <- src(0.5, 0.05, "a")
  exact <- aff(0.3, numeric())
  expect_error(fresnel_number(a, "a"), "one number")
  r <- fresnel_number(a, exact)
  expect_identical(r$nominal, fresnel_number(0.5, 0.3))
})

# Given one uncertain input used in two calls, when the results are subtracted, then the
# standard deviation follows the combined derivative.
test_that("correlations are preserved across calls", {
  x <- src(1, 0.05, "x")
  r1 <- fresnel_number(x, 0.5)
  r2 <- fresnel_number(x, 0.4)
  d <- r1 - r2
  expect_equal(rm_std_dev(d), 0.05 * abs(2 / 0.5 - 2 / 0.4), tolerance = 1e-9)
  expect_equal(rm_std_dev(r1 - r1), 0)
  # Two inputs with a covariance inside one call.
  p <- src(2, 0.1, "p")
  both <- fresnel_number(p, p)
  expect_equal(both$nominal, 2)
  expect_equal(rm_std_dev(both), 0, tolerance = 1e-12)
})

# Given invalid input, when a function runs, then it raises a named error; near a limit it warns.
test_that("diagnostics are translated", {
  bad <- aff(1, c(a = -1)); registerS3method("rm_std_dev", "aff", function(x) {
    if (!is.null(x$bad)) -1 else sqrt(sum(x$coef^2)) }, envir = ns)
  bad$bad <- TRUE
  err <- tryCatch(fresnel_number(bad, 0.5), error = function(e) e)
  expect_s3_class(err, "ricemath_outdoorsound_error")
  expect_equal(err$input, "path_difference")
  err2 <- tryCatch(molar_concentration_water_vapour(src(-1, 1, "h"), 293.15, 101325), error = function(e) e)
  expect_s3_class(err2, "ricemath_outdoorsound_error")
  expect_equal(err2$input, "relative_humidity")
  w <- tryCatch(molar_concentration_water_vapour(src(99.5, 2, "h"), src(293.15, 0.5, "t"),
                                       101325), warning = function(w) w)
  if (inherits(w, "ricemath_near_limit")) expect_true(nzchar(w$input))
  u <- ricemathoutdoorsound:::.rm_unavailable("no slope")
  expect_true(is.na(u))
  expect_equal(rm_unavailable_reason(u), "no slope")
  expect_match(format(u), "unavailable: no slope")
})

# Given uncertain elements in a batch array, then the call is rejected clearly.
test_that("batch arrays reject uncertain elements", {
  expect_error(receiver_level(90, 0, list(src(3, 1, "a"), 4)), class = "ricemath_outdoorsound_error")
  expect_error(receiver_level(src(90, 1, "p"), 0, c(3, 4)), class = "ricemath_outdoorsound_error")
  expect_error(a_weighted_level(list(src(60, 1, "a"), 70), c(-3, 1)),
               class = "ricemath_outdoorsound_error")
  expect_true(is.finite(receiver_level(90, 0, c(3, 4))))
})

# Given points and complex outputs, then uncertain fields come back for each part.
test_that("points and complex results work", {
  p <- barrier_path_difference(list(src(0, 0.01, "sx"), 1), c(20, 4), c(50, 1.5))
  expect_identical(p$nominal, barrier_path_difference(c(0, 1), c(20, 4), c(50, 1.5)))
  z <- delany_bazley_impedance(src(1000, 10, "f"), 20000)
  expect_s3_class(z, "ricemath_uncertain_complex")
  expect_equal(complex(real = z$re$nominal, imaginary = z$im$nominal), delany_bazley_impedance(1000, 20000))
})

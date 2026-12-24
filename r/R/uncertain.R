# Optional uncertainty path. A plain call never reaches this file: each wrapper calls
# `.rm_uncertain` only when an argument is an S3 object or a list. The package imports nothing.
# An uncertain number is any object for which `rm_nominal` gives a number and `rm_std_dev` gives a
# standard deviation. Classes with their own arithmetic add methods; the defaults read the
# elements `nominal` and `std_dev` of a classed list or the attributes of the same names.

.rm_plain <- new.env()

rm_nominal <- function(x) UseMethod("rm_nominal")
rm_nominal.default <- function(x) {
  if (is.list(x)) x[["nominal"]] else attr(x, "nominal", exact = TRUE)
}

rm_std_dev <- function(x) UseMethod("rm_std_dev")
rm_std_dev.default <- function(x) {
  if (is.list(x)) x[["std_dev"]] else attr(x, "std_dev", exact = TRUE)
}

# Covariance of two uncertain numbers; NULL when the class does not give one.
rm_covariance <- function(x, y) UseMethod("rm_covariance")
rm_covariance.default <- function(x, y) NULL

.rm_is_unc <- function(x) is.object(x) && !is.null(rm_nominal(x)) && !is.null(rm_std_dev(x))

.rm_kind <- function(arg) {
  switch(arg,
    source = , edge = , receiver = "point",
    impedance = , reflection = "pair",
    attenuations = , band_levels = , a_corrections = "array",
    "scalar")
}

.rm_shape_error <- function(arg, kind) {
  stop(sprintf("`%s` must be %s", arg, if (kind == "scalar") "one number" else "2 numbers"),
       call. = FALSE)
}

.rm_fail <- function(fname, kind, input, reason, status = 1L) {
  stop(structure(
    class = c("ricemath_outdoorsound_error", "error", "condition"),
    list(message = sprintf("%s: %s (input `%s`)", fname, kind, input), call = NULL,
         status = status, kind = kind, input = input, position = status %/% 256L,
         reason = reason)))
}

# Returns list(elements, labels) of one argument, or NULL when the shape is not valid.
.rm_split <- function(v, arg, kind) {
  suffix <- if (kind == "point") c("_x", "_y") else c("_re", "_im")
  if (kind == "scalar") {
    if (.rm_is_unc(v) || (is.numeric(v) && length(v) == 1L)) return(list(list(v), arg))
    return(NULL)
  }
  if (kind == "pair" && is.complex(v) && length(v) == 1L) v <- c(Re(v), Im(v))
  if (length(v) != 2L || !(is.list(v) || is.numeric(v))) return(NULL)
  parts <- as.list(v)
  ok <- vapply(parts, function(p) .rm_is_unc(p) || (is.numeric(p) && length(p) == 1L), NA)
  if (!all(ok)) return(NULL)
  list(parts, paste0(arg, suffix))
}

.rm_uncertain <- function(id, fname, env, argnames) {
  elems <- list()
  labels <- character()
  bad <- NULL
  for (arg in argnames) {
    v <- get(arg, envir = env, inherits = FALSE)
    kind <- .rm_kind(arg)
    if (kind == "array") {
      if (.rm_is_unc(v) || (is.list(v) && any(vapply(v, .rm_is_unc, NA)))) {
        .rm_fail(fname, "invalid_input", arg,
                 "uncertain elements are not accepted in a batch array")
      }
      next
    }
    part <- .rm_split(v, arg, kind)
    if (is.null(part)) {
      bad <- c(bad, arg)
    } else {
      elems <- c(elems, part[[1L]])
      labels <- c(labels, part[[2L]])
    }
  }
  unc <- vapply(elems, .rm_is_unc, NA)
  if (!any(unc)) return(.rm_plain)
  if (!is.null(bad)) .rm_shape_error(bad[[1L]], .rm_kind(bad[[1L]]))
  if (id %in% c(9L, 11L)) {
    .rm_fail(fname, "invalid_input", labels[unc][[1L]],
             "this function takes plain numbers and batch arrays")
  }
  nominals <- vapply(elems, function(x) as.double(if (.rm_is_unc(x)) rm_nominal(x) else x), 0)
  sds <- vapply(elems, function(x) as.double(if (.rm_is_unc(x)) rm_std_dev(x) else 0), 0)
  n <- length(elems)
  rho <- diag(n)
  for (i in seq_len(n)) for (j in seq_len(n)) {
    if (i == j || !unc[[i]] || !unc[[j]] || !(sds[[i]] > 0) || !(sds[[j]] > 0)) next
    cv <- rm_covariance(elems[[i]], elems[[j]])
    if (is.null(cv) && identical(elems[[i]], elems[[j]])) cv <- sds[[i]]^2
    if (!is.null(cv)) rho[i, j] <- as.double(cv) / (sds[[i]] * sds[[j]])
  }
  correlation <- if (all(rho == diag(n))) NULL else as.double(t(rho))
  res <- .Call(.C_rm_propagate, as.integer(id), nominals, sds, correlation)
  status <- res[[1L]]
  code <- bitwAnd(status, 255L)
  if (code != 0L && code != 8L) {
    field <- res[[4L]]
    .rm_fail(fname, .Call(.C_rm_text, status), if (nzchar(field)) field else NA_character_,
             res[[5L]], status)
  }
  .rm_build(fname, res, elems, unc, nominals, labels, code == 8L)
}

.rm_unavailable <- function(reason) {
  structure(NA_real_, class = "ricemath_unavailable", reason = reason)
}

.rm_build <- function(fname, res, elems, unc, nominals, labels, failed) {
  out <- res[[2L]]
  grad <- res[[3L]]
  nout <- nrow(out)
  fields <- vector("list", nout)
  for (k in seq_len(nout)) {
    reason <- NULL
    if (failed) {
      reason <- res[[5L]]
    } else if (!is.finite(out[k, 2L]) || any(!is.finite(grad[k, unc]))) {
      reason <- .Call(.C_rm_note_text, 2L)
    }
    if (!is.null(reason)) {
      fields[[k]] <- .rm_unavailable(reason)
      next
    }
    acc <- out[k, 1L]
    for (i in which(unc)) acc <- acc + grad[k, i] * (elems[[i]] - nominals[[i]])
    fields[[k]] <- acc
    note <- as.integer(out[k, 3L])
    if (bitwAnd(note, 255L) == 1L && !failed) {
      input <- labels[bitwShiftR(note, 8L)]
      if (length(input) != 1L || is.na(input)) input <- NA_character_
      warning(structure(
        class = c("ricemath_near_limit", "warning", "condition"),
        list(message = sprintf("%s: near_limit: the point is near a limit or corner (input `%s`)",
                               fname, input),
             call = NULL, input = input)))
    }
  }
  if (nout == 1L) return(fields[[1L]])
  structure(list(re = fields[[1L]], im = fields[[2L]]), class = "ricemath_uncertain_complex")
}

rm_unavailable_reason <- function(x) {
  r <- attr(x, "reason", exact = TRUE)
  if (inherits(x, "ricemath_unavailable") && !is.null(r)) r else NA_character_
}

format.ricemath_unavailable <- function(x, ...) {
  sprintf("NA (unavailable: %s)", attr(x, "reason", exact = TRUE))
}

print.ricemath_unavailable <- function(x, ...) {
  cat(format(x), "\n", sep = "")
  invisible(x)
}

print.ricemath_uncertain_complex <- function(x, ...) {
  cat("re:\n")
  print(x$re)
  cat("im:\n")
  print(x$im)
  invisible(x)
}

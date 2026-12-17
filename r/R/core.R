# Shared helpers: input checks, the call into C, and the error condition.

.rm_scalar <- function(x, name) {
  if (!is.numeric(x) || length(x) != 1L) {
    stop(sprintf("`%s` must be one number", name), call. = FALSE)
  }
  as.double(x)
}

.rm_vector <- function(x, name, size) {
  if (!is.numeric(x) || (!is.null(size) && length(x) != size)) {
    stop(sprintf("`%s` must be %s", name,
                 if (is.null(size)) "a numeric vector" else sprintf("%d numbers", size)),
         call. = FALSE)
  }
  as.double(x)
}

# Low level call: returns list(status, values, field) without raising an error.
.rm_raw <- function(fn, args, single = FALSE) {
  .Call(.C_rm_call, as.integer(fn), as.double(args), as.logical(single))
}

.rm_run <- function(fn, name, args, complex = FALSE) {
  res <- .rm_raw(fn, args, FALSE)
  status <- res[[1L]]
  if (bitwAnd(status, 255L) != 0L) {
    kind <- .Call(.C_rm_text, status)
    position <- status %/% 256L
    field <- res[[3L]]
    msg <- sprintf("%s: %s", name, kind)
    if (nzchar(field)) msg <- sprintf("%s (input `%s`)", msg, field)
    stop(structure(
      class = c("ricemath_outdoorsound_error", "error", "condition"),
      list(message = msg, call = NULL, status = status, kind = kind,
           input = if (nzchar(field)) field else NA_character_,
           position = position)))
  }
  v <- res[[2L]]
  if (complex) complex(real = v[1L], imaginary = v[2L]) else v
}

rm_version <- function() .Call(.C_rm_version)

error_kind_name <- function(code) {
  .Call(.C_rm_text, as.integer(code))
}

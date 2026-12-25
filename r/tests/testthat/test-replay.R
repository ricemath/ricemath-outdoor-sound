# Given the native results file, when each line goes through the .Call entry, then status, bits and
# detail field agree.
hex_to_double <- function(hex) {
  bytes <- as.raw(strtoi(substring(hex, seq(1L, 15L, 2L), seq(2L, 16L, 2L)), 16L))
  readBin(bytes, "double", endian = "big")
}
bits_of <- function(x) {
  paste(as.character(writeBin(x, raw(), endian = "big")), collapse = "")
}

# Function numbers of the names in docs/withdrawn.txt (docs/WITHDRAWN.md); their lines are skipped.
withdrawn_numbers <- c(0L, 2L, 3L, 4L, 10L)

test_that("every result line of the C library is reproduced", {
  path <- Sys.getenv("RICEMATH_OUTDOOR_SOUND_RESULTS")
  skip_if(path == "", "RICEMATH_OUTDOOR_SOUND_RESULTS is not set")
  lines <- readLines(path)
  end <- lines[length(lines)]
  lines <- lines[-length(lines)]
  expect_equal(end, paste("END", length(lines)))
  differences <- character()
  seen <- list(f64 = integer(), f32 = integer())
  for (line in lines) {
    col <- strsplit(line, "\t", fixed = TRUE)[[1L]]
    precision <- col[2L]
    fn <- as.integer(col[3L])
    if (fn %in% withdrawn_numbers) next
    args <- numeric()
    if (col[5L] != "-") {
      args <- vapply(strsplit(col[5L], ";", fixed = TRUE)[[1L]], hex_to_double, 0)
    }
    res <- ricemathoutdoorsound:::.rm_raw(fn, unname(args), precision == "f32")
    got <- "-"
    if (length(res[[2L]]) > 0L) {
      got <- paste(vapply(res[[2L]], bits_of, ""), collapse = ";")
    }
    field <- if (nzchar(res[[3L]])) res[[3L]] else "-"
    seen[[precision]] <- union(seen[[precision]], fn)
    if (length(col) != 8L || got != col[6L] || as.character(res[[1L]]) != col[7L] || field != col[8L]) {
      differences <- c(differences, sprintf("%s fn %d %s", precision, fn, col[4L]))
    }
  }
  expect_equal(differences, character())
  stays <- setdiff(0:24, withdrawn_numbers)
  expect_equal(sort(seen$f64), stays)
  expect_equal(sort(seen$f32), stays)
})

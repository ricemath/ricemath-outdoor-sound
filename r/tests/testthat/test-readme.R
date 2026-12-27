# Given the R page, when its R examples run in order in one new environment, then none stops with an error.
test_that("the examples of the R page run in order", {
  page <- testthat::test_path("..", "..", "README.md")
  # A package without its page fails here.
  if (!file.exists(page)) stop("r/README.md is missing")
  lines <- readLines(page, encoding = "UTF-8", warn = FALSE)
  # Only fenced blocks tagged r are examples. Shell installation blocks and text outputs are left out.
  starts <- which(lines == "```r")
  blocks <- lapply(starts, function(start) {
    end <- start + which(lines[(start + 1):length(lines)] == "```")[1]
    lines[(start + 1):(end - 1)]
  })
  expect_gt(length(blocks), 0)
  env <- new.env(parent = globalenv())
  failure <- tryCatch({
    for (i in seq_along(blocks)) {
      eval(parse(text = blocks[[i]], keep.source = FALSE), envir = env)
    }
    NULL
  }, error = function(e) conditionMessage(e))
  expect_null(failure)
})

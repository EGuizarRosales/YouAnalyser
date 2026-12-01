# Test tiers ------------------------------------------------------------------
#
# The tests come in two tiers (see tests/README.md):
#
# * Fast tier (default): all tests without skip_if_not_slow(). They run with
#   devtools::test() and R CMD check and should take about 2 minutes in total.
# * Slow tier (opt-in): tests that call skip_if_not_slow() first, e.g.
#   dominance analysis with many predictors or multiple imputation with the
#   default number of imputations. They only run if the environment variable
#   YA_SLOW_TESTS is "true", e.g. with
#   withr::with_envvar(c(YA_SLOW_TESTS = "true"), devtools::test()).

# TRUE if the slow tier is enabled
ya_slow_tests_enabled <- function() {
  isTRUE(as.logical(Sys.getenv("YA_SLOW_TESTS", "false")))
}

# Skip a test unless the slow tier is enabled. Call it as the first line of a
# test_that() block.
skip_if_not_slow <- function() {
  if (!ya_slow_tests_enabled()) {
    testthat::skip("Slow test (set YA_SLOW_TESTS=true to run it)")
  }
  invisible(TRUE)
}

# Shared fixtures -------------------------------------------------------------
#
# Objects used by several test files are built once per test run, on first
# use, and cached. Keep them small (a few hundred respondents, a few
# variables), so that the fast tier stays fast.

ya_fixture_cache <- new.env(parent = emptyenv())

# "R" with superscript two, as used in the labels of the KDA output
r2_symbol <- "R\u00b2"

# Return the cached object `name`; evaluate `expr` only on first use
ya_fixture <- function(name, expr) {
  if (!exists(name, envir = ya_fixture_cache, inherits = FALSE)) {
    assign(name, expr, envir = ya_fixture_cache)
  }
  get(name, envir = ya_fixture_cache, inherits = FALSE)
}

# KDA: linear model of the bkw data with five predictors
fixture_kda_lm <- function() {
  ya_fixture(
    "kda_lm",
    stats::lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)
  )
}

# KDA: logistic model of the bkw data (binary outcome) with five predictors
fixture_kda_glm <- function() {
  ya_fixture(
    "kda_glm",
    stats::glm(
      F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5,
      data = bkw_bin_outcome,
      family = stats::binomial()
    )
  )
}

# KDA: complete analysis of the linear model (dominance analysis)
fixture_kda_regression <- function() {
  ya_fixture(
    "kda_regression",
    kda_regression(bkw_processed, outcome = "F600", predictors = paste0("F800_", 1:5))
  )
}

# SEG: segmentation data of 400 respondents, missing values imputed with the
# mean (deterministic)
fixture_seg_prep_mean <- function() {
  ya_fixture(
    "seg_prep_mean",
    seg_prep_data(
      sm_synthetic[1:400, ],
      vars = dplyr::starts_with("F50_0_"),
      id = "id",
      missing = "mean",
      verbose = FALSE
    )
  )
}

# kda_importance_domir() and kda_importance_sumOfCoefficients();
# kda_importance_jrw() is tested in test-kda_importance_jrw.R

r2 <- function(formula, data = bkw_processed) {
  summary(stats::lm(formula, data = data))$r.squared
}

# Dominance analysis -----------------------------------------------------------

test_that("domir: importances of two predictors equal the general dominance by hand", {
  m <- stats::lm(F600 ~ F800_1 + F800_2, data = bkw_processed)
  imp <- kda_importance_domir(m)$out

  # General dominance: mean of the R2 increments over all subsets of the others
  gd_1 <- (r2(F600 ~ F800_1) + (r2(F600 ~ F800_1 + F800_2) - r2(F600 ~ F800_2))) / 2
  gd_2 <- (r2(F600 ~ F800_2) + (r2(F600 ~ F800_1 + F800_2) - r2(F600 ~ F800_1))) / 2
  expect_equal(imp$predictor, c("F800_1", "F800_2"))
  expect_equal(imp$Importance_Raw, c(gd_1, gd_2))
})

test_that("domir: linear models decompose R2", {
  m <- fixture_kda_lm()
  imp <- kda_importance_domir(m)
  out <- imp$out

  expect_s3_class(out, "tbl_df")
  expect_named(
    out,
    c("predictor", "Importance_Raw", "Importance_Ratio", "Importance_Percent", "Importance_Rank")
  )
  expect_equal(out$predictor, paste0("F800_", 1:5))
  expect_equal(sum(out$Importance_Raw), kda_r2_value(m))
  expect_equal(sum(out$Importance_Ratio), 1)
  expect_equal(out$Importance_Percent, out$Importance_Ratio * 100)
  expect_equal(out$Importance_Rank, rank(-out$Importance_Raw))
  expect_identical(attr(out, "importance_type"), r2_symbol)
  expect_s3_class(imp$da, "domin")
})

test_that("domir: logistic models decompose Tjur's R2", {
  m <- fixture_kda_glm()
  out <- kda_importance_domir(m)$out
  expect_equal(sum(out$Importance_Raw), kda_r2_value(m))
  expect_equal(kda_r2_value(m), as.numeric(performance::r2_tjur(m)))
  expect_equal(sum(out$Importance_Ratio), 1)
})

test_that("domir: verbose reports the number of submodels", {
  m <- stats::lm(F600 ~ F800_1 + F800_2, data = bkw_processed)
  msgs <- testthat::capture_messages(kda_importance_domir(m, verbose = TRUE))
  expect_match(msgs, "2\\^2 = 4 submodels", all = FALSE)
  expect_match(msgs, "completed", all = FALSE)
  expect_no_message(kda_importance_domir(m))
})

test_that("domir: all 14 predictors (slow)", {
  skip_if_not_slow()
  m <- stats::lm(
    stats::reformulate(paste0("F800_", 1:14), response = "F600"),
    data = bkw_processed
  )
  out <- kda_importance_domir(m)$out
  expect_equal(nrow(out), 14)
  expect_equal(sum(out$Importance_Raw), kda_r2_value(m))
  # The importances of dominance analysis and relative weights are similar
  jrw <- kda_importance_jrw(m)$out
  # (kda_importance_jrw() sorts the predictors by importance)
  jrw_raw <- jrw$Importance_Raw[match(out$predictor, jrw$predictor)]
  expect_gt(stats::cor(out$Importance_Raw, jrw_raw), 0.9)
})


# Sum of coefficients ----------------------------------------------------------

test_that("sumOfCoefficients: standardized coefficients by default", {
  m <- fixture_kda_lm()
  out <- kda_importance_sumOfCoefficients(m)$out

  # Coefficients of the model refitted on z-standardized variables
  vars <- c("F600", paste0("F800_", 1:5))
  z <- as.data.frame(lapply(bkw_processed[vars], \(x) as.numeric(scale(as.numeric(x)))))
  expected <- unname(abs(stats::coef(stats::lm(F600 ~ ., data = z))[-1]))

  expect_equal(out$predictor, paste0("F800_", 1:5))
  expect_equal(out$Importance_Raw, expected, tolerance = 1e-6)
  expect_equal(out$Importance_Ratio, expected / sum(expected), tolerance = 1e-6)
  expect_equal(out$Importance_Percent, out$Importance_Ratio * 100)
  expect_equal(out$Importance_Rank, rank(-out$Importance_Raw))
  expect_identical(attr(out, "importance_type"), "Sum of Coefficients")
})

test_that("sumOfCoefficients: standardize = FALSE uses the raw coefficients", {
  m <- fixture_kda_lm()
  out <- kda_importance_sumOfCoefficients(m, standardize = FALSE)$out
  expect_equal(out$Importance_Raw, unname(abs(stats::coef(m)[-1])))
})

test_that("sumOfCoefficients: a string is passed on to model_parameters()", {
  m <- fixture_kda_lm()
  out <- kda_importance_sumOfCoefficients(m, standardize = "refit")$out
  expect_equal(out, kda_importance_sumOfCoefficients(m, standardize = TRUE)$out)
})

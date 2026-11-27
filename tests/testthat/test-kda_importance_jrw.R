test_that("linear models: importances are the raw relative weights of rwa", {
  m <- stats::lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)
  imp <- kda_importance_jrw(m)

  expect_equal(imp$out$Importance_Raw, imp$out$Raw.RelWeight)
  expect_equal(sum(imp$out$Importance_Raw), kda_r2_value(m))
  expect_equal(sum(imp$out$Importance_Ratio), 1)
  expect_identical(attr(imp$out, "importance_type"), "R\u00b2")
})

test_that("logistic models: importances are rescaled to sum to Tjur's R2", {
  m <- stats::glm(
    F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5,
    data = bkw_bin_outcome,
    family = stats::binomial()
  )
  imp <- kda_importance_jrw(m)

  # Sum equals Tjur's R2 (as for kda_importance_domir()), not rwa's R2
  expect_equal(sum(imp$out$Importance_Raw), kda_r2_value(m))
  expect_equal(
    sum(imp$out$Importance_Raw),
    sum(kda_importance_domir(m)$out$Importance_Raw)
  )
  expect_false(isTRUE(all.equal(imp$jrw$rsquare, kda_r2_value(m))))

  # Shares of the predictors and rwa's original columns are unchanged
  expect_equal(imp$out$Importance_Percent, imp$out$Rescaled.RelWeight)
  expect_equal(sum(imp$out$Raw.RelWeight), imp$jrw$rsquare)
})

test_that("a linear model of a binary outcome uses linear relative weights", {
  m <- stats::lm(F600 ~ F800_1 + F800_2 + F800_3, data = bkw_bin_outcome)
  imp <- kda_importance_jrw(m)

  expect_equal(sum(imp$out$Importance_Raw), kda_r2_value(m))
  expect_equal(imp$out$Importance_Raw, imp$out$Raw.RelWeight)
})

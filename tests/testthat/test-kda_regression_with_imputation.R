# kda_regression_with_imputation(): two imputations of a small model in the
# fast tier, the default number of imputations in the slow tier

predictors <- c("F800_1", "F800_2", "F800_3")
d_missings <- bkw_missings[c("F600", predictors)]

imp_args <- function(m = 2) {
  list(m = m, method = "pmm", seed = 123, printFlag = FALSE)
}

run_imputation <- function(..., m = 2) {
  kda_regression_with_imputation(
    ...,
    imputation_args = imp_args(m),
    show_progress = FALSE
  )
}

res <- run_imputation(d_missings, outcome = "F600", predictors = predictors)

test_that("the imputed datasets are complete and keep the labels", {
  cpl <- res$imputation_objects$cpl
  expect_equal(sort(unique(cpl$.imp)), 1:2)
  expect_equal(nrow(cpl), 2 * nrow(d_missings))
  expect_false(anyNA(cpl[c("F600", predictors)]))
  expect_identical(sjlabelled::get_label(cpl$F800_1), sjlabelled::get_label(d_missings$F800_1))
  expect_identical(attr(cpl$F800_1, "labels"), attr(d_missings$F800_1, "labels"))
  # Observed values are kept
  obs <- !is.na(d_missings$F800_2)
  expect_equal(
    as.numeric(cpl$F800_2[cpl$.imp == 1][obs]),
    as.numeric(d_missings$F800_2[obs])
  )
})

test_that("results are aggregated across the imputed datasets with the median", {
  grid <- res$imputation_objects$res_grid
  expect_equal(nrow(grid), 2)

  # Importance: median of the importance per imputed dataset
  per_imp <- purrr::map(grid$imp_obj, \(x) x$out$Importance_Raw)
  expect_equal(res$importance$out$Importance_Raw, purrr::pmap_dbl(per_imp, \(...) stats::median(c(...))))
  expect_equal(nrow(res$importance$data_long), 2 * length(predictors))

  # R2: one value per imputed dataset, aggregated with the median
  expect_equal(res$model$r2$R2, purrr::map_dbl(grid$model, kda_r2_value))
  expect_equal(res$model$r2_aggregated, stats::median(res$model$r2$R2))

  # Pooled parameters with labels
  expect_true(all(c("Parameter", "Label", "Coefficient") %in% names(res$model$parameters)))
  expect_equal(res$model$parameters$Parameter, c("(Intercept)", predictors))
})

test_that("the IPMA quadrants are based on the aggregated results", {
  out <- res$ipma$out
  means <- res$ipma$means
  expect_equal(means$Importance_Ratio_Mean, mean(out$Importance_Ratio))
  upper <- out$Importance_Ratio >= means$Importance_Ratio_Mean
  expect_true(all(out$recommendation[upper] %in% c("Keep up the good work", "Concentrate here")))
  expect_true(all(out$recommendation[!upper] %in% c("Low priority", "Possible overkill")))
})

test_that("the plots report the imputation", {
  expect_named(
    res$plots,
    c(
      "diagnostics_correlation", "diagnostics_importance", "diagnostics_performance",
      "model_forestPlot", "importance_barPlot", "performance_barPlot", "ipma_scatterPlot"
    )
  )
  n_missing_rows <- sum(!stats::complete.cases(d_missings))
  for (p in c("model_forestPlot", "importance_barPlot", "performance_barPlot", "ipma_scatterPlot")) {
    expect_s3_class(res$plots[[p]]$p, "ggplot")
    expect_match(res$plots[[p]]$p$labels$subtitle, "Number of imputations: 2", info = p)
    expect_match(
      res$plots[[p]]$p$labels$subtitle,
      paste("Rows with missing values:", n_missing_rows),
      info = p
    )
  }
  expect_match(res$plots$diagnostics_importance$p$labels$title, "Predictor Importance")
})

test_that("a fitted model and other aggregation functions can be used", {
  m <- stats::lm(F600 ~ F800_1 + F800_2, data = d_missings)
  res_m <- kda_regression_with_imputation(
    d_missings,
    model = m,
    imputation_args = imp_args(2),
    importance_method = "jrw",
    imputation_aggregation_function = "mean",
    display_imputation_info = FALSE,
    show_progress = FALSE
  )
  expect_setequal(res_m$importance$out$predictor, c("F800_1", "F800_2"))
  expect_true("jrw" %in% names(res_m$imputation_objects$res_grid$imp_obj[[1]]))
  expect_equal(res_m$model$r2_aggregated, mean(res_m$model$r2$R2))
  expect_no_match(res_m$plots$importance_barPlot$p$labels$subtitle, "Number of imputations")
})

test_that("invalid input is rejected", {
  expect_error(kda_regression_with_imputation(d_missings, outcome = "F600"), "Insufficient")
  d <- d_missings
  d$F800_1 <- as.numeric(d$F800_1)
  expect_error(
    kda_regression_with_imputation(d, outcome = "F600", predictors = predictors),
    "F800_1"
  )
  expect_error(
    kda_regression_with_imputation(
      d_missings,
      outcome = "F600", predictors = predictors, importance_method = "nope"
    ),
    "Invalid"
  )
})

test_that("the default number of imputations works (slow)", {
  skip_if_not_slow()
  res_100 <- kda_regression_with_imputation(
    bkw_missings,
    outcome = "F600",
    predictors = paste0("F800_", 1:5),
    show_progress = FALSE
  )
  expect_equal(nrow(res_100$imputation_objects$res_grid), 100)
  expect_equal(nrow(res_100$model$r2), 100)
  expect_equal(nrow(res_100$importance$out), 5)
})

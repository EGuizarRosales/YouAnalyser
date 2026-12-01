# kda_regression(), the plot functions and the export of the results

predictors <- paste0("F800_", 1:5)

# kda_regression() -------------------------------------------------------------

test_that("kda_regression() returns model, importance, performance, IPMA and plots", {
  res <- fixture_kda_regression()
  expect_named(res, c("model", "importance", "performance", "ipma", "plots"))
  expect_named(
    res$plots,
    c(
      "diagnostics_correlation", "diagnostics_model", "model_forestPlot",
      "importance_barPlot", "performance_barPlot", "ipma_scatterPlot"
    )
  )
  for (p in c("model_forestPlot", "importance_barPlot", "performance_barPlot", "ipma_scatterPlot")) {
    expect_s3_class(res$plots[[p]]$p, "ggplot")
    expect_s3_class(res$plots[[p]]$d, "data.frame")
  }
  # No diagnostics by default
  expect_null(res$plots$diagnostics_correlation)
  expect_null(res$plots$diagnostics_model)
})

test_that("kda_regression() fits a linear model and combines the KDA functions", {
  res <- fixture_kda_regression()
  m <- res$model$model
  expect_s3_class(m, "lm")
  expect_false(inherits(m, "glm"))
  expect_equal(stats::coef(m), stats::coef(fixture_kda_lm()))

  # <= 15 predictors: dominance analysis
  expect_equal(res$importance$out, kda_importance_domir(m)$out)
  expect_equal(res$performance$out, kda_performance(m)$out)
  expect_equal(res$ipma$out, kda_ipma(res$importance, res$performance)$out)
})

test_that("kda_regression() labels the parameters", {
  params <- fixture_kda_regression()$model$parameters
  expect_equal(names(params)[1:3], c("Parameter", "Label", "Coefficient"))
  expect_equal(
    params$Label[params$Parameter == "F800_2"],
    unname(sjlabelled::get_label(bkw_processed$F800_2))
  )
})

test_that("kda_regression() fits a logistic model for a binary outcome", {
  res <- kda_regression(bkw_bin_outcome, "F600", c("F800_1", "F800_2", "F800_3"))
  m <- res$model$model
  expect_s3_class(m, "glm")
  expect_equal(stats::family(m)$family, "binomial")
  expect_equal(sum(res$importance$out$Importance_Raw), kda_r2_value(m))
})

test_that("kda_regression() accepts a fitted model", {
  res <- kda_regression(model = fixture_kda_lm())
  expect_equal(res$importance$out, fixture_kda_regression()$importance$out)
  expect_equal(res$ipma$out, fixture_kda_regression()$ipma$out)
})

test_that("kda_regression() uses the requested importance method", {
  res_jrw <- kda_regression(bkw_processed, "F600", predictors, importance_method = "jrw")
  expect_true("jrw" %in% names(res_jrw$importance))
  expect_identical(attr(res_jrw$ipma$out, "importance_type"), r2_symbol)

  res_soc <- kda_regression(
    bkw_processed, "F600", predictors,
    importance_method = "sumOfCoefficients"
  )
  expect_true("coef" %in% names(res_soc$importance))
  expect_identical(attr(res_soc$ipma$out, "importance_type"), "Sum of Coefficients")
})

test_that("kda_regression() uses relative weights for more than 15 predictors", {
  # 16 predictors: the 14 items and two permuted copies (labelled, uncorrelated)
  d <- bkw_processed
  withr::with_seed(1, {
    d$noise_1 <- d$F800_1[sample(nrow(d))]
    d$noise_2 <- d$F800_2[sample(nrow(d))]
  })
  res <- kda_regression(d, "F600", c(paste0("F800_", 1:14), "noise_1", "noise_2"))
  expect_true("jrw" %in% names(res$importance))
  expect_equal(nrow(res$importance$out), 16)
})

test_that("kda_regression() creates the diagnostics on request", {
  res <- kda_regression(bkw_processed, "F600", c("F800_1", "F800_2"), diagnostics = TRUE)
  expect_s3_class(res$plots$diagnostics_correlation$p, "ggplot")
  expect_s3_class(res$plots$diagnostics_model, "check_model")
})

test_that("kda_regression() passes the plot arguments on", {
  res <- kda_regression(
    bkw_processed, "F600", c("F800_1", "F800_2"),
    importance_method = "jrw",
    importance_barPlot_args = list(color = "black")
  )
  expect_equal(unique(ggplot2::layer_data(res$plots$importance_barPlot$p, 1)$fill), "black")
})

test_that("kda_regression() rejects invalid input", {
  expect_error(kda_regression(bkw_processed, "F600"), "Insufficient arguments")
  expect_error(kda_regression(), "Insufficient arguments")

  d <- bkw_processed
  d$F800_1 <- as.numeric(d$F800_1)
  expect_error(kda_regression(d, "F600", predictors), "F800_1")

  expect_error(
    kda_regression(bkw_processed, "F600", predictors, importance_method = "nope"),
    "Invalid"
  )
})


# Plots ------------------------------------------------------------------------

test_that("the forest plot shows the coefficients without intercept", {
  m <- fixture_kda_lm()
  fp <- kda_forestPlot(m)
  expect_equal(sort(as.character(fp$d$Parameter)), predictors)
  expect_equal(
    fp$d$Coefficient[match(predictors, fp$d$Parameter)],
    unname(stats::coef(m)[predictors])
  )
  expect_match(fp$p$labels$subtitle, paste0("N = ", nrow(bkw_processed)))
  expect_match(fp$p$labels$subtitle, ya_format_numeric(kda_r2_value(m) * 100), fixed = TRUE)
  # Reference line at 0 for coefficients
  expect_equal(ggplot2::layer_data(fp$p, 1)$xintercept, 0)
})

test_that("the forest plot of exponentiated coefficients has its reference line at 1", {
  fp <- kda_forestPlot(fixture_kda_glm(), model_parameters_args = list(exponentiate = TRUE))
  expect_equal(ggplot2::layer_data(fp$p, 1)$xintercept, 1)
  expect_true(all(fp$d$Coefficient > 0))
})

test_that("the importance bar plot reports the total R2", {
  m <- fixture_kda_lm()
  imp <- kda_importance_domir(m)
  bp <- kda_importance_barPlot(m, imp)
  expect_equal(nrow(bp$d), 5)
  expect_equal(
    ggplot2::layer_data(bp$p, 1)$x[order(ggplot2::layer_data(bp$p, 1)$y)],
    sort(imp$out$Importance_Ratio)
  )
  expect_match(bp$p$labels$subtitle, ya_format_numeric(kda_r2_value(m) * 100), fixed = TRUE)

  # Sum of coefficients: the subtitle reports the sum and the R2 of the model
  soc <- kda_importance_sumOfCoefficients(m)
  bp_soc <- kda_importance_barPlot(m, soc)
  expect_match(bp_soc$p$labels$subtitle, "Sum of Coefficients = ", fixed = TRUE)
  expect_match(
    bp_soc$p$labels$subtitle,
    paste0("Total ", r2_symbol, " = ", ya_format_numeric(kda_r2_value(m) * 100)),
    fixed = TRUE
  )
  expect_match(bp_soc$d$label_geomLabel[1], "Coeff = ", fixed = TRUE)
})

test_that("the performance bar plot and the IPMA scatter plot use the results", {
  res <- fixture_kda_regression()
  pp <- res$plots$performance_barPlot
  expect_equal(
    pp$d$Performance_Ratio[match(predictors, pp$d$predictor)],
    res$performance$out$Performance_Ratio[match(predictors, res$performance$out$predictor)]
  )

  sp <- res$plots$ipma_scatterPlot
  expect_equal(sp$d$predictor_nr, seq_len(5))
  expect_setequal(sp$d$predictor, predictors)
  expect_true(all(c("Importance_Ratio", "Performance_Ratio", "recommendation", "label") %in% names(sp$d)))
})

test_that("the plots require labelled data", {
  d <- bkw_processed
  d$F800_1 <- as.numeric(d$F800_1)
  m <- stats::lm(F600 ~ F800_1 + F800_2, data = d)
  expect_error(kda_forestPlot(m), "complete haven labels")
  expect_error(kda_importance_barPlot(m, kda_importance_jrw(m)), "complete haven labels")
})


# Export -----------------------------------------------------------------------

test_that("kda_save_data_for_chart() writes the IPMA data into the template", {
  d <- fixture_kda_regression()$plots$ipma_scatterPlot$d
  file <- file.path(withr::local_tempdir(), "new", "kda.xlsx")
  expect_message(res <- kda_save_data_for_chart(d, file), "saved")
  expect_null(res)
  expect_true(file.exists(file))

  written <- openxlsx::read.xlsx(file, sheet = "Sheet1", startRow = 5, colNames = FALSE)
  written <- written[seq_len(nrow(d)), 1:4]
  expect_equal(written[[1]], d$predictor_nr, ignore_attr = TRUE)
  expect_equal(written[[2]], d$label)
  expect_equal(written[[3]], d$Importance_Ratio)
  expect_equal(written[[4]], d$Performance_Ratio)
})

test_that("kda_copy_pptx_template() copies the template into a new directory", {
  file <- file.path(withr::local_tempdir(), "new", "kda.pptx")
  expect_message(kda_copy_pptx_template(file), "copied")
  expect_true(file.exists(file))
  expect_equal(unname(tools::md5sum(file)), unname(tools::md5sum(ya_example("kda_template.pptx"))))
})

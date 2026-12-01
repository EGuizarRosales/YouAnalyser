# eda_summary() and eda_correlation()

d_bkw <- bkw_processed[c("F600", "F800_1", "F800_2", "F800_3")]

# eda_summary() ----------------------------------------------------------------

test_that("eda_summary() without output only returns the summary", {
  expect_silent(res <- eda_summary(d_bkw, console_output = FALSE, browser_output = FALSE))
  expect_named(res, c("summary", "descriptives"))
  expect_s3_class(res$summary, "summarytools")
  expect_null(res$descriptives)
})

test_that("eda_summary() prints the summary and the descriptive statistics", {
  suppressMessages(expect_output(
    res <- eda_summary(d_bkw, browser_output = FALSE),
    "Descriptive|Mean|F800_1"
  ))
  desc <- res$descriptives
  expect_s3_class(desc, "parameters_distribution")
  expect_equal(desc$Variable, names(d_bkw))
  expect_equal(desc$Mean[desc$Variable == "F800_1"], mean(as.numeric(d_bkw$F800_1)))
})

test_that("eda_summary() selects variables and passes arguments on", {
  res <- suppressMessages(utils::capture.output(
    out <- eda_summary(
      d_bkw,
      variables = c("F800_1", "F800_2"),
      browser_output = FALSE,
      describe_distribution_args = list(centrality = "median")
    )
  ))
  expect_equal(out$descriptives$Variable, c("F800_1", "F800_2"))
  expect_true("Median" %in% names(out$descriptives))
})

test_that("eda_summary() shows the summary in the browser", {
  shown <- NULL
  local_mocked_bindings(
    view = function(x, ...) shown <<- x,
    .package = "summarytools"
  )
  res <- suppressMessages(eda_summary(d_bkw, console_output = FALSE))
  expect_identical(shown, res$summary)
})


# eda_correlation() ------------------------------------------------------------

test_that("eda_correlation() computes the correlations of all pairs", {
  res <- eda_correlation(d_bkw)
  expect_named(res, c("d", "p"))
  expect_s3_class(res$p, "ggplot")
  expect_equal(nrow(res$d), choose(ncol(d_bkw), 2))

  row <- res$d[res$d$Parameter1 == "F600" & res$d$Parameter2 == "F800_2", ]
  expect_equal(row$r, stats::cor(as.numeric(d_bkw$F600), as.numeric(d_bkw$F800_2)))
  expect_equal(res$p$scales$get_scales("fill")$name, "r (Pearson)")
})

test_that("eda_correlation() uses the correlation type and the selected variables", {
  # A small sample: Spearman's p-values are slow to compute for large samples
  d_small <- d_bkw[1:150, ]
  res <- eda_correlation(
    d_small,
    variables = c("F800_1", "F800_2"),
    correlation_type = "spearman"
  )
  expect_equal(nrow(res$d), 1)
  expect_equal(
    res$d$rho,
    stats::cor(as.numeric(d_small$F800_1), as.numeric(d_small$F800_2), method = "spearman")
  )
})

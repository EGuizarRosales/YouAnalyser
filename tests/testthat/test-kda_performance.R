# kda_performance() and kda_ipma()

# Performance ------------------------------------------------------------------

test_that("performance is the mean rescaled with the range of the value labels", {
  out <- kda_performance(fixture_kda_lm())$out
  expect_named(
    out,
    c("predictor", "Performance_Raw", "Performance_Ratio", "Performance_Percent", "Performance_Rank")
  )
  expect_equal(out$predictor, paste0("F800_", 1:5))

  for (v in out$predictor) {
    x <- bkw_processed[[v]]
    codes <- unname(attr(x, "labels"))
    m <- mean(as.numeric(x))
    row <- out[out$predictor == v, ]
    expect_equal(row$Performance_Raw, m, info = v)
    expect_equal(row$Performance_Ratio, (m - min(codes)) / (max(codes) - min(codes)), info = v)
  }
  expect_equal(out$Performance_Percent, out$Performance_Ratio * 100)
  expect_equal(out$Performance_Rank, rank(-out$Performance_Raw))
})

test_that("performance uses the theoretical, not the observed range", {
  # Only the answers 3 to 5 are observed, the labels cover 1 to 7
  d <- bkw_processed[1:50, c("F600", "F800_1", "F800_2")]
  d$F800_1[] <- rep_len(c(3, 4, 5), 50)
  out <- kda_performance(stats::lm(F600 ~ F800_1 + F800_2, data = d))$out
  codes <- unname(attr(d$F800_1, "labels"))
  expect_equal(range(codes), c(1, 7))
  expect_equal(out$Performance_Ratio[1], (mean(as.numeric(d$F800_1)) - 1) / 6)
})

test_that("performance of binary predictors is the share of 1", {
  out <- kda_performance(stats::lm(F600 ~ F800_1 + F800_2, data = bkw_bin_predictors))$out
  expect_equal(out$Performance_Ratio, c(mean(bkw_bin_predictors$F800_1), mean(bkw_bin_predictors$F800_2)))
})

test_that("performance works for predictors without underscore in their name", {
  d <- dplyr::rename(bkw_processed, security = F800_1)
  out <- kda_performance(stats::lm(F600 ~ security + F800_2, data = d))$out
  expect_equal(out$predictor, c("security", "F800_2"))
  expect_false(anyNA(out$Performance_Ratio))
})

test_that("performance contains mean, sd, n and confidence interval", {
  perf <- kda_performance(fixture_kda_lm())$perf
  x <- as.numeric(bkw_processed$F800_1)
  row <- perf[perf$predictor == "F800_1", ]
  expect_equal(row$mean, mean(x))
  expect_equal(row$sd, stats::sd(x))
  expect_equal(row$n, length(x))
  ci <- stats::t.test(x)$conf.int
  expect_equal(c(row$ciLower, row$ciUpper), as.numeric(ci))
})

test_that("performance requires labelled predictors", {
  d <- bkw_processed
  d$F800_1 <- as.numeric(d$F800_1)
  expect_error(
    kda_performance(stats::lm(F600 ~ F800_1 + F800_2, data = d)),
    "complete haven labels"
  )
})


# IPMA -------------------------------------------------------------------------

test_that("the IPMA joins importance and performance per predictor", {
  m <- fixture_kda_lm()
  imp <- kda_importance_jrw(m)
  perf <- kda_performance(m)
  ipma <- kda_ipma(imp, perf)

  expect_equal(ipma$out$predictor, imp$out$predictor)
  expect_equal(ipma$out$Importance_Ratio, imp$out$Importance_Ratio)
  expect_equal(
    ipma$out$Performance_Ratio,
    perf$out$Performance_Ratio[match(ipma$out$predictor, perf$out$predictor)]
  )
  expect_equal(ipma$means$Importance_Ratio_Mean, mean(imp$out$Importance_Ratio))
  expect_equal(ipma$means$Performance_Ratio_Mean, mean(perf$out$Performance_Ratio))
  expect_identical(attr(ipma$out, "importance_type"), attr(imp$out, "importance_type"))
})

test_that("the IPMA quadrants are defined by the means of importance and performance", {
  imp <- list(out = tibble::tibble(
    predictor = c("a", "b", "c", "d"),
    Importance_Raw = c(4, 4, 1, 1),
    Importance_Ratio = c(0.4, 0.4, 0.1, 0.1)
  ))
  attr(imp$out, "importance_type") <- "Test"
  perf <- list(out = tibble::tibble(
    predictor = c("d", "c", "b", "a"),
    Performance_Raw = c(1, 9, 1, 9),
    Performance_Ratio = c(0.1, 0.9, 0.1, 0.9)
  ))
  ipma <- kda_ipma(imp, perf)$out
  expect_equal(
    as.character(ipma$recommendation),
    c("Keep up the good work", "Concentrate here", "Possible overkill", "Low priority")
  )
  expect_equal(
    levels(ipma$recommendation),
    c("Low priority", "Possible overkill", "Keep up the good work", "Concentrate here")
  )
  # Values equal to the mean belong to the upper quadrant
  imp$out$Importance_Ratio <- rep(0.25, 4)
  expect_true(all(
    kda_ipma(imp, perf)$out$recommendation %in% c("Keep up the good work", "Concentrate here")
  ))
})

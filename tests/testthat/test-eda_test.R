# eda_test()

d_eda <- sm_synthetic[1:600, ]

num <- function(x) as.numeric(haven::zap_labels(x))

# Complete cases of an item and a grouping variable, with the weights
complete_data <- function(var, group, data = d_eda) {
  d <- tibble::tibble(
    y = num(data[[var]]),
    g = droplevels(haven::as_factor(data[[group]])),
    w = data$weight
  )
  d[stats::complete.cases(d), ]
}


# Omnibus tests ----------------------------------------------------------------

test_that("parametric: one-way ANOVA and eta squared", {
  et <- eda_test(d_eda, F50_0_1, group = "age_group")
  expect_s3_class(et, "eda_test")
  om <- et$omnibus
  expect_equal(om$test, "ANOVA")

  d <- complete_data("F50_0_1", "age_group")
  a <- stats::anova(stats::lm(y ~ g, data = d))
  expect_equal(om$statistic, a$`F value`[1])
  expect_equal(c(om$df1, om$df2), a$Df)
  expect_equal(om$p, a$`Pr(>F)`[1])
  expect_equal(om$effect_size, a$`Sum Sq`[1] / sum(a$`Sum Sq`))
  expect_equal(om$n, nrow(d))
})

test_that("parametric with weights: weighted ANOVA", {
  om <- eda_test(d_eda, F50_0_1, group = "age_group", weight = "weight")$omnibus
  expect_equal(om$test, "Weighted ANOVA")
  d <- complete_data("F50_0_1", "age_group")
  a <- stats::anova(stats::lm(y ~ g, data = d, weights = d$w))
  expect_equal(om$statistic, a$`F value`[1])
  expect_equal(om$p, a$`Pr(>F)`[1])
})

test_that("nonparametric: Kruskal-Wallis test", {
  om <- eda_test(d_eda, F50_0_1, group = "age_group", method = "nonparametric")$omnibus
  d <- complete_data("F50_0_1", "age_group")
  kw <- stats::kruskal.test(y ~ g, data = d)
  expect_equal(om$test, "Kruskal-Wallis")
  expect_equal(om$statistic, unname(kw$statistic))
  expect_equal(om$p, kw$p.value)
})

test_that("categorical: chi-square test and Cramer's V", {
  om <- eda_test(d_eda, gender, group = "age_group")$omnibus
  tab <- table(
    droplevels(haven::as_factor(d_eda$gender)),
    droplevels(haven::as_factor(d_eda$age_group))
  )
  chi <- stats::chisq.test(tab, correct = FALSE)
  expect_equal(om$type, "categorical")
  expect_equal(om$statistic, unname(chi$statistic))
  expect_equal(om$p, chi$p.value)
  expect_equal(om$effect, "Cramer's V")
  expect_equal(om$effect_size, sqrt(unname(chi$statistic) / (sum(tab) * (min(dim(tab)) - 1))))
})

test_that("categorical with weights: weighted table rescaled to the sample size", {
  om <- eda_test(d_eda, gender, group = "age_group", weight = "weight")$omnibus
  tab <- stats::xtabs(
    weight ~ gender + age_group,
    data = data.frame(
      gender = droplevels(haven::as_factor(d_eda$gender)),
      age_group = droplevels(haven::as_factor(d_eda$age_group)),
      weight = d_eda$weight
    )
  )
  tab <- tab * nrow(d_eda) / sum(tab)
  chi <- stats::chisq.test(tab, correct = FALSE)
  expect_equal(om$test, "Chi-square (weighted)")
  expect_equal(om$statistic, unname(chi$statistic))
})

test_that("one row per variable with its label", {
  om <- eda_test(d_eda, c(F50_0_1, F50_0_2, gender), group = "region")$omnibus
  expect_equal(om$variable, c("F50_0_1", "F50_0_2", "gender"))
  expect_equal(om$type, c("numeric", "numeric", "categorical"))
  expect_equal(om$label[3], unname(sjlabelled::get_label(d_eda$gender)))
})


# Comparisons ------------------------------------------------------------------

test_that("pairwise comparisons: differences of the means with HC3 standard errors", {
  pw <- eda_test(d_eda, F50_0_1, group = "gender", reference = "groups")$pairwise
  d <- complete_data("F50_0_1", "gender")
  means <- tapply(d$y, d$g, mean)
  expect_equal(nrow(pw), 1)
  expect_equal(c(pw$group1, pw$group2), levels(d$g))
  expect_equal(c(pw$estimate1, pw$estimate2), as.vector(means))
  expect_equal(pw$difference, as.vector(means[1] - means[2]))

  fit <- stats::lm(y ~ g, data = d)
  se <- sqrt(sandwich::vcovHC(fit, type = "HC3")[2, 2])
  expect_equal(pw$se, se)
  expect_equal(abs(pw$t), abs(pw$difference) / se)
  expect_equal(pw$p, 2 * stats::pt(-abs(pw$difference) / se, df = nrow(d) - 2))
  expect_equal(pw$direction, if (pw$difference > 0) "higher" else "lower")
})

test_that("pairwise comparisons of three groups are adjusted with Holm", {
  pw <- eda_test(d_eda, F50_0_1, group = "age_group", reference = "groups")$pairwise
  expect_equal(nrow(pw), 3)
  expect_equal(pw$p_adj, stats::p.adjust(pw$p, "holm"))
  pw_none <- eda_test(
    d_eda, F50_0_1, group = "age_group", reference = "groups", p_adjust = "none"
  )$pairwise
  expect_equal(pw_none$p_adj, pw_none$p)
})

test_that("comparisons with the total, the rest and the mean of the groups", {
  d <- complete_data("F50_0_1", "age_group")
  means <- tapply(d$y, d$g, mean)

  total <- eda_test(d_eda, F50_0_1, group = "age_group", reference = "total")$pairwise
  expect_equal(total$group1, levels(d$g))
  expect_equal(unique(total$group2), "Total")
  expect_equal(total$estimate1, as.vector(means))
  expect_equal(unique(total$estimate2), mean(d$y))
  expect_equal(total$difference, as.vector(means) - mean(d$y))

  rest <- eda_test(d_eda, F50_0_1, group = "age_group", reference = "rest")$pairwise
  expect_equal(unique(rest$group2), "Rest")
  rest_means <- vapply(levels(d$g), \(l) mean(d$y[d$g != l]), numeric(1))
  expect_equal(rest$estimate2, unname(rest_means))

  meandev <- eda_test(d_eda, F50_0_1, group = "age_group", reference = "meandev")$pairwise
  expect_equal(unique(meandev$estimate2), mean(means))
  expect_equal(meandev$difference, as.vector(means) - mean(means))

  # Directions follow the differences
  expect_equal(total$direction, ifelse(total$difference > 0, "higher", "lower"))
})

test_that("weighted comparisons use the weighted means", {
  pw <- eda_test(d_eda, F50_0_1, group = "region", weight = "weight")$pairwise
  d <- complete_data("F50_0_1", "region")
  w_means <- vapply(levels(d$g), \(l) stats::weighted.mean(d$y[d$g == l], d$w[d$g == l]), numeric(1))
  expect_equal(pw$estimate1, unname(w_means))
  expect_equal(unique(pw$estimate2), stats::weighted.mean(d$y, d$w))
})

test_that("nonparametric comparisons report medians", {
  pw <- eda_test(
    d_eda, F50_0_1, group = "age_group", method = "nonparametric", reference = "groups"
  )$pairwise
  d <- complete_data("F50_0_1", "age_group")
  medians <- tapply(d$y, d$g, stats::median)
  expect_equal(pw$estimate1, as.vector(medians[pw$group1]))
  expect_true(all(is.na(pw$se)))
})


# Special cases and input ------------------------------------------------------

test_that("a single group gives no test", {
  d_one <- d_eda[haven::as_factor(d_eda$region) == "D-CH", ]
  et <- eda_test(d_one, c(F50_0_1, gender), group = "region")
  expect_equal(
    et$omnibus$test,
    c("Fewer than 2 groups", "Fewer than 2 groups or categories")
  )
  expect_equal(nrow(et$pairwise), 0)
  expect_true(all(c("group1", "group2", "p_adj") %in% names(et$pairwise)))
})

test_that("invalid input is rejected", {
  expect_error(eda_test(d_eda, F50_0_1), "group")
  expect_error(eda_test(d_eda, F50_0_1, group = "nope"), "name of a column")
  expect_error(eda_test(d_eda, F50_0_1, group = "region", method = "nope"))
  expect_error(eda_test(d_eda, F50_0_1, group = "region", reference = "nope"))
})

test_that("the print method shows the tests", {
  et <- eda_test(d_eda, F50_0_1, group = "age_group", reference = "groups")
  suppressMessages(expect_output(out <- print(et), "F50_0_1"))
  expect_identical(out, et)
})

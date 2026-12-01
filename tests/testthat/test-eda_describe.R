# eda_describe()

d_eda <- sm_synthetic[1:600, ]

num <- function(x) as.numeric(haven::zap_labels(haven::zap_missing(x)))

# Small data with SPSS user-defined missing values (99)
d_spss <- tibble::tibble(
  x = haven::labelled_spss(
    c(1, 2, 3, 4, 5, 99, 3, NA),
    labels = c(low = 1, high = 5, dk = 99),
    na_values = 99,
    label = "Item x"
  ),
  cat = haven::labelled_spss(
    c(1, 2, 1, 2, 99, 1, 2, 1),
    labels = c(yes = 1, no = 2, dk = 99),
    na_values = 99
  ),
  g = c(1, 1, 1, 1, 2, 2, 2, 2)
)


# Numeric variables ------------------------------------------------------------

test_that("unweighted statistics equal those of base R", {
  ed <- eda_describe(d_eda, F50_0_1)
  expect_s3_class(ed, "eda_describe")
  expect_null(ed$categorical)
  expect_null(ed$tests)

  row <- ed$numeric
  expect_equal(nrow(row), 1)
  expect_false(any(c("group", "n_eff") %in% names(row)))
  expect_equal(row$label, unname(sjlabelled::get_label(d_eda$F50_0_1)))

  x <- stats::na.omit(num(d_eda$F50_0_1))
  expect_equal(row$n, length(x))
  expect_equal(row$missing, sum(is.na(d_eda$F50_0_1)))
  expect_equal(row$mean, mean(x))
  expect_equal(row$sd, stats::sd(x))
  expect_equal(row$se, stats::sd(x) / sqrt(length(x)))
  expect_equal(c(row$ci_low, row$ci_high), as.numeric(stats::t.test(x)$conf.int))
  expect_equal(
    c(row$q1, row$median, row$q3),
    unname(stats::quantile(x, c(0.25, 0.5, 0.75)))
  )
  expect_equal(c(row$min, row$max), range(x))
})

test_that("conf_level changes the confidence interval", {
  row <- eda_describe(d_eda, F50_0_1, conf_level = 0.9)$numeric
  x <- stats::na.omit(num(d_eda$F50_0_1))
  expect_equal(
    c(row$ci_low, row$ci_high),
    as.numeric(stats::t.test(x, conf.level = 0.9)$conf.int)
  )
})

test_that("grouped statistics are computed per group, with an optional total", {
  ed <- eda_describe(d_eda, c(F50_0_1, F50_0_2), group = "region", total = TRUE)
  tbl <- ed$numeric
  expect_equal(levels(tbl$group), c("D-CH", "W-CH", "Total"))
  expect_equal(nrow(tbl), 2 * 3)
  expect_equal(unique(tbl$variable), c("F50_0_1", "F50_0_2"))

  region <- haven::as_factor(d_eda$region)
  expected <- tapply(num(d_eda$F50_0_2), region, mean, na.rm = TRUE)
  got <- tbl[tbl$variable == "F50_0_2" & tbl$group != "Total", ]
  expect_equal(got$mean, as.vector(expected[as.character(got$group)]))
  expect_equal(
    tbl$mean[tbl$variable == "F50_0_2" & tbl$group == "Total"],
    mean(num(d_eda$F50_0_2), na.rm = TRUE)
  )
})

test_that("weighted statistics use the weights", {
  tbl <- eda_describe(d_eda, F50_0_1, weight = "weight")$numeric
  ok <- !is.na(d_eda$F50_0_1)
  x <- num(d_eda$F50_0_1)[ok]
  w <- d_eda$weight[ok]
  expect_equal(tbl$mean, stats::weighted.mean(x, w))
  expect_equal(tbl$n, length(x))
  expect_equal(tbl$n_eff, sum(w)^2 / sum(w^2))
  m <- stats::weighted.mean(x, w)
  n_eff <- sum(w)^2 / sum(w^2)
  expect_equal(tbl$sd, sqrt(sum(w * (x - m)^2) / sum(w) * n_eff / (n_eff - 1)))
  expect_equal(tbl$se, tbl$sd / sqrt(n_eff))
})

test_that("user-defined missing values are excluded", {
  tbl <- eda_describe(d_spss, x)$numeric
  expect_equal(tbl$n, 6)
  expect_equal(tbl$missing, 2)
  expect_equal(tbl$mean, 3)
  expect_equal(tbl$max, 5)
})


# Categorical variables --------------------------------------------------------

test_that("categorical variables get frequencies and percentages", {
  ed <- eda_describe(d_eda, c(gender, age_group), group = "region")
  tbl <- ed$categorical
  expect_null(ed$numeric)
  expect_named(tbl, c("variable", "label", "group", "value", "n", "percent"))

  sums <- tbl |>
    dplyr::summarise(total = sum(.data$percent), .by = c("variable", "group"))
  expect_equal(sums$total, rep(100, nrow(sums)))

  counts <- table(haven::as_factor(d_eda$gender), haven::as_factor(d_eda$region))
  got <- tbl[tbl$variable == "gender", ]
  expect_equal(got$n, as.vector(counts[cbind(as.character(got$value), as.character(got$group))]))
})

test_that("weighted frequencies are the sums of the weights", {
  tbl <- eda_describe(d_eda, gender, weight = "weight")$categorical
  expect_true("n_weighted" %in% names(tbl))
  expected <- tapply(d_eda$weight, haven::as_factor(d_eda$gender), sum)
  expect_equal(tbl$n_weighted, as.vector(expected[as.character(tbl$value)]))
  expect_equal(tbl$percent, 100 * tbl$n_weighted / sum(tbl$n_weighted))
})

test_that("user-defined missing categories are excluded", {
  tbl <- eda_describe(d_spss, cat)$categorical
  expect_equal(as.character(tbl$value), c("yes", "no"))
  expect_equal(tbl$n, c(4, 3))
})


# Types, selection and input ---------------------------------------------------

test_that("variable types are detected and can be overridden", {
  ed <- eda_describe(d_eda, c(F50_0_1, gender))
  expect_equal(ed$settings$types, c(F50_0_1 = "numeric", gender = "categorical"))
  expect_equal(ed$numeric$variable, "F50_0_1")
  expect_equal(unique(ed$categorical$variable), "gender")

  ed_cat <- eda_describe(d_eda, F50_0_1, treat_as = "categorical")
  expect_null(ed_cat$numeric)
  expect_equal(sum(ed_cat$categorical$percent), 100)
})

test_that("variables can be selected with tidyselect or a character vector", {
  items <- c("F50_0_1", "F50_0_2")
  expect_equal(eda_describe(d_eda, items)$settings$vars, items)
  expect_equal(eda_describe(d_eda, dplyr::all_of(items))$settings$vars, items)
  expect_equal(
    eda_describe(d_eda, dplyr::starts_with("F50_0_1"))$settings$vars,
    grep("^F50_0_1", names(d_eda), value = TRUE)
  )
})

test_that("tests of group differences can be added", {
  ed <- eda_describe(d_eda, c(F50_0_1, gender), group = "region", test = TRUE)
  expect_s3_class(ed$tests, "eda_test")
  expect_equal(ed$tests, eda_test(d_eda, c(F50_0_1, gender), group = "region"))
  # Without group, no tests
  expect_null(eda_describe(d_eda, F50_0_1, test = TRUE)$tests)
})

test_that("cluster solutions can be described by cluster", {
  cl <- seg_cluster(fixture_seg_prep_mean(), "kmeans", k = 3, plots = FALSE, verbose = FALSE)
  tbl <- eda_describe(cl, F50_0_1, group = "cluster_k3")$numeric
  expect_equal(as.character(tbl$group), paste("Cluster", 1:3))
  expect_equal(tbl$n + tbl$missing, as.vector(table(cl$cluster)))
})

test_that("invalid input is rejected", {
  expect_error(eda_describe(1:3, x), "data frame")
  expect_error(eda_describe(d_eda), "at least one variable")
  expect_error(eda_describe(d_eda, dplyr::starts_with("nope")), "does not select")
  expect_error(eda_describe(d_eda, F50_0_1, group = "nope"), "name of a column")
  expect_error(eda_describe(d_eda, F50_0_1, weight = c("weight", "age")), "name of a column")
  expect_error(eda_describe(d_eda, c(F50_0_1, region), group = "region"), "cannot also be")
  d_neg <- d_eda
  d_neg$weight[1] <- -1
  expect_error(eda_describe(d_neg, F50_0_1, weight = "weight"), "must not be negative")
  expect_error(eda_describe(d_eda, F50_0_1, treat_as = "nope"))
})

test_that("the print method shows the tables", {
  ed <- eda_describe(d_eda, c(F50_0_1, gender), group = "region", test = TRUE)
  suppressMessages(expect_output(out <- print(ed), "F50_0_1"))
  expect_identical(out, ed)
})

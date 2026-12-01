# Internal helpers of eda_describe(), eda_test(), eda_plot() and eda_explore()

# Variable types and values ----------------------------------------------------

test_that("eda_var_type() distinguishes numeric and categorical variables", {
  expect_equal(eda_var_type(factor(c("a", "b"))), "categorical")
  expect_equal(eda_var_type(c("a", "b")), "categorical")
  expect_equal(eda_var_type(c(TRUE, FALSE)), "categorical")
  expect_equal(eda_var_type(c(1.5, 2, 3)), "numeric")

  # Labelled: numeric with at least min_labels labels or distinct values
  few <- haven::labelled(c(1, 2, 3, 1), labels = c(a = 1, b = 2, c = 3))
  expect_equal(eda_var_type(few), "categorical")
  expect_equal(eda_var_type(few, min_labels = 3), "numeric")
  scale_ends <- haven::labelled(c(1, 2, 3, 4, 5, 6, 7), labels = c(low = 1, high = 7))
  expect_equal(eda_var_type(scale_ends), "numeric")
  expect_equal(eda_var_type(sm_synthetic$F50_0_1), "numeric")
  expect_equal(eda_var_type(sm_synthetic$gender), "categorical")

  # User-defined missing values do not count as labels
  with_missing <- haven::labelled_spss(
    c(1, 2, 1, 98, 99),
    labels = c(a = 1, b = 2, x = 97, dk = 98, na = 99),
    na_range = c(97, 99)
  )
  expect_equal(eda_valid_label_codes(with_missing), c(1, 2), ignore_attr = TRUE)
  expect_equal(eda_var_type(with_missing, min_labels = 3), "categorical")
})

test_that("eda_factor_values() uses the labels and puts noise last", {
  x <- haven::labelled_spss(
    c(1, 2, 0, 99),
    labels = c(Noise = 0, A = 1, B = 2, dk = 99),
    na_values = 99
  )
  f <- eda_factor_values(x)
  expect_equal(levels(f), c("A", "B", "Noise"))
  expect_true(is.na(f[4]))
  expect_null(attr(f, "label"))
  expect_equal(levels(eda_factor_values(c(2, 1, 2))), c("1", "2"))
})

test_that("eda_numeric_values() removes labels and user-defined missing values", {
  x <- haven::labelled_spss(c(1, 2, 99), labels = c(dk = 99), na_values = 99)
  expect_equal(eda_numeric_values(x), c(1, 2, NA))
  expect_equal(eda_numeric_values(factor(c("b", "a"))), c(2, 1))
  expect_error(eda_numeric_values(c("a", "b"), "x"), "not numeric")
})


# Weighted statistics ----------------------------------------------------------

test_that("eda_wquantile() equals quantile() for equal weights", {
  x <- c(5, 1, 4, 2, 3, 9)
  probs <- c(0.25, 0.5, 0.75)
  expect_equal(eda_wquantile(x, rep(2, 6), probs), unname(stats::quantile(x, probs)))
})

test_that("eda_wquantile() returns the first value with cumulative weight >= p", {
  # Cumulative weights of 1, 2, 3: 0.25, 0.5, 1
  expect_equal(eda_wquantile(c(3, 1, 2), c(2, 1, 1), c(0.25, 0.5, 0.6, 1)), c(1, 2, 3, 3))
})

test_that("eda_wstats() ignores missing values and zero weights", {
  s <- eda_wstats(c(1, 2, 3, NA, 100), c(1, 1, 2, 1, 0))
  expect_equal(s$n, 3)
  expect_equal(s$missing, 1)
  expect_equal(s$mean, stats::weighted.mean(c(1, 2, 3), c(1, 1, 2)))
  expect_equal(s$n_eff, 16 / 6)
  expect_equal(s$max, 3)

  empty <- eda_wstats(c(NA, NA), c(1, 1))
  expect_equal(empty$n, 0L)
  expect_true(is.na(empty$mean))
})


# Labels and printing ----------------------------------------------------------

test_that("eda_axis_labels() makes duplicated labels unique", {
  labels <- c(a = "Same", b = "Same", c = "Other")
  out <- eda_axis_labels(names(labels), labels, "label")
  expect_equal(unname(out), c("Same (a)", "Same (b)", "Other"))
  expect_equal(unname(eda_axis_labels(names(labels), labels, "name")), c("a", "b", "c"))
  expect_equal(unname(eda_axis_labels(names(labels), labels, "both"))[3], "c: Other")
})

test_that("eda_format_p() formats p-values", {
  expect_equal(eda_format_p(c(0.0001, 0.0456, NA)), c("< .001", ".046", NA))
})


# Gadget helpers ---------------------------------------------------------------

test_that("choices of variables, groups and weights", {
  d <- sm_synthetic[1:100, c("id", "weight", "gender", "age", "region", "F50_0_1")]
  d$cluster_k3 <- rep_len(1:3, 100)

  choices <- eda_var_choices(d, c("gender", "id"))
  expect_equal(unname(choices), c("gender", "id"))
  expect_match(names(choices)[1], "^gender: ")
  expect_equal(eda_var_choices(d, character(0)), character(0))
  expect_named(eda_var_choices_df(d, "gender"), c("label", "value"))

  groups <- unname(eda_group_choices(d))
  expect_equal(groups[1], "cluster_k3")
  expect_true(all(c("gender", "region") %in% groups))
  expect_false(any(c("id", "age", "weight") %in% groups))

  expect_equal(unname(eda_weight_choices(d))[1], "weight")
})

test_that("eda_codebook() describes the selected variables", {
  cb <- eda_codebook(sm_synthetic, c("gender", "F50_0_1"))
  expect_equal(cb$variable, c("gender", "F50_0_1"))
  expect_equal(cb$type, c("categorical", "numeric"))
  expect_equal(cb$missing[2], sum(is.na(sm_synthetic$F50_0_1)))
  expect_match(cb$value_labels[1], "[1]", fixed = TRUE)
})

test_that("eda_call_string() writes reproducible code", {
  args <- list(vars = c("a", "b"), group = NULL, total = TRUE)
  code <- eda_call_string("eda_describe", "my_data", args)
  expect_equal(code, "eda_describe(\n  my_data,\n  vars = c(\"a\", \"b\"),\n  total = TRUE\n)")
  # The code reproduces the arguments (NULL arguments are dropped)
  evaluated <- eval(parse(text = code), list(eda_describe = list, my_data = 1))
  expect_equal(evaluated, list(1, vars = c("a", "b"), total = TRUE))
})

test_that("eda_session_objects() finds data frames and cluster solutions", {
  env <- new.env()
  env$df <- data.frame(x = 1)
  env$num <- 1:3
  env$cl <- structure(list(), class = "seg_cluster")
  expect_setequal(names(eda_session_objects(env)), c("df", "cl"))
})

test_that("eda_resolve_data() adds the cluster variables of segmentations", {
  cl <- seg_cluster(fixture_seg_prep_mean(), "kmeans", k = 3, plots = FALSE, verbose = FALSE)
  d <- eda_resolve_data(cl)
  expect_true("cluster_k3" %in% names(d))
  expect_equal(as.numeric(d$cluster_k3), as.numeric(cl$cluster))
  expect_equal(unname(sjlabelled::get_labels(d$cluster_k3)), paste("Cluster", 1:3))

  set <- seg_cluster(fixture_seg_prep_mean(), "kmeans", k = 2:3, plots = FALSE, verbose = FALSE)
  expect_true(all(c("cluster_k2", "cluster_k3") %in% names(eda_resolve_data(set))))

  expect_error(eda_resolve_data(list(a = 1)), "data frame")
})

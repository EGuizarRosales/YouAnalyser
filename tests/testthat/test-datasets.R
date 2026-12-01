# The bundled datasets: structure as documented in R/data.R

is_labelled <- function(data) all(purrr::map_lgl(data, haven::is.labelled))
bkw_items <- c("F600", paste0("F800_", 1:14))

test_that("the datasets have the documented dimensions", {
  dims <- list(
    bkw_synthetic = c(1216, 18),
    bkw_missings = c(1216, 18),
    bkw_processed = c(1104, 15),
    bkw_bin = c(1104, 15),
    bkw_bin_outcome = c(1104, 15),
    bkw_bin_predictors = c(1104, 15),
    bkw_unlabelled = c(1104, 15),
    bkw_labels = c(105, 4),
    deka_sample = c(1000, 3),
    chm_synthetic = c(815, 8),
    sm_synthetic = c(1401, 75),
    sim_segments = c(600, 22)
  )
  for (name in names(dims)) {
    expect_equal(dim(get(name)), dims[[name]], info = name)
  }
})

test_that("the KDA datasets have the outcome and 14 predictors", {
  for (name in c("bkw_processed", "bkw_bin", "bkw_bin_outcome", "bkw_bin_predictors", "bkw_unlabelled")) {
    expect_named(get(name), bkw_items, info = name)
  }
  for (name in c("bkw_processed", "bkw_bin", "bkw_bin_outcome", "bkw_bin_predictors")) {
    expect_true(is_labelled(get(name)), info = name)
  }
  expect_false(any(purrr::map_lgl(bkw_unlabelled, haven::is.labelled)))
  expect_false(anyNA(bkw_processed))
  expect_true(anyNA(bkw_missings[bkw_items]))
})

test_that("binary versions have binary outcomes or predictors", {
  n_values <- function(x) length(unique(stats::na.omit(as.numeric(x))))
  expect_equal(n_values(bkw_bin_outcome$F600), 2)
  expect_gt(n_values(bkw_bin_outcome$F800_1), 2)
  expect_gt(n_values(bkw_bin_predictors$F600), 2)
  expect_true(all(purrr::map_dbl(bkw_bin_predictors[-1], n_values) == 2))
  expect_true(all(purrr::map_dbl(bkw_bin, n_values) == 2))
})

test_that("the codebook bkw_labels fits bkw_unlabelled", {
  expect_named(bkw_labels, c("variable", "variable_label", "value", "value_label"))
  expect_setequal(unique(bkw_labels$variable), names(bkw_unlabelled))
})

test_that("the segmentation and PSM datasets have the documented variables", {
  expect_true(all(c("id", "weight", "cluster_benchmark", "gender", "age_group") %in% names(sm_synthetic)))
  expect_equal(sum(startsWith(names(sm_synthetic), "F50_0_")), 20)
  expect_equal(sum(startsWith(names(sim_segments), "item_")), 20)
  expect_named(
    chm_synthetic,
    c(
      "id", "weight", "tooCheap", "cheap", "tooExpensive", "expensive",
      "purchaseIntentionCheap", "purchaseIntentionExpensive"
    )
  )
  expect_true(all(chm_synthetic$weight > 0))
})

test_that("the bundled .sav files match the datasets", {
  for (name in c("bkw_synthetic", "sm_synthetic", "sim_segments")) {
    sav <- haven::read_sav(ya_example(paste0(name, ".sav")))
    expect_equal(dim(sav), dim(get(name)), info = name)
    expect_equal(names(sav), names(get(name)), info = name)
  }
})

test_that("the YouGov colors are hex codes", {
  expect_length(yougov_colors, 24)
  expect_true(all(grepl("^#[0-9A-Fa-f]{6}$", yougov_colors)))
  expect_false(is.null(names(yougov_colors)))
  expect_true(all(grepl("^#[0-9A-Fa-f]{6}$", yougov_palette)))
})

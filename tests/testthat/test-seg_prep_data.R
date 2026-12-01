# seg_prep_data() (except mice, see test-seg_prep.R), seg_distance() and
# seg_clustering_tendency()

d_small <- sm_synthetic[1:150, c("id", "F50_0_1", "F50_0_2", "F50_0_3", "F50_0_4")]
items <- c("F50_0_1", "F50_0_2", "F50_0_3", "F50_0_4")

prep_small <- function(...) {
  seg_prep_data(d_small, vars = dplyr::all_of(items), id = "id", verbose = FALSE, ...)
}

raw_values <- function(data = d_small) {
  as.data.frame(lapply(data[items], \(x) as.numeric(haven::zap_labels(x))))
}


# Missing values ---------------------------------------------------------------

test_that("omit drops respondents with missing values", {
  p <- prep_small()
  complete <- stats::complete.cases(raw_values())
  expect_s3_class(p, "seg_prep")
  expect_equal(nrow(p$data), sum(complete))
  expect_equal(p$info$n_input, nrow(d_small))
  expect_equal(p$info$n_dropped_omit + p$info$n_dropped_all_missing, sum(!complete))
  expect_equal(p$info$n_output, sum(complete))
  expect_equal(p$data_full$id, d_small$id[complete], ignore_attr = TRUE)
  expect_false(anyNA(p$data))
})

test_that("mean and median imputation use the statistics of the original data", {
  for (m in c("mean", "median")) {
    p <- prep_small(missing = m, scale = "none")
    expected <- vapply(raw_values(), \(x) match.fun(m)(x, na.rm = TRUE), numeric(1))
    expect_equal(p$settings$impute_values, expected, info = m)
    expect_false(anyNA(p$data), info = m)
    # Imputed values in the data
    raw <- raw_values()[p$row_index, ]
    miss <- is.na(raw$F50_0_1)
    if (any(miss)) {
      expect_equal(unique(p$data$F50_0_1[miss]), unname(expected["F50_0_1"]), info = m)
    }
  }
})

test_that("max_missing_prop drops respondents with too many missing values", {
  d <- d_small
  d$F50_0_1[1:3] <- NA
  d$F50_0_2[1:3] <- NA
  p <- seg_prep_data(
    d,
    vars = dplyr::all_of(items), id = "id",
    missing = "mean", max_missing_prop = 0.25, verbose = FALSE
  )
  expect_gte(p$info$n_dropped_max_missing, 3)
  expect_false(any(d$id[1:3] %in% p$data_full$id))
})

test_that("respondents without any answer are always dropped", {
  d <- d_small
  d[1, items] <- NA
  p <- seg_prep_data(d, vars = dplyr::all_of(items), id = "id", missing = "mean", verbose = FALSE)
  expect_equal(p$info$n_dropped_all_missing, 1)
  expect_false(d$id[1] %in% p$data_full$id)
})


# Scaling ----------------------------------------------------------------------

test_that("z scaling, range scaling and no scaling", {
  z <- prep_small(missing = "mean")$data
  expect_equal(unname(colMeans(z)), rep(0, 4))
  expect_equal(unname(apply(z, 2, stats::sd)), rep(1, 4))

  r <- prep_small(missing = "mean", scale = "range")$data
  expect_equal(unname(apply(r, 2, min)), rep(0, 4))
  expect_equal(unname(apply(r, 2, max)), rep(1, 4))

  p_none <- prep_small(scale = "none")
  expect_equal(as.data.frame(p_none$data), raw_values()[p_none$row_index, ], ignore_attr = TRUE)
})

test_that("constant variables are removed with a warning", {
  d <- d_small
  d$const <- 5
  expect_warning(
    p <- seg_prep_data(d, vars = -"id", id = "id", missing = "mean", verbose = FALSE),
    "Constant variable"
  )
  expect_equal(p$info$dropped_constant_vars, "const")
  expect_equal(names(p$data), items)
})


# Distances --------------------------------------------------------------------

test_that("the distance matrix of the prepared data is computed", {
  p <- prep_small()
  expect_s3_class(p$dist, "dist")
  expect_equal(attr(p$dist, "Size"), nrow(p$data))
  expect_equal(as.numeric(p$dist), as.numeric(stats::dist(p$data)))

  expect_null(prep_small(compute_distance = FALSE)$dist)

  p_gower <- prep_small(distance = "gower")
  expect_equal(p_gower$settings$distance_engine, "daisy")
  expect_s3_class(p_gower$dist, "dissimilarity")
})

test_that("seg_distance() equals stats::dist() and cluster::daisy()", {
  x <- prep_small()$data
  expect_equal(
    as.numeric(seg_distance(x, "manhattan")),
    as.numeric(stats::dist(x, "manhattan"))
  )
  expect_equal(
    as.numeric(seg_distance(x, "gower")),
    as.numeric(cluster::daisy(x, metric = "gower"))
  )
  expect_error(seg_distance(x, "nope"))
})

test_that("seg_prep_data() rejects invalid input", {
  expect_error(prep_small(missing = "nope"))
  expect_error(prep_small(scale = "nope"))
  expect_error(seg_prep_data(d_small, vars = dplyr::all_of(items), id = "nope", verbose = FALSE))
})

test_that("the print method summarizes the preparation", {
  msgs <- testthat::capture_messages(print(prep_small()))
  expect_true(any(grepl("respondent", msgs, ignore.case = TRUE)))
})


# Clustering tendency ----------------------------------------------------------

test_that("clearly clustered data have a higher Hopkins statistic than random data", {
  p <- seg_prep_data(
    sim_segments[1:300, ],
    vars = dplyr::starts_with("item_"),
    id = "id",
    verbose = FALSE
  )
  tend <- seg_clustering_tendency(p, verbose = FALSE)
  expect_s3_class(tend, "seg_tendency")
  expect_equal(tend$hopkins$data, c("actual", "random"))
  actual <- tend$hopkins$hopkins[1]
  expect_gt(actual, 0.75)
  expect_gt(actual, tend$hopkins$hopkins[2])
  expect_equal(dim(tend$random_data), dim(p$data))
  expect_s3_class(tend$plot, "ggplot")
  # Reproducible with the seed
  expect_equal(seg_clustering_tendency(p, verbose = FALSE)$hopkins, tend$hopkins)

  msgs <- paste(testthat::capture_messages(print(tend)), collapse = "")
  expect_match(msgs, "Hopkins")
})

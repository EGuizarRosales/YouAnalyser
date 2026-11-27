test_that("dp_inspect_codebook() accepts custom label widths", {
  expect_no_error(
    out <- dp_inspect_codebook(deka_sample, variable_label_width = 40, value_label_width = 30)
  )
  expect_s3_class(out, "data_codebook")
  expect_error(dp_inspect_codebook(1:3), "must be a data frame")
})

test_that("dp_copy_codebook_template() creates the directory", {
  dir <- withr::local_tempdir()
  file_xlsx <- file.path(dir, "new", "sub", "codebook.xlsx")
  expect_message(res <- dp_copy_codebook_template(file_xlsx), "copied")
  expect_true(file.exists(file_xlsx))
  expect_identical(res, file_xlsx)
  expect_named(
    openxlsx::read.xlsx(file_xlsx),
    c("variable", "variable_label", "value", "value_label")
  )
})

test_that("dp_convert_to_labelled() labels the data", {
  out <- dp_convert_to_labelled(bkw_unlabelled, bkw_labels)
  expect_true(all(purrr::map_lgl(out, haven::is.labelled)))
  expect_identical(
    sjlabelled::get_label(out$F600),
    bkw_labels$variable_label[match("F600", bkw_labels$variable)]
  )
  expect_length(attr(out$F600, "labels"), 7)
  expect_identical(as.numeric(out$F600), as.numeric(bkw_unlabelled$F600))
})

test_that("dp_convert_to_labelled() validates the codebook", {
  expect_error(
    dp_convert_to_labelled(bkw_unlabelled, bkw_labels[c("variable", "value")]),
    "missing required columns"
  )
  cb <- bkw_labels
  cb$variable[1] <- "does_not_exist"
  expect_error(dp_convert_to_labelled(bkw_unlabelled, cb), "does_not_exist")
})

test_that("dp_label_automatically() uses theoretical min/max", {
  d <- bkw_processed[c("F800_1", "F800_2")] |>
    dplyr::mutate(dplyr::across(dplyr::everything(), haven::zap_labels))
  d <- dplyr::mutate(d, F800_2 = haven::zap_label(F800_2))
  out <- suppressWarnings(dp_label_automatically(
    d,
    data.frame(variable = "F800_1", min = 1, max = 7)
  ))
  expect_equal(unname(attr(out$F800_1, "labels")), c(1, 7))
  expect_identical(attr(out$F800_2, "label"), "F800_2")
  expect_warning(
    expect_warning(dp_label_automatically(d), "Missing value"),
    "Missing variable"
  )
})

test_that("dp_recode_missing() lists suspicious values without missing_values", {
  expect_error(dp_recode_missing(deka_sample), "777")
  expect_error(dp_recode_missing(bkw_processed), "No suspicious values")
})

test_that("dp_recode_missing() recodes values and drops their labels", {
  out <- suppressMessages(dp_recode_missing(deka_sample, c(777, 977)))
  expect_false(any(out$q117 %in% 777, na.rm = TRUE))
  expect_false(977 %in% attr(out$q120, "labels"))
  expect_identical(sum(is.na(out$q120)), sum(deka_sample$q120 == 977))
})

test_that("dp_recode_missing() on a subset leaves the other variables unchanged", {
  out <- suppressMessages(dp_recode_missing(deka_sample, c(777, 977)))
  out["q118"] <- suppressMessages(dp_recode_missing(out["q118"], 14))
  expect_false(any(out$q118 == 14, na.rm = TRUE))
  expect_false(14 %in% attr(out$q118, "labels"))
  # 14 is still a valid answer in q120
  expect_identical(sum(out$q120 == 14, na.rm = TRUE), sum(deka_sample$q120 == 14))
  expect_true(14 %in% attr(out$q120, "labels"))

  out_dplyr <- deka_sample |>
    dp_recode_missing(c(777, 977)) |>
    dplyr::mutate(dp_recode_missing(dplyr::pick(q118), 14)) |>
    suppressMessages()
  expect_identical(out_dplyr, out)
})

test_that("dp_recode_missing() message does not depend on the data expression", {
  msgs <- testthat::capture_messages(
    dplyr::mutate(deka_sample, dp_recode_missing(dplyr::pick(q118), 777))
  )
  expect_false(any(grepl("pick|deka_sample", msgs)))
  expect_true(any(grepl("dp_inspect_codebook", msgs)))
})

test_that("dp_recode_missing() updates SPSS user-defined missing values", {
  x <- haven::labelled_spss(c(1, 2, 99), labels = c(a = 1, b = 2, dk = 99), na_values = 99)
  out <- suppressMessages(dp_recode_missing(data.frame(x = x), 99))
  expect_true(is.na(out$x[3]))
  expect_null(attr(out$x, "na_values"))
  expect_false(99 %in% attr(out$x, "labels"))
})

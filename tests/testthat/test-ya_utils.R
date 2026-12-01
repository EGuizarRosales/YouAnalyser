# ya_save_plot(), ya_choose_file(), ya_choose_file_path() and internal helpers

p_scatter <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
p_hist <- ggplot2::ggplot(mtcars, ggplot2::aes(mpg)) + ggplot2::geom_histogram(bins = 5)

# ya_save_plot() ---------------------------------------------------------------

test_that("a single plot is saved as JPEG, creating the folder", {
  file <- file.path(withr::local_tempdir(), "new", "plot.jpeg")
  expect_message(ya_save_plot(p_scatter, file, width = 10, height = 5, resolution = 72), "saved")
  expect_true(file.exists(file))
  # JPEG files start with the bytes FF D8
  expect_equal(readBin(file, "raw", 2), as.raw(c(0xff, 0xd8)))
  expect_no_message(ya_save_plot(p_scatter, file, resolution = 72, verbose = FALSE))
})

test_that("a named list of plots is saved into a folder", {
  dir <- file.path(withr::local_tempdir(), "plots")
  # Elements: a plot, a list with the plot in `p` (as in kda_regression())
  plots <- list(scatter = p_scatter, histogram = list(d = mtcars, p = p_hist))
  expect_message(
    files <- ya_save_plot(plots, dir, width = 10, height = 5, resolution = 72),
    "2 plots saved"
  )
  expect_named(files, c("scatter", "histogram"))
  expect_equal(basename(unname(files)), c("scatter.jpeg", "histogram.jpeg"))
  expect_true(all(file.exists(files)))
})

test_that("elements without a plot are skipped with a warning", {
  dir <- withr::local_tempdir()
  plots <- list(scatter = p_scatter, empty = NULL, no_p = list(d = mtcars))
  expect_warning(
    files <- ya_save_plot(plots, dir, resolution = 72, verbose = FALSE),
    "Skipped 2 elements"
  )
  expect_named(files, "scatter")
})

test_that("ya_save_plot() rejects invalid paths and lists", {
  dir <- withr::local_tempdir()
  expect_error(ya_save_plot(p_scatter, c("a.jpeg", "b.jpeg")), "single string")
  expect_error(ya_save_plot(p_scatter, file.path(dir, "plot.png")), "must end with")
  expect_error(ya_save_plot(list(), dir), "empty list")
  expect_error(ya_save_plot(list(a = p_scatter), file.path(dir, "a.jpeg")), "must be a folder")
  expect_error(ya_save_plot(list(p_scatter, p_hist), dir), "must be named")
  expect_error(ya_save_plot(list(a = p_scatter, a = p_hist), dir), "must be unique")
  expect_error(
    suppressWarnings(ya_save_plot(list(a = NULL, b = list()), dir)),
    "contains no plots"
  )
})


# File choosers ----------------------------------------------------------------

test_that("ya_choose_file_path() combines the chosen folder and the file name", {
  dir <- withr::local_tempdir()
  local_mocked_bindings(tk_choose.dir = function(...) dir, .package = "tcltk")
  expect_equal(
    ya_choose_file_path("report.xlsx"),
    file.path(normalizePath(dir, winslash = "/"), "report.xlsx")
  )
})

test_that("ya_choose_file() returns the normalized path of the chosen file", {
  file <- withr::local_tempfile(fileext = ".sav")
  writeLines("x", file)
  local_mocked_bindings(tk_choose.files = function(...) file, .package = "tcltk")
  expect_equal(ya_choose_file(), normalizePath(file, winslash = "/"))
})

test_that("the file choosers stop if the selection is cancelled", {
  local_mocked_bindings(
    tk_choose.dir = function(...) NA_character_,
    tk_choose.files = function(...) NA_character_,
    .package = "tcltk"
  )
  expect_error(ya_choose_file_path("x.xlsx"), "cancelled")
  expect_error(ya_choose_file(), "cancelled")
})


# Internal helpers -------------------------------------------------------------

test_that("ya_format_numeric() rounds and keeps trailing zeros", {
  expect_equal(ya_format_numeric(1.5), "1.50")
  expect_equal(ya_format_numeric(1.23456, digits = 3), "1.235")
  expect_equal(ya_format_numeric(c(1, 10.1)), c(" 1.00", "10.10"))
})

test_that("ya_get_predictor_labels() returns the variable labels of the predictors", {
  m <- stats::lm(F600 ~ F800_1 + F800_2, data = bkw_processed)
  labels <- ya_get_predictor_labels(m)
  expect_equal(labels$predictor, c("F800_1", "F800_2"))
  expect_equal(labels$label[1], unname(sjlabelled::get_label(bkw_processed$F800_1)))
  expect_equal(labels$label_withPred[1], paste0("F800_1: ", labels$label[1]))
})

test_that("ya_example() lists and finds the example files", {
  files <- ya_example()
  expect_true(all(c("kda_template.xlsx", "psm_template.pptx", "sm_synthetic.sav") %in% files))
  expect_true(file.exists(ya_example("kda_template.xlsx")))
  expect_error(ya_example("does_not_exist.sav"))
})

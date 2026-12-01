# Run kda_interactive_workflow() non-interactively in a temporary KDA project:
# the menu is answered with `menu_choice`, the file name with "kda_report", and
# nothing is opened in the browser.
run_workflow <- function(data, menu_choice = 1L, preparePPTX = TRUE, env = parent.frame()) {
  base <- withr::local_tempdir(.local_envir = env)
  utils::capture.output(
    suppressMessages(ya_setup_folder_structure("proj", base_path = base, template = "kda"))
  )
  proj <- file.path(base, "proj")
  path_sav <- file.path(base, "data.sav")
  haven::write_sav(data, path_sav)

  local_mocked_bindings(
    kda_workflow_ask_menu = function(choices, title) menu_choice,
    kda_workflow_ask_text = function(prompt) "kda_report",
    kda_workflow_open_file = function(path) invisible(NULL),
    .env = env
  )
  local_mocked_bindings(
    view = function(...) invisible(NULL),
    .package = "summarytools",
    .env = env
  )
  withr::local_dir(proj, .local_envir = env)
  withr::local_options(cli.progress_show_after = Inf, .local_envir = env)

  # Capture the messages (outer) and the printed output (inner)
  out <- utils::capture.output(
    printed <- utils::capture.output(
      kda_interactive_workflow(
        path_to_data = path_sav,
        outcome = "F600",
        predictors = c("F800_1", "F800_2", "F800_3"),
        preparePPTX = preparePPTX
      )
    ),
    type = "message"
  )
  list(dir = proj, output = out)
}

test_that("the workflow saves all plots and the PowerPoint files", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  res <- run_workflow(bkw_processed)

  plots <- c(
    "diagnostics_correlation", "diagnostics_model", "model_forestPlot",
    "importance_barPlot", "performance_barPlot", "ipma_scatterPlot"
  )
  for (p in plots) {
    expect_true(
      file.exists(file.path(res$dir, "03_output", "plots", paste0(p, ".jpeg"))),
      info = p
    )
  }
  expect_true(file.exists(file.path(res$dir, "03_output", "data", "kda_report.xlsx")))
  expect_true(file.exists(file.path(res$dir, "03_output", "reports", "kda_report.pptx")))
  expect_true(file.exists(file.path(res$dir, "01_input", "data", "raw", "data.sav")))
  expect_true(any(grepl("Workflow completed successfully", res$output)))
})

test_that("the workflow stops if the user does not confirm the data", {
  expect_error(run_workflow(bkw_processed, menu_choice = 2L), "canceled by user")
  expect_error(run_workflow(bkw_processed, menu_choice = 0L), "No option selected")
})


# Checks of the workflow -------------------------------------------------------

test_that("missing values are reported per variable, with a warning above the threshold", {
  d <- bkw_processed[1:10, c("F600", "F800_1", "F800_2")]
  d$F800_1[1:3] <- NA
  d$F800_2[1] <- NA
  msgs <- paste(
    testthat::capture_messages(
      kda_workflow_report_missings(d, outcome = "F600", cols_with_missing = c("F800_1", "F800_2"))
    ),
    collapse = ""
  )
  expect_match(msgs, "F800_1: 3 (30.00%)", fixed = TRUE)
  expect_match(msgs, "F800_2: 1 (10.00%)", fixed = TRUE)
  expect_match(msgs, "at least one missing value: 3 of 10", fixed = TRUE)
  expect_match(msgs, "Missing values in the outcome would be imputed")
  # Only F800_1 has more than 20% missing values
  expect_match(msgs, "More than 20% missing values in 1 variable: F800_1")

  d$F600[2] <- NA
  msgs_outcome <- paste(
    testthat::capture_messages(
      kda_workflow_report_missings(d, outcome = "F600", cols_with_missing = c("F600", "F800_1"))
    ),
    collapse = ""
  )
  expect_match(msgs_outcome, "The outcome F600 has missing values")
})

test_that("significant negative coefficients are reported", {
  params <- data.frame(
    Parameter = c("(Intercept)", "a", "b", "c"),
    Coefficient = c(-1, -0.5, -0.2, 0.3),
    p = c(0.001, 0.01, 0.2, 0.001)
  )
  msgs <- paste(testthat::capture_messages(kda_workflow_check_negative_coefficients(params)), collapse = "")
  expect_match(msgs, "negative coefficient detected")
  expect_match(msgs, "\"a\"")
  expect_no_match(msgs, "\"b\"")

  # Several coefficients: plural
  params$p[3] <- 0.01
  msgs_2 <- paste(testthat::capture_messages(kda_workflow_check_negative_coefficients(params)), collapse = "")
  expect_match(msgs_2, "negative coefficients detected")

  msgs_pooled <- paste(
    testthat::capture_messages(kda_workflow_check_negative_coefficients(params, pooled = TRUE)),
    collapse = ""
  )
  # cli wraps long lines: compare without line breaks
  expect_match(gsub("\\s+", " ", msgs_pooled), "pooled across the imputed datasets")

  # No significant negative coefficient: no message
  params$Coefficient <- abs(params$Coefficient)
  expect_no_message(kda_workflow_check_negative_coefficients(params))
})

test_that("the R2 is rated as low, moderate or high", {
  rate <- function(r2) paste(testthat::capture_messages(kda_workflow_check_r2(r2)), collapse = "")
  expect_match(rate(0.1), "Low")
  expect_match(rate(0.1), "10.00%", fixed = TRUE)
  expect_match(rate(0.3), "Moderate")
  expect_match(rate(0.5), "High")
})

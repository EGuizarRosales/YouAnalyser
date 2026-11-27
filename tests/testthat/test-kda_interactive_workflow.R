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

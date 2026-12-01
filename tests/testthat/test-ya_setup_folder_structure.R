test_that("the folder structure is created with the seg template and without R project", {
  base <- withr::local_tempdir()

  # The folder tree is printed: captured to keep the test output clean
  utils::capture.output(
    suppressMessages(ya_setup_folder_structure("proj", base_path = base, template = "seg"))
  )
  proj <- file.path(base, "proj")
  expect_true(file.exists(file.path(proj, "02_scripts", "seg.R")))
  for (d in c("01_input/data/raw", "01_input/data/processed", "03_output/plots")) {
    expect_true(dir.exists(file.path(proj, d)), info = d)
  }
  expect_length(list.files(proj, pattern = "\\.Rproj$"), 0)
})

test_that("templates are available and unknown templates are rejected early", {
  expect_true(all(
    c("kda.R", "seg.R") %in% list.files(system.file("templates", package = "YouAnalyser"))
  ))

  base <- withr::local_tempdir()
  expect_error(
    ya_setup_folder_structure("proj", base_path = base, template = "nope"),
    "not found"
  )
  expect_false(dir.exists(file.path(base, "proj")))
})

test_that("the templates are valid R code", {
  for (template in c("kda.R", "seg.R")) {
    expect_no_error(parse(system.file("templates", template, package = "YouAnalyser")))
  }
})

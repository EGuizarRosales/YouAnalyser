ya_example <- function(path = NULL) {
  if (is.null(path)) {
    dir(system.file("extdata", package = "YouAnalyser"))
  } else {
    system.file("extdata", path, package = "YouAnalyser", mustWork = TRUE)
  }
}

ya_format_numeric <- function(x, digits = 2) {
  format(round(x, digits), nsmall = digits)
}

ya_get_predictor_labels <- function(model) {
  insight::get_predictors(model) |>
    sjlabelled::get_label() |>
    tibble::enframe(name = "predictor", value = "label") |>
    dplyr::mutate(label_withPred = paste0(predictor, ": ", label))
}

#' Choose a folder interactively and build a file path in it
#'
#' @description
#' Opens a dialog to choose an existing folder and returns the path of a
#' (new) file with the name `file_name` in that folder. Use it to choose
#' interactively where an output is saved, e.g. with [ya_save_plot()],
#' [kda_save_data_for_chart()] or [psm_save_data_for_chart()].
#'
#' @details
#' The folder is chosen with [tcltk::tk_choose.dir()], which needs an
#' interactive session with Tcl/Tk (included in the R installers for Windows
#' and macOS). The dialog may open behind other windows. The file itself is
#' neither created nor checked: an existing file of the same name will be
#' overwritten by the function that writes to the path.
#'
#' The path of the folder is normalized with [base::normalizePath()], with
#' forward slashes as separators (also on Windows).
#'
#' @param file_name A single string: the name of the file (including its
#'   extension, e.g. `"my_plot.jpeg"`), appended to the chosen folder.
#'
#' @returns A single string: the full path of the file, i.e. the chosen folder
#'   and `file_name`. An error is thrown if the dialog is cancelled.
#'
#' @family utilities
#' @export
#' @examplesIf interactive()
#' file_path <- ya_choose_file_path("my_plot.jpeg")
#' file_path
#'
#' p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
#'   ggplot2::geom_point()
#' ya_save_plot(p, file_path)
ya_choose_file_path <- function(file_name) {
  # Get directory path
  dir_path <- tcltk::tk_choose.dir()

  # Check if directory selection was cancelled or failed
  if (is.na(dir_path) || is.null(dir_path)) {
    stop("Directory selection was cancelled or failed.", call. = FALSE)
  }

  # Normalize path and combine with filename
  file.path(
    normalizePath(dir_path, winslash = "/", mustWork = TRUE),
    file_name
  )
}

#' Choose a file interactively and return its path
#'
#' @description
#' Opens a dialog to choose an existing file and returns its full path. Use
#' it to choose interactively which file is read, e.g. an SPSS data file with
#' `haven::read_sav(ya_choose_file(), user_na = TRUE)`.
#'
#' @details
#' The file is chosen with [tcltk::tk_choose.files()], which needs an
#' interactive session with Tcl/Tk (included in the R installers for Windows
#' and macOS). The dialog may open behind other windows. Choose a single
#' file.
#'
#' The path is normalized with [base::normalizePath()], with forward slashes
#' as separators (also on Windows), so it can be pasted into a script. To
#' make the analysis reproducible, copy the printed path into the script
#' instead of calling `ya_choose_file()` each time.
#'
#' @returns A single string: the full path of the chosen file. An error is
#'   thrown if the dialog is cancelled.
#'
#' @family utilities
#' @export
#' @examplesIf interactive()
#' file_path <- ya_choose_file()
#' file_path
#'
#' # E.g. read the chosen SPSS file, keeping user-defined missing values
#' data <- haven::read_sav(file_path, user_na = TRUE)
ya_choose_file <- function() {
  file_path <- tcltk::tk_choose.files()
  if (is.na(file_path) || is.null(file_path)) {
    stop("File selection was cancelled or failed.", call. = FALSE)
  }
  normalizePath(file_path, winslash = "/", mustWork = TRUE)
}

#' Set up a standardized folder structure for a project
#'
#' @description Set up a standardized folder structure for a project, including subfolders for input data, scripts, and output. Optionally, copy a template script into the scripts folder and create an R project file in the main folder. The function provides informative messages about the created folder structure and any actions taken.
#'
#' @details
#' The following folders are created in `base_path` (existing folders and
#' files are kept):
#'
#' ```
#' <folder_name>/
#' +-- 01_input/
#' |   +-- data/
#' |       +-- raw/         original data, e.g. the .sav file from the field
#' |       +-- processed/   cleaned and recoded data
#' +-- 02_scripts/          R scripts (and the template, if chosen)
#' +-- 03_output/
#'     +-- data/            exported data, e.g. for PowerPoint charts
#'     +-- plots/           saved plots, e.g. with ya_save_plot()
#'     +-- reports/         reports and presentations
#' ```
#'
#' The template script is copied into `02_scripts` as `<template>.R` (e.g.
#' `kda.R`); copying fails if a file of the same name already exists. The
#' script contains the complete analysis workflow with placeholders to adapt
#' (e.g. the data file and the variable names).
#'
#' With `make_rproj = TRUE`, the main folder is set up as an R project with
#' [usethis::create_project()] (packages usethis and rstudioapi required). In
#' an interactive session, the new project is then opened (in RStudio in a
#' new session).
#'
#' @param base_path A single string specifying the base directory where the
#'   folder structure should be created. Defaults to a folder chosen in a
#'   dialog ([tcltk::tk_choose.dir()]).
#' @param folder_name A single string specifying the name of the main folder to be created within the base directory. This folder will contain the standardized subfolder structure for organizing project files.
#' @param template Optional. A single string specifying the template script to be copied into the scripts folder (`02_scripts`). The templates are R scripts in the "templates" directory of the YouAnalyser package:
#'   * `"kda"`: Key Driver Analysis, see `vignette("kda", package = "YouAnalyser")`.
#'   * `"seg"`: Segmentation (cluster analysis) with hierarchical k-means, from the data preparation to the validation, interpretation and export of the segments and the assignment of new respondents, see `vignette("seg", package = "YouAnalyser")`.
#'
#'   Defaults to `NULL` (no template).
#' @param make_rproj Optional. A logical value indicating whether to create an R project file in the main folder. Defaults to FALSE.
#'
#' @returns NULL, invisibly. The function creates a standardized folder structure for a project at the specified location and optionally copies a template script and creates an R project file. Informative messages about the created folder structure are printed to the console.
#'
#' @family utilities
#' @examples
#' # Folder structure in a temporary directory
#' ya_setup_folder_structure("my_kda", base_path = tempdir(), template = "kda")
#'
#' unlink(file.path(tempdir(), "my_kda"), recursive = TRUE)
#'
#' @examplesIf interactive()
#' # Segmentation project in a folder chosen in a dialog
#' ya_setup_folder_structure("my_segmentation", template = "seg")
#'
#' @export
ya_setup_folder_structure <- function(
  folder_name,
  base_path = tcltk::tk_choose.dir(),
  template = NULL,
  make_rproj = FALSE
) {
  if (!is.null(template)) {
    available <- fs::path_ext_remove(fs::path_file(
      fs::dir_ls(system.file("templates", package = "YouAnalyser"), glob = "*.R")
    ))
    if (!rlang::is_string(template) || !template %in% available) {
      cli::cli_abort(c(
        "Template {.val {template}} not found in YouAnalyser package.",
        "i" = "Available templates: {.val {available}}."
      ))
    }
  }

  base_path <- fs::path(base_path, folder_name)

  # Data
  fs::dir_create(
    fs::path(base_path, "01_input", "data", "raw"),
    recurse = TRUE
  )
  fs::dir_create(
    fs::path(base_path, "01_input", "data", "processed"),
    recurse = TRUE
  )
  # Scripts
  fs::dir_create(fs::path(base_path, "02_scripts"), recurse = TRUE)

  if (!is.null(template)) {
    template <- paste0(template, ".R")
    template_path <- system.file("templates", template, package = "YouAnalyser")
    if (template_path == "") {
      cli::cli_abort(
        "Template {.val {template}} not found in YouAnalyser package."
      )
    }
    fs::file_copy(
      path = template_path,
      new_path = fs::path(base_path, "02_scripts", template)
    )
  }

  # Output
  fs::dir_create(fs::path(base_path, "03_output", "data"), recurse = TRUE)
  fs::dir_create(fs::path(base_path, "03_output", "plots"), recurse = TRUE)
  fs::dir_create(fs::path(base_path, "03_output", "reports"), recurse = TRUE)

  # Make the projet an R project
  if (make_rproj) {
    rlang::check_installed(
      c("usethis", "rstudioapi"),
      reason = "to set up the folder as an R project (`make_rproj = TRUE`)."
    )
    usethis::create_project(
      path = base_path,
      rstudio = rstudioapi::isAvailable(),
      open = rlang::is_interactive()
    )
  }

  # Feedback to user
  cli::cli_inform(
    c(
      "v" = "Folder structure created:",
      "i" = "Folder tree:"
    )
  )
  fs::dir_tree(base_path)

  if (!is.null(template)) {
    cli::cli_inform(
      c(
        "i" = "Open the {.val {template}} template to get started: {.path {fs::path(base_path, '02_scripts', template)}}"
      )
    )
  }
}

#' Save a plot (or a list of plots) to JPEG
#'
#' @description
#' Saves a plot object as a JPEG file to the specified file path, or a named
#' list of plots (e.g. the `plots` element returned by [kda_regression()]) as
#' one JPEG file per plot to the specified folder.
#' The function ensures that the directory exists (creating it if necessary)
#' and provides options for customizing the plot dimensions, resolution,
#' and whether to use the showtext package for rendering unicode characters.
#' Informative messages about the saved plot(s) are printed if `verbose`
#' is `TRUE`.
#'
#' @details
#' **A single plot** (e.g. a ggplot2 or patchwork object, or any object with a
#' `plot()` method) is saved to `file_path`, which must end with `.jpeg`.
#'
#' **A list of plots** is any plain (unclassed) list. It must be named, with
#' unique, non-empty names. Each element is either
#'
#' * a plot, as in the `plots` element of the segmentation functions
#'   (e.g. [seg_cluster()]), or
#' * a list with the plot in its element `p`, as in the `plots` element of
#'   [kda_regression()] and [kda_regression_with_imputation()] (each plot is
#'   stored as `list(d = <plot data>, p = <plot>)`).
#'
#' `file_path` is then the path to the folder where the plots are saved
#' (created if it does not exist), and each plot is saved as
#' `<file_path>/<name>.jpeg`, with `<name>` being its name in the list.
#' Existing files with the same name are overwritten. `width`, `height`,
#' `resolution` and `use_showtext` apply to all plots. Elements that are `NULL`
#' or lists without an element `p` are skipped with a warning. To use other file
#' names, rename the list first, e.g. with [purrr::set_names()].
#'
#' @param plot A plot object, or a named list of plots (see Details).
#' @param file_path A single string. For a single plot, the file path, ending
#'   with `.jpeg`. For a list of plots, the path to the folder where the plots
#'   are saved.
#' @param width Optional. A numeric value for plot width in centimeters. Defaults to 30 cm.
#' @param height Optional. A numeric value for plot height in centimeters. Defaults to 15 cm.
#' @param resolution Optional. A numeric value for resolution in DPI. Defaults to 300 dpi.
#' @param use_showtext Optional. A logical indicating whether to use showtext for unicode rendering. Defaults to FALSE.
#' @param verbose Optional. A logical indicating whether to print informative messages about the saved plot(s). Defaults to TRUE.
#'
#' @returns
#' For a single plot, `NULL`, invisibly. For a list of plots, the paths of the
#' saved files, invisibly (a named character vector, named by the plot names).
#' The plot(s) are saved as JPEG files. If the directory does not exist, it is
#' created.
#'
#' @examples
#' p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
#'   ggplot2::geom_point()
#'
#' # A single plot
#' ya_save_plot(p, file.path(tempdir(), "scatter.jpeg"), width = 15, height = 10)
#'
#' # A named list of plots: one file per plot in the folder
#' h <- ggplot2::ggplot(mtcars, ggplot2::aes(mpg)) +
#'   ggplot2::geom_histogram(bins = 10)
#' plots <- list(scatter = p, histogram = h)
#' ya_save_plot(plots, file.path(tempdir(), "my_plots"), width = 15, height = 10)
#'
#' \donttest{
#' # All plots of a key driver analysis
#' kda <- kda_regression(
#'   data = bkw_processed,
#'   outcome = "F600",
#'   predictors = paste0("F800_", 1:5),
#'   importance_method = "jrw"
#' )
#' ya_save_plot(kda$plots, file.path(tempdir(), "kda_plots"), width = 30, height = 20)
#' }
#'
#' @family utilities
#' @export
ya_save_plot <- function(
  plot,
  file_path,
  width = 30,
  height = 15,
  resolution = 300,
  use_showtext = FALSE,
  verbose = TRUE
) {
  if (!rlang::is_string(file_path)) {
    cli::cli_abort("{.arg file_path} must be a single string.")
  }

  if (identical(class(plot), "list")) {
    return(
      ya_save_plot_list(
        plots = plot,
        dir_path = file_path,
        width = width,
        height = height,
        resolution = resolution,
        use_showtext = use_showtext,
        verbose = verbose
      )
    )
  }

  if (!grepl("\\.jpeg$", file_path, ignore.case = TRUE)) {
    cli::cli_abort("{.arg file_path} must end with {.val .jpeg}.")
  }

  # Ensure the directory exists
  dir_path <- fs::path_dir(file_path)
  if (!fs::dir_exists(dir_path)) {
    fs::dir_create(dir_path, recurse = TRUE)
  }

  # Use package showtext to correctly render unicode like arrows
  if (use_showtext) {
    showtext::showtext_opts(dpi = 600)
    showtext::showtext_auto(TRUE)
  }

  # Save the plot
  grDevices::jpeg(
    filename = file_path,
    width = width,
    height = height,
    units = "cm",
    res = resolution
  )
  plot(plot)
  invisible(grDevices::dev.off())

  if (verbose) {
    cli::cli_inform(
      c(
        "v" = "Plot saved to {.path {fs::path_norm(file_path)}}",
        "i" = "Dimensions: {width} cm \u00d7 {height} cm at {resolution} dpi"
      )
    )
  }

  if (use_showtext) {
    showtext::showtext_auto(FALSE)
  }
}

# Save a named list of plots (or of lists with the plot in `p`) to a folder,
# one JPEG file per plot. Called by ya_save_plot().
ya_save_plot_list <- function(
  plots,
  dir_path,
  width,
  height,
  resolution,
  use_showtext,
  verbose,
  call = rlang::caller_env()
) {
  if (length(plots) == 0L) {
    cli::cli_abort("{.arg plot} is an empty list.", call = call)
  }

  if (grepl("\\.jpe?g$", dir_path, ignore.case = TRUE)) {
    cli::cli_abort(
      c(
        "{.arg file_path} must be a folder when {.arg plot} is a list of plots.",
        "x" = "{.path {dir_path}} looks like a file path.",
        "i" = "Each plot is saved as {.file <file_path>/<name>.jpeg}."
      ),
      call = call
    )
  }

  plot_names <- names(plots)
  if (is.null(plot_names) || any(is.na(plot_names) | plot_names == "")) {
    cli::cli_abort(
      c(
        "All elements of {.arg plot} must be named.",
        "i" = "The names are used as file names, e.g. {.code purrr::set_names(plots, c(\"a\", \"b\"))}."
      ),
      call = call
    )
  }
  if (anyDuplicated(plot_names) > 0L) {
    cli::cli_abort(
      "The names of {.arg plot} must be unique. Duplicated: {.val {unique(plot_names[duplicated(plot_names)])}}.",
      call = call
    )
  }

  # Extract the plot from each element: the element itself, or its `p`
  plots <- purrr::map(plots, \(x) {
    if (identical(class(x), "list")) x[["p"]] else x
  })
  skipped <- purrr::map_lgl(plots, is.null)
  if (any(skipped)) {
    cli::cli_warn(
      c(
        "Skipped {sum(skipped)} element{?s} without a plot: {.val {plot_names[skipped]}}.",
        "i" = "Each element must be a plot or a list with the plot in element {.code p}."
      )
    )
    plots <- plots[!skipped]
  }
  if (length(plots) == 0L) {
    cli::cli_abort("{.arg plot} contains no plots.", call = call)
  }

  file_paths <- fs::path(dir_path, names(plots), ext = "jpeg")

  purrr::walk2(plots, file_paths, \(p, path) {
    ya_save_plot(
      plot = p,
      file_path = path,
      width = width,
      height = height,
      resolution = resolution,
      use_showtext = use_showtext,
      verbose = FALSE
    )
  })

  if (verbose) {
    cli::cli_inform(
      c(
        "v" = "{length(file_paths)} plot{?s} saved to {.path {fs::path_norm(dir_path)}}",
        "i" = "Files: {.file {fs::path_file(file_paths)}}",
        "i" = "Dimensions: {width} cm \u00d7 {height} cm at {resolution} dpi"
      )
    )
  }

  invisible(rlang::set_names(as.character(file_paths), names(plots)))
}

# Re-exports -------------------------------------------------------------------

#' @importFrom parameters model_parameters
#' @export
parameters::model_parameters

#' @importFrom datawizard data_codebook
#' @export
datawizard::data_codebook

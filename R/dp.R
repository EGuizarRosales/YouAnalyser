#' Inspect the codebook of a labelled data frame
#'
#' @description
#' Prints a compact codebook of a (labelled) data frame to the console: for
#' each variable its name, variable label, type, number of missing values,
#' and the frequency of each value together with its value label. Use it
#' right after importing a dataset, to see what the variables measure and
#' which codes they use (e.g. 977 = "keine Angabe"), and after every
#' processing step (e.g. [dp_recode_missing()], [dp_convert_to_labelled()],
#' [dp_label_automatically()]) to check that it worked as expected.
#'
#' @details
#' The function is a thin wrapper around [datawizard::data_codebook()] with
#' defaults that suit survey data with long variable labels: labels are
#' wrapped after 15 characters and up to 30 distinct values are shown per
#' variable.
#'
#' Note that the codebook counts the *observed* values of a variable. User-
#' defined missing values (e.g. 99 = "weiss nicht") are therefore listed as
#' regular values until they are recoded to `NA` with [dp_recode_missing()].
#' Values that occur in the data but have no value label are shown without a
#' label, and value labels that never occur are not shown.
#'
#' @param data A data frame, typically a labelled data frame as read from an
#'   SPSS file with `haven::read_sav(path, user_na = TRUE)`. Unlabelled data
#'   frames work as well (the label columns are then empty).
#' @param variable_label_width,value_label_width A single integer: the number
#'   of characters after which variable labels and value labels are wrapped.
#' @param max_values A single integer: the maximum number of distinct values
#'   shown per variable. Variables with more values (e.g. ids or open
#'   numeric answers) are truncated.
#' @param ... Further arguments passed to [datawizard::data_codebook()], e.g.
#'   `select` to show only some variables or `range_at` to summarize numeric
#'   variables with many values as a range.
#'
#' @returns A `data_codebook` data frame, which prints as the codebook.
#'   Called mainly for the printed output.
#'
#' @seealso `vignette("dp")` for the complete data processing workflow.
#' @family data processing
#' @export
#' @examples
#' # Three income and asset questions; note the codes 777 and 977
#' # ("keine Angabe") at the end of the value labels
#' dp_inspect_codebook(deka_sample)
#'
#' # Wider labels and only some variables
#' dp_inspect_codebook(
#'   bkw_processed[c("F600", "F800_1")],
#'   variable_label_width = 40,
#'   value_label_width = 30
#' )
#'
#' # Unlabelled data: the label columns are empty
#' dp_inspect_codebook(bkw_unlabelled[c("F600", "F800_1")])
dp_inspect_codebook <- function(
  data,
  variable_label_width = 15,
  value_label_width = 15,
  max_values = 30,
  ...
) {
  if (!is.data.frame(data)) {
    cli::cli_abort("{.arg data} must be a data frame.")
  }
  datawizard::data_codebook(
    data,
    variable_label_width = variable_label_width,
    value_label_width = value_label_width,
    max_values = max_values,
    ...
  )
}

#' Copy the codebook template
#'
#' @description
#' Copies an Excel codebook template to `file_path`. Fill in the template
#' with the variable labels and value labels of an unlabelled dataset (e.g.
#' read from a `.csv` or `.xlsx` file), read it back into R and pass it to
#' [dp_convert_to_labelled()] to turn the data into a labelled data frame.
#'
#' @details
#' The template is the codebook of the example data [bkw_unlabelled] (the
#' same as [bkw_labels], shipped as
#' `system.file("extdata", "bkw_labels.xlsx", package = "YouAnalyser")`), so it
#' shows how a filled-in codebook looks. It is in *long* format with one row
#' per value and the four columns
#'
#' * `variable`: the name of the variable, exactly as in the data,
#' * `variable_label`: the variable label (e.g. the question text), repeated
#'   in every row of the variable,
#' * `value`: a value (code) of the variable, e.g. `1`,
#' * `value_label`: the label of this value, e.g. `"1 - Überhaupt nicht
#'   attraktiv"`.
#'
#' Keep the first row (the column names) unchanged and replace the example
#' rows with those of your data. An existing file at `file_path` is
#' overwritten.
#'
#' @param file_path A single string: the path of the Excel file (`.xlsx`) to
#'   create, e.g. chosen with [ya_choose_file_path()]. The directory is
#'   created if it does not exist.
#'
#' @returns The path of the copied template (`file_path`), invisibly. Called
#'   for its side effect of copying the template.
#'
#' @seealso `vignette("dp")` for the complete data processing workflow.
#' @family data processing
#' @export
#' @examples
#' file_xlsx <- file.path(tempdir(), "dp_example", "my_codebook.xlsx")
#' dp_copy_codebook_template(file_xlsx)
#'
#' # The template is the codebook of `bkw_unlabelled`
#' codebook <- openxlsx::read.xlsx(file_xlsx)
#' head(codebook, 8)
#'
#' unlink(file.path(tempdir(), "dp_example"), recursive = TRUE)
dp_copy_codebook_template <- function(file_path) {
  if (!rlang::is_string(file_path)) {
    cli::cli_abort("{.arg file_path} must be a single string.")
  }
  template_path <- ya_example("bkw_labels.xlsx")
  fs::dir_create(fs::path_dir(file_path))
  fs::file_copy(template_path, file_path, overwrite = TRUE)
  cli::cli_inform(
    c(
      "v" = "Codebook template copied to {.path {fs::path_norm(file_path)}}"
    )
  )
  invisible(file_path)
}

#' Convert a data frame to a labelled data frame using a codebook
#'
#' @description
#' Adds variable labels and value labels from a codebook to an unlabelled
#' data frame, e.g. one read from a `.csv` or `.xlsx` file. The result is a
#' labelled data frame, as if the data had been read from an SPSS file with
#' [haven::read_sav()], and can be used with all functions of YouAnalyser
#' and saved as `.sav` file with [haven::write_sav()].
#'
#' @details
#' The codebook is in *long* format with one row per value (see
#' [dp_copy_codebook_template()] for a template). For every variable listed
#' in the codebook, the function
#'
#' 1. collects the value labels from the columns `value` and `value_label`,
#' 2. converts the variable with [haven::labelled()], using these value
#'    labels and the `variable_label` as variable label.
#'
#' Variables of `data` that are not listed in the codebook are left
#' unchanged. Values that occur in the data but are not listed in the
#' codebook remain valid values without a label (check with
#' [dp_inspect_codebook()]).
#'
#' The column `value` must have the same type as the variables in `data`
#' (numeric codes for numeric variables, which is the usual case), and the
#' `variable_label` must be identical in all rows of a variable.
#'
#' @param data A data frame to be labelled, e.g. read with
#'   [openxlsx::read.xlsx()] or [utils::read.csv()].
#' @param codebook A data frame with the columns `variable`,
#'   `variable_label`, `value` and `value_label`, in long format (one row per
#'   value). All variables in `codebook$variable` must exist in `data`.
#'
#' @returns `data` as a tibble, in which all variables listed in `codebook`
#'   are `haven_labelled` vectors with a variable label (attribute `label`)
#'   and value labels (attribute `labels`).
#'
#' @seealso [dp_label_automatically()] to label data without a codebook,
#'   `vignette("dp")` for the complete data processing workflow.
#' @family data processing
#' @export
#' @examples
#' # `bkw_unlabelled` has no variable labels or value labels
#' head(bkw_unlabelled, 3)
#'
#' # `bkw_labels` is its codebook, in long format: one row per value
#' head(bkw_labels, 8)
#'
#' # Convert the unlabelled data using the codebook
#' bkw_labelled <- dp_convert_to_labelled(bkw_unlabelled, bkw_labels)
#' dp_inspect_codebook(bkw_labelled[c("F600", "F800_1")])
#'
#' # The same with the data and the codebook read from .csv files
#' path_data <- system.file("extdata", "bkw_unlabelled.csv", package = "YouAnalyser")
#' path_codebook <- system.file("extdata", "bkw_labels.csv", package = "YouAnalyser")
#' data_csv <- utils::read.csv(path_data)
#' codebook_csv <- utils::read.csv(path_codebook)
#' bkw_labelled_csv <- dp_convert_to_labelled(data_csv, codebook_csv)
#' sjlabelled::get_label(bkw_labelled_csv$F600)
#'
#' # Save the labelled data as .sav file to keep the labels
#' file_sav <- file.path(tempdir(), "bkw_labelled.sav")
#' haven::write_sav(bkw_labelled, file_sav)
#' unlink(file_sav)
dp_convert_to_labelled <- function(data, codebook) {
  if (!is.data.frame(data)) {
    cli::cli_abort("{.arg data} must be a data frame.")
  }
  if (!is.data.frame(codebook)) {
    cli::cli_abort("{.arg codebook} must be a data frame.")
  }
  required_cols <- c("variable", "variable_label", "value", "value_label")
  missing_cols <- setdiff(required_cols, names(codebook))
  if (length(missing_cols) > 0) {
    cli::cli_abort(c(
      "{.arg codebook} is missing required columns.",
      "x" = "Missing: {.val {missing_cols}}",
      "i" = "Required columns are: {.val {required_cols}}"
    ))
  }
  missing_vars <- setdiff(unique(codebook$variable), names(data))
  if (length(missing_vars) > 0) {
    cli::cli_abort(c(
      "All variables of {.arg codebook} must exist in {.arg data}.",
      "x" = "Not found in {.arg data}: {.val {missing_vars}}"
    ))
  }

  # Create codebook cb with a list column "haven_labels" used later for labelling
  cb <- codebook |>
    tidyr::nest(.by = c(variable, variable_label), .key = "haven_labels") |>
    dplyr::mutate(
      haven_labels = purrr::map(
        haven_labels,
        \(x) stats::setNames(x$value, x$value_label)
      )
    )

  # Add variable labels and value labels to the data using the codebook
  data_labelled <- data |>
    tibble::as_tibble() |>
    dplyr::mutate(dplyr::across(
      .cols = dplyr::all_of(unique(cb$variable)),
      .fns = \(x) {
        var_name <- dplyr::cur_column()
        labels <- cb$haven_labels[[match(var_name, cb$variable)]]
        haven::labelled(
          x,
          labels = labels,
          label = cb$variable_label[match(var_name, cb$variable)]
        )
      }
    ))

  return(data_labelled)
}

#' Automatically label a data frame
#'
#' @description
#' Fills in missing variable labels and value labels, so that a data frame
#' can be used with functions that expect fully labelled data (e.g.
#' [kda_interactive_workflow()]). Variables without a variable label get
#' their name as label. Variables without value labels get labels for their
#' minimum and maximum value, taken from the data or from
#' `theoretical_min_max_values`.
#'
#' @details
#' Use this function only if no codebook is available: the labels it creates
#' are placeholders, not a description of the data. Prefer
#' [dp_convert_to_labelled()] with a codebook whenever possible.
#'
#' Value labels are created for the endpoints of the scale only (e.g. `1`
#' and `7`), with the values themselves as labels. By default, the endpoints
#' are the observed minimum and maximum, which can be wrong: if nobody chose
#' the lowest category of a 1-7 scale, the scale is labelled as 2-7. Supply
#' the theoretical endpoints with `theoretical_min_max_values` to avoid this.
#'
#' Variables that already have a variable label or value labels keep them.
#' The function warns which variables were labelled automatically, so that
#' the result can be checked with [dp_inspect_codebook()].
#'
#' @param data A data frame, labelled or unlabelled, with numeric or
#'   character variables.
#' @param theoretical_min_max_values An optional data frame with the columns
#'   `variable`, `min` and `max`, giving the theoretical endpoints of the
#'   scale of some or all variables (e.g. `1` and `7` for a 7-point scale).
#'   For the variables listed, these values are used instead of the observed
#'   minimum and maximum.
#'
#' @returns `data`, in which every variable has a variable label (attribute
#'   `label`) and value labels (attribute `labels`). Variables that were
#'   labelled automatically are `haven_labelled` vectors. Warnings list the
#'   variables that were labelled automatically.
#'
#' @seealso `vignette("dp")` for the complete data processing workflow.
#' @family data processing
#' @export
#' @examples
#' # Example data: 20 respondents; remove the variable labels of F800_1 to
#' # F800_5 and the value labels of F800_4 and F800_5
#' bkw_partly_labelled <- bkw_processed |>
#'   dplyr::slice_head(n = 20) |>
#'   dplyr::select(F600, F800_1:F800_5) |>
#'   dplyr::mutate(
#'     dplyr::across(F800_1:F800_5, haven::zap_label),
#'     dplyr::across(F800_4:F800_5, haven::zap_labels)
#'   )
#' dp_inspect_codebook(bkw_partly_labelled)
#'
#' # Fill in the missing labels with the observed min/max values:
#' # nobody chose 1 or 2, so F800_4 is labelled as a 3-7 scale
#' out <- dp_label_automatically(bkw_partly_labelled)
#' sjlabelled::get_labels(out$F800_4, values = "as.name")
#'
#' # Better: supply the theoretical min/max of the 1-7 scale
#' theoretical_min_max <- data.frame(
#'   variable = c("F800_4", "F800_5"),
#'   min = 1,
#'   max = 7
#' )
#' out <- dp_label_automatically(bkw_partly_labelled, theoretical_min_max)
#' sjlabelled::get_labels(out$F800_4, values = "as.name")
dp_label_automatically <- function(data, theoretical_min_max_values = NULL) {
  if (!is.data.frame(data)) {
    cli::cli_abort("{.arg data} must be a data frame.")
  }

  if (!is.null(theoretical_min_max_values)) {
    if (!is.data.frame(theoretical_min_max_values)) {
      cli::cli_abort("{.arg theoretical_min_max_values} must be a data frame.")
    }

    required_cols <- c("variable", "min", "max")
    missing_cols <- setdiff(required_cols, names(theoretical_min_max_values))

    if (length(missing_cols) > 0) {
      cli::cli_abort(c(
        "{.arg theoretical_min_max_values} is missing required columns.",
        "x" = "Missing: {.val {missing_cols}}",
        "i" = "Required columns are: {.val {required_cols}}"
      ))
    }
  }

  missing_label_vars <- character()
  missing_labels_vars <- character()

  for (nm in names(data)) {
    x <- data[[nm]]

    lbl <- attr(x, "label", exact = TRUE)
    lbls <- attr(x, "labels", exact = TRUE)

    if (
      is.null(lbl) || length(lbl) != 1 || !nzchar(trimws(as.character(lbl)))
    ) {
      lbl <- nm
      missing_label_vars <- c(missing_label_vars, nm)
    }

    if (is.null(lbls) || length(lbls) == 0) {
      use_theoretical <- !is.null(theoretical_min_max_values) &&
        nm %in% theoretical_min_max_values$variable

      if (use_theoretical) {
        row_idx <- match(nm, theoretical_min_max_values$variable)
        min_val <- theoretical_min_max_values$min[[row_idx]]
        max_val <- theoretical_min_max_values$max[[row_idx]]
        label_values <- c(min_val, max_val)

        if (is.factor(x)) {
          label_values <- as.character(label_values)
          lbls <- stats::setNames(label_values, label_values)
        } else {
          lbls <- stats::setNames(label_values, as.character(label_values))
        }
      } else {
        x_non_na <- x[!is.na(x)]

        if (length(x_non_na) > 0) {
          if (is.factor(x_non_na)) {
            vals <- as.character(x_non_na)
            min_val <- min(vals)
            max_val <- max(vals)
            label_values <- c(min_val, max_val)
            lbls <- stats::setNames(label_values, label_values)
          } else {
            min_val <- min(x_non_na)
            max_val <- max(x_non_na)
            label_values <- c(min_val, max_val)
            lbls <- stats::setNames(label_values, as.character(label_values))
          }
        } else {
          lbls <- stats::setNames(c(NA, NA), c("NA", "NA"))
        }
      }

      missing_labels_vars <- c(missing_labels_vars, nm)
    }

    if (nm %in% missing_label_vars || nm %in% missing_labels_vars) {
      x <- haven::labelled(x = x, labels = lbls, label = lbl)
    }

    data[[nm]] <- x
  }

  if (length(missing_label_vars) > 0) {
    cli::cli_warn(c(
      "Missing variable {.field label} detected.",
      "!" = "Replaced with variable name for: {.val {missing_label_vars}}."
    ))
  }

  if (length(missing_labels_vars) > 0) {
    replacement_source <- if (is.null(theoretical_min_max_values)) {
      "observed"
    } else {
      "user-supplied"
    }

    cli::cli_warn(c(
      "Missing value {.field labels} detected.",
      "!" = "Replaced with {replacement_source} min/max values for: {.val {missing_labels_vars}}."
    ))
  }

  data
}

#' Recode user-defined missing values to NA
#'
#' @description
#' Survey data often codes non-substantive answers such as "weiss nicht" or
#' "keine Angabe" with special values (e.g. 99, 777, 977). These
#' *user-defined missing values* must be recoded to `NA` before an analysis,
#' otherwise they are treated as valid answers and distort means,
#' correlations and models. `dp_recode_missing()` recodes the given values to
#' `NA` in all variables of `data` and removes their value labels.
#'
#' Called without `missing_values`, the function recodes nothing, but stops
#' with a list of suspicious values per variable and a suggestion for
#' `missing_values`.
#'
#' @details
#' **Detection of suspicious values.** With `missing_values = NULL`, the
#' value labels of every variable are scanned for values `<= 0` or `>= 99`,
#' the usual ranges of missing codes. Only *labelled* values are considered.
#' The rule is a heuristic and has to be checked against the codebook
#' ([dp_inspect_codebook()]): it misses missing codes within the range of the
#' scale (e.g. 14 = "habe kein persönliches Einkommen" in
#' `deka_sample$q118`), and it flags valid values such as 0 = "No" in 0/1
#' variables or 0 = "0 Kinder".
#'
#' **Recoding.** All values of `data` that are in `missing_values` are set to
#' `NA`, in *every* variable, and their value labels are removed. If a
#' variable has user-defined missing values in the SPSS sense (class
#' `haven_labelled_spss`, read with `haven::read_sav(path, user_na = TRUE)`),
#' the recoded values are also removed from its `na_values` attribute.
#'
#' **Codes that are missing in only some variables.** The same code can mean
#' "missing" in one variable and be a valid answer in another. In
#' [deka_sample], for example, 14 means "habe kein persönliches Einkommen"
#' (no personal income) in `q118`, but "500.000 bis unter 1 Mio. Euro" in
#' `q120`. Recoding 14 in the whole data frame would delete valid answers of
#' `q120`. In this case, apply the function only to the variables concerned,
#' i.e. to a subset of the data frame, and assign the result back:
#'
#' ```r
#' data[c("q118")] <- dp_recode_missing(data[c("q118")], missing_values = 14)
#' ```
#'
#' or, with dplyr, `dplyr::mutate(data, dp_recode_missing(dplyr::pick(q118),
#' missing_values = 14))`. See the examples.
#'
#' @param data A data frame, typically a labelled data frame as read from an
#'   SPSS file with `haven::read_sav(path, user_na = TRUE)`.
#' @param missing_values A numeric vector of the values to recode to `NA`,
#'   e.g. `c(777, 977)`. If `NULL` (default), nothing is recoded: the
#'   function stops with an error that lists suspicious values (see
#'   Details).
#'
#' @returns `data`, with all values in `missing_values` recoded to `NA` and
#'   their value labels removed. All other values and labels are unchanged.
#'   A message confirms the recoding. With `missing_values = NULL`, an error
#'   listing the suspicious values.
#'
#' @seealso [dp_inspect_codebook()] to find the missing codes and to check
#'   the result, [tidyr::drop_na()] to remove respondents with missing
#'   values, [kda_regression_with_imputation()] to impute them instead,
#'   `vignette("dp")` for the complete data processing workflow.
#' @family data processing
#' @export
#' @examples
#' # 1. Find the missing codes: 977 and 777 = "keine Angabe"
#' dp_inspect_codebook(deka_sample)
#'
#' # Without `missing_values`, the function lists suspicious values
#' try(dp_recode_missing(deka_sample))
#'
#' # 2. Recode codes that mean "missing" in all variables
#' deka_recoded <- dp_recode_missing(deka_sample, missing_values = c(777, 977))
#' dp_inspect_codebook(deka_recoded)
#'
#' # 3. Recode a code that means "missing" in one variable only: in q118,
#' # 14 = "habe kein persönliches Einkommen" is not an income category,
#' # but in q120, 14 = "500.000 bis unter 1 Mio. Euro" is a valid answer.
#' # Recode 14 in a subset of the data frame (here only q118):
#' deka_recoded["q118"] <- dp_recode_missing(
#'   deka_recoded["q118"],
#'   missing_values = 14
#' )
#' table(deka_recoded$q118, useNA = "ifany") # 14 is now NA
#' table(deka_recoded$q120, useNA = "ifany") # 14 is unchanged
#'
#' # The same with dplyr
#' deka_recoded <- deka_sample |>
#'   dp_recode_missing(missing_values = c(777, 977)) |>
#'   dplyr::mutate(dp_recode_missing(dplyr::pick(q118), missing_values = 14))
#'
#' # Do NOT recode 14 in the whole data frame: this also deletes the valid
#' # answers "500.000 bis unter 1 Mio. Euro" of q120
#' wrong <- dp_recode_missing(deka_sample, missing_values = c(14, 777, 977))
#' sum(deka_sample$q120 == 14) # valid answers before
#' sum(wrong$q120 == 14, na.rm = TRUE) # lost
#'
#' # 4. Remove respondents with missing values (if appropriate)
#' deka_complete <- tidyr::drop_na(deka_recoded)
#' nrow(deka_complete)
dp_recode_missing <- function(data, missing_values = NULL) {
  if (!is.data.frame(data)) {
    cli::cli_abort("{.arg data} must be a data frame.")
  }
  if (is.null(missing_values)) {
    suspicious_tbl <- purrr::imap_dfr(data, \(x, nm) {
      vals <- sjlabelled::get_values(x)
      vals <- unique(vals[!is.na(vals)])

      vals_num <- suppressWarnings(as.numeric(vals))
      suspicious_idx <- !is.na(vals_num) & (vals_num >= 99 | vals_num <= 0)

      if (!any(suspicious_idx)) {
        return(tibble::tibble())
      }

      tibble::tibble(
        variable = nm,
        suspicious_value = vals_num[suspicious_idx]
      )
    })

    if (nrow(suspicious_tbl) == 0) {
      cli::cli_abort(c(
        "x" = "Missing values not provided.",
        "i" = "No suspicious values were detected across variables using the rule {.code <= 0 | >= 99}."
      ))
    }

    suspicious_lines <- suspicious_tbl |>
      dplyr::summarise(
        values = paste(sort(unique(suspicious_value)), collapse = ", "),
        .by = variable
      ) |>
      dplyr::mutate(
        line = paste0("{.var ", variable, "}: {.val ", values, "}")
      ) |>
      dplyr::pull(line)

    missing_values_code <- suspicious_tbl |>
      dplyr::pull(suspicious_value) |>
      unique() |>
      sort() |>
      paste(collapse = ", ")

    cli::cli_abort(c(
      "x" = "Missing values not provided.",
      "i" = "Suspicious values were detected in the following variables:",
      stats::setNames(suspicious_lines, rep("i", length(suspicious_lines))),
      "i" = "Consider setting {.arg missing_values}: {.code missing_values = c({missing_values_code})}"
    ))
  } else {
    out <- data |>
      dplyr::mutate(
        dplyr::across(
          dplyr::everything(),
          \(x) {
            # recode user-defined missing values to NA
            x[x %in% missing_values] <- NA

            # drop value labels for those missing values (if present)
            lbl <- attr(x, "labels", exact = TRUE)
            if (!is.null(lbl)) {
              attr(x, "labels") <- lbl[!unname(lbl) %in% missing_values]
            }

            # drop them from the SPSS user-defined missing values (if present)
            na_vals <- attr(x, "na_values", exact = TRUE)
            if (!is.null(na_vals)) {
              na_vals <- na_vals[!na_vals %in% missing_values]
              attr(x, "na_values") <- if (length(na_vals) > 0) na_vals else NULL
            }

            x
          }
        )
      )

    cli::cli_bullets(c(
      "v" = "User-defined missing values recoded to NA for values: {.val {missing_values}}.",
      "i" = "Check the result with {.fn dp_inspect_codebook}: the recoded values are counted as missings and their labels are removed.",
      "i" = "To remove respondents with missing values, use {.fn tidyr::drop_na}."
    ))
    return(out)
  }
}

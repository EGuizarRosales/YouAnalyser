#' Check whether all variables are haven-labelled and include variable/value labels
#'
#' @param data A data frame.
#'
#' @returns A single logical value: `TRUE` if all variables are haven-labelled and
#' have both a variable label and value labels, otherwise `FALSE`.
#' @noRd
kda_data_is_haven_labelled <- function(data) {
  if (!is.data.frame(data)) {
    cli::cli_abort("{.arg data} must be a data frame.")
  }
  checks <- purrr::map_lgl(
    data,
    \(x) {
      haven::is.labelled(x) &&
        !is.null(attr(x, "label")) &&
        !is.null(attr(x, "labels")) &&
        length(attr(x, "labels")) > 0
    }
  )

  all(checks)
}

kda_formula <- function(outcome, predictors) {
  stats::as.formula(
    paste(outcome, "~", paste(predictors, collapse = " + "))
  )
}

kda_model_reg <- function(data, formula_obj) {
  y <- data[[all.vars(formula_obj)[1]]]
  y_non_missing <- y[!is.na(y)]
  is_binary <- length(unique(y_non_missing)) == 2

  # Get the name of the data object from the calling environment
  data_name <- deparse(substitute(data))

  # Create the model with the actual data name
  if (is_binary) {
    eval(
      bquote(
        stats::glm(.(formula_obj), data = .(as.name(data_name)), family = stats::binomial())
      ),
      envir = parent.frame()
    )
  } else {
    eval(
      bquote(
        stats::lm(.(formula_obj), data = .(as.name(data_name)))
      ),
      envir = parent.frame()
    )
  }
}


#' Save the IPMA data into the KDA Excel chart template
#'
#' @description
#' Writes the data of the IPMA scatter plot into a copy of the Excel template
#' that belongs to the KDA PowerPoint template (see
#' [kda_copy_pptx_template()]). The data can then be copied from the Excel
#' file into the chart of the PowerPoint template ("Edit Data" > "Edit Data in
#' Excel"), so that the IPMA plot is charted natively in PowerPoint.
#'
#' @details
#' The columns `predictor_nr`, `label`, `Importance_Ratio` and
#' `Performance_Ratio` are written into `Sheet1` of the template, starting in
#' row 5 (without column names). The template is shipped with the package
#' (`ya_example("kda_template.xlsx")`). An existing file at `file_path` is
#' overwritten.
#'
#' @param ipma_scatterPlot_data A data frame with the data of the IPMA scatter
#'   plot, i.e. the element `d` of the output of [kda_ipma_scatterPlot()]
#'   (`kda_regression(...)$plots$ipma_scatterPlot$d`). It must contain the
#'   columns `predictor_nr`, `label`, `Importance_Ratio` and
#'   `Performance_Ratio`.
#' @param file_path A single string: the path of the Excel file (`.xlsx`) to
#'   create. The directory is created if it does not exist.
#'
#' @returns `NULL`, invisibly. Called for its side effect of writing the Excel
#'   file.
#'
#' @family key driver analysis
#' @export
#' @examples
#' kda <- kda_regression(
#'   bkw_processed,
#'   outcome = "F600",
#'   predictors = c("F800_1", "F800_2", "F800_3", "F800_4", "F800_5")
#' )
#'
#' file_xlsx <- file.path(tempdir(), "kda_report", "ipma_data.xlsx")
#' kda_save_data_for_chart(kda$plots$ipma_scatterPlot$d, file_xlsx)
#'
#' unlink(file.path(tempdir(), "kda_report"), recursive = TRUE)
kda_save_data_for_chart <- function(ipma_scatterPlot_data, file_path) {
  # Select relevant columns for the chart
  data_for_chart <- ipma_scatterPlot_data |>
    dplyr::select(
      predictor_nr,
      label,
      Importance_Ratio,
      Performance_Ratio
    )

  # Read in the xlsx template
  template_wb <- ya_example("kda_template.xlsx") |>
    openxlsx::loadWorkbook()

  # Create the target directory if it does not exist
  fs::dir_create(fs::path_dir(file_path))

  # Write the data to the template
  openxlsx::writeData(
    template_wb,
    sheet = "Sheet1",
    x = data_for_chart,
    startCol = 1,
    startRow = 5,
    colNames = FALSE
  )

  # Save the filled template to the specified file path
  openxlsx::saveWorkbook(
    template_wb,
    file_path,
    overwrite = TRUE
  )

  cli::cli_inform(
    c(
      "v" = "Data saved to {.path {fs::path_norm(file_path)}}"
    )
  )

  invisible(NULL)
}

#' Copy the KDA PowerPoint template
#'
#' @description
#' Copies the KDA PowerPoint template, which contains a native PowerPoint
#' chart of the IPMA plot, to `file_path`. Fill the chart with the data
#' written by [kda_save_data_for_chart()] ("Edit Data" > "Edit Data in Excel").
#'
#' @details
#' The template is shipped with the package
#' (`ya_example("kda_template.pptx")`). An existing file at `file_path` is
#' overwritten.
#'
#' @param file_path A single string: the path of the PowerPoint file
#'   (`.pptx`) to create. The directory is created if it does not exist.
#'
#' @returns `NULL`, invisibly. Called for its side effect of copying the
#'   template.
#'
#' @family key driver analysis
#' @export
#' @examples
#' file_pptx <- file.path(tempdir(), "kda_report", "kda_report.pptx")
#' kda_copy_pptx_template(file_pptx)
#' file.exists(file_pptx)
#'
#' unlink(file.path(tempdir(), "kda_report"), recursive = TRUE)
kda_copy_pptx_template <- function(file_path) {
  template_path <- ya_example("kda_template.pptx")
  fs::dir_create(fs::path_dir(file_path))
  fs::file_copy(template_path, file_path, overwrite = TRUE)
  cli::cli_inform(
    c(
      "v" = "KDA PowerPoint template copied to {.path {fs::path_norm(file_path)}}"
    )
  )

  invisible(NULL)
}

# ---- Variable Importance  ----------------------------------------------------

#' Predictor importance from the (standardized) regression coefficients
#'
#' @description
#' Computes the importance of each predictor as the absolute value of its
#' (by default standardized) regression coefficient, expressed as a share of
#' the sum of all absolute coefficients. This is the simplest and fastest
#' importance measure, but, unlike [kda_importance_domir()] and
#' [kda_importance_jrw()], it does not account for the correlations between
#' the predictors.
#'
#' @details
#' With `standardize = TRUE`, the model is refitted on standardized data
#' (`parameters::model_parameters(model, standardize = "refit")`), so that the
#' coefficients of predictors measured on different scales are comparable.
#' For logistic regression models, only the predictors are standardized and
#' the coefficients are log-odds.
#'
#' For each predictor (the intercept is dropped):
#' * `Importance_Raw`: the absolute coefficient \eqn{|b_j|}.
#' * `Importance_Ratio`: \eqn{|b_j| / \sum_k |b_k|}, i.e. the importances sum
#'   to 1.
#' * `Importance_Percent`: `Importance_Ratio * 100`.
#' * `Importance_Rank`: the rank of the predictor (1 = most important).
#'
#' As the absolute values are used, a negative coefficient counts as
#' important as a positive one of the same size. With correlated predictors
#' (multicollinearity), coefficients can be unstable or even change their
#' sign; prefer [kda_importance_domir()] or [kda_importance_jrw()] in this
#' case.
#'
#' @param model A fitted linear ([stats::lm()]) or logistic ([stats::glm()] with
#'   `family = binomial()`) regression model.
#' @param standardize Whether to standardize the coefficients. `TRUE`
#'   (default) refits the model on standardized data, `FALSE` uses the
#'   unstandardized coefficients. A string (e.g. `"basic"`) is passed to the
#'   `standardize` argument of [parameters::model_parameters()].
#'
#' @returns A list with the elements:
#'   * `out`: tibble with one row per predictor and the columns `predictor`,
#'     `Importance_Raw`, `Importance_Ratio`, `Importance_Percent` and
#'     `Importance_Rank` (see "Details"). The attribute `importance_type` is
#'     `"Sum of Coefficients"`.
#'   * `coef`: the parameters table of [parameters::model_parameters()],
#'     including the intercept.
#'
#' @family key driver analysis
#' @export
#' @examples
#' m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)
#'
#' imp <- kda_importance_sumOfCoefficients(m)
#' imp$out
#'
#' # Unstandardized coefficients
#' kda_importance_sumOfCoefficients(m, standardize = FALSE)$out
kda_importance_sumOfCoefficients <- function(model, standardize = TRUE) {
  # parameters::model_parameters() does not accept a logical `standardize`
  standardize <- if (isTRUE(standardize)) {
    "refit"
  } else if (isFALSE(standardize)) {
    NULL
  } else {
    standardize
  }
  coef <- parameters::model_parameters(model, standardize = standardize)
  out <- coef |>
    tibble::as_tibble() |>
    dplyr::filter(Parameter != "(Intercept)") |>
    dplyr::mutate(
      Importance_Raw = abs(Coefficient),
      Importance_Ratio = Importance_Raw / sum(Importance_Raw),
      Importance_Percent = Importance_Ratio * 100,
      Importance_Rank = dplyr::row_number(dplyr::desc(Importance_Raw))
    ) |>
    dplyr::select(predictor = Parameter, dplyr::starts_with("Importance"))
  attr(out, "importance_type") <- "Sum of Coefficients"

  return(list(
    out = out,
    coef = coef
  ))
}

#' Predictor importance with dominance analysis
#'
#' @description
#' Computes the importance of each predictor with dominance analysis
#' (Budescu, 1993; Azen & Budescu, 2003), using [domir::domin()]. The
#' explained variance (\eqn{R^2}) of the model is decomposed into the
#' contributions of the individual predictors, taking the correlations
#' between the predictors into account. This is the default importance
#' measure of [kda_regression()] for models with up to 15 predictors.
#'
#' @details
#' Dominance analysis fits the model for every subset of the predictors
#' (\eqn{2^p - 1} submodels for \eqn{p} predictors) and records how much each
#' predictor increases the \eqn{R^2} when it is added to each subset of the
#' other predictors. The *general dominance* of a predictor is its average
#' increase in \eqn{R^2}, first averaged within each subset size and then
#' across subset sizes. The general dominance statistics of all predictors
#' sum to the \eqn{R^2} of the full model, so they can be read as the share
#' of the explained variance attributable to each predictor.
#'
#' For linear regression models, the fit statistic is \eqn{R^2}; for
#' logistic regression models, it is Tjur's \eqn{R^2} (Tjur, 2009), both
#' computed with [performance::r2()].
#'
#' For each predictor:
#' * `Importance_Raw`: the general dominance statistic (increase in
#'   \eqn{R^2}).
#' * `Importance_Ratio`: the general dominance divided by the \eqn{R^2} of
#'   the full model, i.e. the importances sum to 1.
#' * `Importance_Percent`: `Importance_Ratio * 100`.
#' * `Importance_Rank`: the rank of the predictor (1 = most important).
#'
#' The number of submodels doubles with each additional predictor, so the
#' computation becomes slow with more than about 15 predictors (32,767
#' submodels), especially for logistic regression models. In this case, use
#' [kda_importance_jrw()], which approximates the general dominance
#' statistics.
#'
#' @param model A fitted linear ([stats::lm()]) or logistic ([stats::glm()] with
#'   `family = binomial()`) regression model.
#' @param domir_args A list of further arguments passed to [domir::domin()],
#'   e.g. `sets` (predictors that enter the submodels together) or `all`
#'   (predictors included in every submodel). A supplied list replaces the
#'   default list as a whole; arguments not supplied take the defaults of
#'   [domir::domin()]. The default computes the general and conditional, but
#'   not the complete dominance statistics.
#' @param verbose Logical. Whether to print the number of submodels before
#'   and a message after the dominance analysis. Defaults to `FALSE`.
#'
#' @returns A list with the elements:
#'   * `out`: tibble with one row per predictor and the columns `predictor`,
#'     `Importance_Raw`, `Importance_Ratio`, `Importance_Percent` and
#'     `Importance_Rank` (see "Details"). The attribute `importance_type` is
#'     `"R²"`.
#'   * `da`: the dominance analysis object returned by [domir::domin()],
#'     including e.g. the conditional dominance statistics
#'     (`da$Conditional_Dominance`).
#'
#' @references
#' Azen, R. and Budescu, D. V. (2003). The dominance analysis approach for
#' comparing predictors in multiple regression. *Psychological Methods,
#' 8*(2), 129-148. \doi{10.1037/1082-989X.8.2.129}
#'
#' Budescu, D. V. (1993). Dominance analysis: A new approach to the problem
#' of relative importance of predictors in multiple regression.
#' *Psychological Bulletin, 114*(3), 542-551.
#' \doi{10.1037/0033-2909.114.3.542}
#'
#' Tjur, T. (2009). Coefficients of determination in logistic regression
#' models - A new proposal: The coefficient of discrimination. *The American
#' Statistician, 63*(4), 366-372. \doi{10.1198/tast.2009.08210}
#'
#' @family key driver analysis
#' @export
#' @examples
#' m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)
#'
#' imp <- kda_importance_domir(m, verbose = TRUE)
#' imp$out
#'
#' # The general dominance statistics sum to the R2 of the model
#' sum(imp$out$Importance_Raw)
#'
#' # Logistic regression (binary outcome): decomposition of Tjur's R2
#' m_bin <- glm(
#'   F600 ~ F800_1 + F800_2 + F800_3,
#'   data = bkw_bin_outcome,
#'   family = binomial()
#' )
#' kda_importance_domir(m_bin)$out
kda_importance_domir <- function(
  model,
  domir_args = list(
    sets = NULL,
    all = NULL,
    conditional = TRUE,
    complete = FALSE,
    consmodel = NULL,
    reverse = FALSE
  ),
  verbose = FALSE
) {
  # Get model infos
  formula_obj <- insight::find_formula(model)$conditional
  data <- insight::get_data(model, source = "mf")

  # Define function to calculate R-squared for a given formula and data
  partial_glm <- purrr::partial(stats::glm, family = stats::binomial())
  reg_type <- if (insight::model_info(model)$is_binomial) partial_glm else stats::lm

  # Run dominance analysis with domir::domir: BUGGY since dmoir (1.3.0)!
  # R2_wrapper <- function(formula, data) {
  #   mod <- reg_type(formula, data = data)
  #   r2 <- performance::r2(mod)$R2
  #   return(r2)
  # }
  # partial_domir <- purrr::partial(
  #   domir::domir,
  #   .adj = FALSE,
  #   .prg = TRUE,
  #   !!!domir_args
  # )
  # da <- partial_domir(
  #   .obj = formula_obj,
  #   .fct = R2_wrapper,
  #   data = data
  # )

  if (verbose) {
    cli::cli_alert_info(
      "Running dominance analysis with 2^{ncol(insight::get_predictors(model))} = {2^ncol(insight::get_predictors(model))} submodels..."
    )
  }

  # Fit statistic: R2 for linear models, Tjur's R2 for logistic models
  # (performance::r2() names the latter "R2_Tjur", so it is renamed to "R2")
  r2_fitstat <- function(x, ...) {
    list(R2 = as.numeric(performance::r2(x)[[1]]))
  }

  # Run dominance analysis
  da <- do.call(
    domir::domin,
    c(
      list(
        formula_overall = formula_obj,
        reg = reg_type,
        fitstat = list(r2_fitstat, "R2"),
        data = data
      ),
      domir_args
    )
  )

  if (verbose) {
    cli::cli_alert_success("Dominance analysis completed.")
  }

  # Define primary output
  out <- tibble::enframe(
    da$General_Dominance,
    name = "predictor",
    value = "Importance_Raw"
  ) |>
    dplyr::mutate(
      Importance_Ratio = as.numeric(da$Standardized),
      Importance_Percent = Importance_Ratio * 100,
      Importance_Rank = as.numeric(da$Ranks)
    )
  attr(out, "importance_type") <- "R\u00b2"

  return(list(
    out = out,
    da = da
  ))
}


#' Predictor importance with Johnson's relative weights
#'
#' @description
#' Computes the importance of each predictor with Johnson's relative weights
#' (Johnson, 2000), using [rwa::rwa()]. Like [kda_importance_domir()], the
#' explained variance (\eqn{R^2}) of the model is decomposed into the
#' contributions of the individual predictors, taking the correlations
#' between the predictors into account. Relative weights closely approximate
#' the general dominance statistics, but are computed in a single step and
#' therefore scale to many predictors. This is the default importance measure
#' of [kda_regression()] for models with more than 15 predictors. For
#' logistic regression models, the relative weights are rescaled to sum to
#' Tjur's \eqn{R^2} (see "Details").
#'
#' @details
#' The predictors are transformed into a set of uncorrelated variables that
#' are as close as possible to the original predictors. The outcome is
#' regressed on these uncorrelated variables, and their contributions to
#' \eqn{R^2} are allocated back to the original predictors according to how
#' strongly each predictor is related to them. The raw relative weights sum to
#' the \eqn{R^2} of the model.
#'
#' For logistic regression models, the extension to logistic regression
#' (Tonidandel & LeBreton, 2010) is used. [rwa::rwa()] then decomposes the
#' squared correlation between the predicted probabilities and the outcome
#' (`jrw$rsquare`), a pseudo-\eqn{R^2} that differs from Tjur's
#' \eqn{R^2} reported everywhere else in the KDA (e.g. in
#' [kda_forestPlot()] and [kda_importance_domir()]). To keep the reported
#' \eqn{R^2} consistent, `Importance_Raw` is therefore rescaled so that it
#' sums to Tjur's \eqn{R^2}; the shares of the predictors
#' (`Importance_Ratio`) are not affected. The original weights of
#' [rwa::rwa()] are kept in the columns `Raw.RelWeight` and
#' `Rescaled.RelWeight`. Whether the linear or the logistic variant is used
#' is determined by the model ([stats::lm()] or [stats::glm()] with `family = binomial()`), not by
#' the number of distinct values of the outcome.
#'
#' For each predictor:
#' * `Importance_Raw`: the raw relative weight (share of \eqn{R^2}; for
#'   logistic regression models rescaled to a share of Tjur's \eqn{R^2}).
#' * `Importance_Ratio`: the raw relative weight divided by the sum of all
#'   raw relative weights, i.e. the importances sum to 1.
#' * `Importance_Percent`: `Importance_Ratio * 100`.
#' * `Importance_Rank`: the rank of the predictor (1 = most important).
#'
#' Only the variables of the model are used (from the model frame, i.e.
#' complete cases). No bootstrap confidence intervals are computed.
#'
#' @param model A fitted linear ([stats::lm()]) or logistic ([stats::glm()] with
#'   `family = binomial()`) regression model.
#'
#' @returns A list with the elements:
#'   * `out`: tibble with one row per predictor (sorted by importance) and the
#'     columns of `rwa::rwa()$result` (`predictor`, `Raw.RelWeight`,
#'     `Rescaled.RelWeight`, `Sign`) as well as `Importance_Raw`,
#'     `Importance_Ratio`, `Importance_Percent` and `Importance_Rank` (see
#'     "Details"). The attribute `importance_type` is `"R²"`.
#'   * `jrw`: the object returned by [rwa::rwa()].
#'
#' @references
#' Johnson, J. W. (2000). A heuristic method for estimating the relative
#' weight of predictor variables in multiple regression. *Multivariate
#' Behavioral Research, 35*(1), 1-19. \doi{10.1207/S15327906MBR3501_1}
#'
#' Tonidandel, S. and LeBreton, J. M. (2010). Determining the relative
#' importance of predictors in logistic regression: An extension of relative
#' weight analysis. *Organizational Research Methods, 13*(4), 767-781.
#' \doi{10.1177/1094428109341993}
#'
#' @seealso [rwa::rwa()]
#' @family key driver analysis
#' @export
#' @examples
#' m <- lm(F600 ~ ., data = bkw_processed)
#'
#' imp <- kda_importance_jrw(m)
#' imp$out
#'
#' # Compare with dominance analysis (on fewer predictors, as it is slower)
#' m_small <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)
#' kda_importance_jrw(m_small)$out[, c("predictor", "Importance_Raw")]
#' kda_importance_domir(m_small)$out[, c("predictor", "Importance_Raw")]
kda_importance_jrw <- function(model) {
  # Get model data
  data <- insight::get_data(model, source = "mf")
  outcome <- insight::find_variables(model)$response
  predictors <- insight::find_variables(model)$conditional

  # Linear or logistic relative weights, as determined by the model (not by
  # rwa's guess from the number of distinct outcome values)
  is_logistic <- isTRUE(insight::model_info(model)$is_binomial)

  # Calculate Johnson's Relative Weights (rwa::rwa() reports with messages
  # how it parses the outcome, which is not relevant for the user)
  jrw <- suppressMessages(rwa::rwa(
    df = data,
    outcome = outcome,
    predictors = predictors,
    applysigns = FALSE,
    method = if (is_logistic) "logistic" else "multiple",
    bootstrap = FALSE,
    n_bootstrap = 1000,
    conf_level = 0.95,
    focal = NULL,
    comprehensive = FALSE,
    include_rescaled_ci = FALSE
  ))

  # Total R2 the importances sum to: the R2 of the model for linear models
  # (identical to the sum of the raw relative weights), Tjur's R2 for
  # logistic models (rwa::rwa() decomposes the squared correlation between
  # the predicted probabilities and the outcome instead)
  total_r2 <- if (is_logistic) {
    kda_r2_value(model)
  } else {
    sum(jrw$result$Raw.RelWeight)
  }

  # Define primary output
  out <- tibble::as_tibble(jrw$result) |>
    dplyr::rename(predictor = Variables) |>
    dplyr::mutate(
      Importance_Ratio = Raw.RelWeight / sum(Raw.RelWeight),
      Importance_Raw = Importance_Ratio * total_r2,
      Importance_Percent = Importance_Ratio * 100,
      Importance_Rank = dplyr::row_number(dplyr::desc(Raw.RelWeight))
    ) |>
    dplyr::relocate(Importance_Raw, .before = Importance_Ratio)
  attr(out, "importance_type") <- "R\u00b2"

  return(list(
    out = out,
    jrw = jrw
  ))
}

#---- Variable Performance -----------------------------------------------------

#' Predictor performance as rescaled means
#'
#' @description
#' Computes the performance of each predictor of a model, i.e. how well the
#' brand (or product, employer, ...) performs on each driver, as the mean of
#' the predictor rescaled to its theoretical range. Together with the
#' importance (e.g. [kda_importance_domir()]), the performance forms the
#' Importance-Performance Matrix Analysis ([kda_ipma()]).
#'
#' @details
#' The theoretical minimum and maximum of each predictor are taken from its
#' value labels (the smallest and largest labelled value), and the mean is
#' rescaled to this range:
#' \deqn{Performance_j = (\bar{x}_j - min_j) / (max_j - min_j)}{Performance_j = (mean_j - min_j) / (max_j - min_j)}
#' A performance of 0 means that all respondents chose the lowest, 1 that all
#' respondents chose the highest scale point. This makes the performance of
#' predictors measured on different scales comparable.
#'
#' The value labels must therefore cover exactly the valid scale: remove the
#' value labels of codes such as "don't know" (e.g. `99`) before the
#' analysis, otherwise they are taken as the maximum of the scale. All
#' predictors of the model must be haven-labelled with a variable label and
#' value labels (e.g. read with [haven::read_sav()]); otherwise an error is
#' thrown.
#'
#' For each predictor:
#' * `Performance_Raw`: the mean on the original scale.
#' * `Performance_Ratio`: the rescaled mean (0 to 1).
#' * `Performance_Percent`: `Performance_Ratio * 100`.
#' * `Performance_Rank`: the rank of the predictor (1 = best performance).
#'
#' The statistics are computed on the respondents used to fit the model
#' (model frame, i.e. complete cases).
#'
#' @param model A fitted linear ([stats::lm()]) or logistic ([stats::glm()] with
#'   `family = binomial()`) regression model, fitted on haven-labelled data.
#'
#' @returns A list with the elements:
#'   * `out`: tibble with one row per predictor and the columns `predictor`,
#'     `Performance_Raw`, `Performance_Ratio`, `Performance_Percent` and
#'     `Performance_Rank` (see "Details").
#'   * `perf`: tibble with descriptive statistics of each predictor on the
#'     original scale: `mean`, `sd`, `n`, standard error `se` and 95%
#'     confidence interval (`ciLower`, `ciUpper`, based on the
#'     t-distribution).
#'
#' @family key driver analysis
#' @export
#' @examples
#' m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)
#'
#' perf <- kda_performance(m)
#' perf$out
#' perf$perf
kda_performance <- function(model) {
  # Extract data used in model
  df_predictors <- insight::get_predictors(model)

  # Check wheter data is labelled and has variable/value labels
  if (!kda_data_is_haven_labelled(df_predictors)) {
    cli::cli_abort(
      "Data used in the model does not have complete haven labels."
    )
  }

  # Get theoretical minimum and maximum values of predictors
  predictors_minmax_labels <- sjlabelled::get_values(df_predictors) |>
    tibble::enframe(name = "predictor", value = "values") |>
    tidyr::unnest(values) |>
    dplyr::summarise(min = min(values), max = max(values), .by = "predictor")

  d_performance <- df_predictors |>
    dplyr::summarise(
      dplyr::across(
        dplyr::everything(),
        list(
          mean = ~ mean(.x, na.rm = TRUE),
          sd = ~ sd(.x, na.rm = TRUE),
          n = ~ sum(!is.na(.x)),
          se = ~ sd(.x, na.rm = TRUE) / sqrt(sum(!is.na(.x))),
          ciLower = ~ mean(.x, na.rm = TRUE) -
            qt(0.975, df = sum(!is.na(.x)) - 1) *
              sd(.x, na.rm = TRUE) /
              sqrt(sum(!is.na(.x))),
          ciUpper = ~ mean(.x, na.rm = TRUE) +
            qt(0.975, df = sum(!is.na(.x)) - 1) *
              sd(.x, na.rm = TRUE) /
              sqrt(sum(!is.na(.x)))
        ),
        .names = "{.col}_{.fn}"
      )
    ) |>
    tidyr::pivot_longer(
      cols = dplyr::everything(),
      names_to = c("predictor", "metric"),
      names_pattern = "(.+)_(mean|sd|n|se|ciLower|ciUpper)$",
      values_to = "value"
    ) |>
    tidyr::pivot_wider(
      names_from = "metric",
      values_from = "value"
    )

  out <- d_performance |>
    dplyr::select(predictor, Performance_Raw = mean) |>
    dplyr::left_join(predictors_minmax_labels, by = "predictor") |>
    dplyr::mutate(
      Performance_Ratio = (Performance_Raw - min) / (max - min),
      Performance_Percent = Performance_Ratio * 100,
      Performance_Rank = dplyr::row_number(dplyr::desc(Performance_Raw))
    ) |>
    dplyr::select(predictor, dplyr::starts_with("Performance"))

  return(list(
    out = out,
    perf = d_performance
  ))
}

# ---- Variable Importance & Performance ---------------------------------------

#' Importance-Performance Matrix Analysis (IPMA)
#'
#' @description
#' Combines the importance and the performance of the predictors into an
#' Importance-Performance Matrix Analysis (Martilla & James, 1977; Ringle &
#' Sarstedt, 2016) and assigns each predictor to one of four quadrants with
#' a recommendation for action. Plot the result with
#' [kda_ipma_scatterPlot()].
#'
#' @details
#' The quadrants are defined by the mean importance ratio and the mean
#' performance ratio across all predictors:
#'
#' | Importance | Performance | Recommendation |
#' |---|---|---|
#' | >= mean | < mean | Concentrate here |
#' | >= mean | >= mean | Keep up the good work |
#' | < mean | >= mean | Possible overkill |
#' | < mean | < mean | Low priority |
#'
#' "Concentrate here" are the drivers with the largest potential: they are
#' important for the outcome, but performance is below average. As the
#' quadrants are defined relative to the means of the analysed predictors,
#' the recommendations depend on which predictors are included.
#'
#' @param importance_obj An importance object, i.e. the output of
#'   [kda_importance_domir()], [kda_importance_jrw()] or
#'   [kda_importance_sumOfCoefficients()]. Its element `out` must contain the
#'   columns `predictor` and `Importance_Ratio`.
#' @param performance_obj A performance object, i.e. the output of
#'   [kda_performance()]. Its element `out` must contain the columns
#'   `predictor` and `Performance_Ratio`.
#'
#' @returns A list with the elements:
#'   * `out`: tibble with one row per predictor, the `Importance_*` and
#'     `Performance_*` columns of both objects, and the factor
#'     `recommendation` (levels `"Low priority"`, `"Possible overkill"`,
#'     `"Keep up the good work"`, `"Concentrate here"`). The attribute
#'     `importance_type` is taken from `importance_obj`.
#'   * `means`: tibble with the mean importance ratio
#'     (`Importance_Ratio_Mean`) and the mean performance ratio
#'     (`Performance_Ratio_Mean`) that define the quadrants.
#'
#' @references
#' Martilla, J. A. and James, J. C. (1977). Importance-performance analysis.
#' *Journal of Marketing, 41*(1), 77-79. \doi{10.1177/002224297704100112}
#'
#' Ringle, C. M. and Sarstedt, M. (2016). Gain more insight from your PLS-SEM
#' results: The importance-performance map analysis. *Industrial Management &
#' Data Systems, 116*(9), 1865-1886. \doi{10.1108/IMDS-10-2015-0449}
#'
#' @family key driver analysis
#' @export
#' @examples
#' m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)
#'
#' ipma <- kda_ipma(kda_importance_domir(m), kda_performance(m))
#' ipma$out
#' ipma$means
kda_ipma <- function(importance_obj, performance_obj) {
  d_ipma <- importance_obj$out |>
    dplyr::select(predictor, dplyr::starts_with("Importance")) |>
    dplyr::left_join(
      performance_obj$out |>
        dplyr::select(predictor, dplyr::starts_with("Performance")),
      by = "predictor"
    )

  d_ipma_means <- d_ipma |>
    dplyr::summarise(
      Importance_Ratio_Mean = mean(Importance_Ratio),
      Performance_Ratio_Mean = mean(Performance_Ratio)
    )

  d_ipma <- d_ipma |>
    dplyr::mutate(
      recommendation = dplyr::case_when(
        Importance_Ratio >= d_ipma_means$Importance_Ratio_Mean &
          Performance_Ratio >=
            d_ipma_means$Performance_Ratio_Mean ~ "Keep up the good work",
        Importance_Ratio >= d_ipma_means$Importance_Ratio_Mean &
          Performance_Ratio <
            d_ipma_means$Performance_Ratio_Mean ~ "Concentrate here",
        Importance_Ratio < d_ipma_means$Importance_Ratio_Mean &
          Performance_Ratio >=
            d_ipma_means$Performance_Ratio_Mean ~ "Possible overkill",
        Importance_Ratio < d_ipma_means$Importance_Ratio_Mean &
          Performance_Ratio <
            d_ipma_means$Performance_Ratio_Mean ~ "Low priority"
      ) |>
        factor(
          levels = c(
            "Low priority",
            "Possible overkill",
            "Keep up the good work",
            "Concentrate here"
          )
        )
    )

  attr(d_ipma, "importance_type") <- attr(importance_obj$out, "importance_type")

  return(list(
    out = d_ipma,
    means = d_ipma_means
  ))
}

#---- Plotting Functions -------------------------------------------------------

#' Forest plot of the regression coefficients
#'
#' @description
#' Plots the coefficients of a KDA regression model with their 95%
#' confidence intervals. The predictors are labelled with their variable
#' labels and sorted by the size of their coefficient.
#'
#' @details
#' Points are colored by the direction of the effect (positive or negative)
#' and shown transparent if the coefficient is not significant
#' (\eqn{p \geq .05}{p >= .05}). Each coefficient and its confidence interval
#' are printed on the right. The dotted line marks no effect (0, or 1 for
#' exponentiated coefficients such as odds ratios). The subtitle reports the
#' \eqn{R^2} of the model (Tjur's \eqn{R^2} for logistic regression models)
#' and the number of respondents, the caption the variable label of the
#' outcome.
#'
#' The coefficients are computed with [parameters::model_parameters()]; use
#' `model_parameters_args` to e.g. show standardized coefficients
#' (`list(standardize = "refit")`) or odds ratios for logistic regression
#' models (`list(exponentiate = TRUE)`).
#'
#' All variables of the model must be haven-labelled with a variable label
#' and value labels; otherwise an error is thrown.
#'
#' @param model A fitted linear ([stats::lm()]) or logistic ([stats::glm()] with
#'   `family = binomial()`) regression model, fitted on haven-labelled data.
#' @param model_parameters_args A list of further arguments passed to
#'   [parameters::model_parameters()]. Defaults to `list()`.
#'
#' @returns A list with the elements:
#'   * `d`: tibble with the plot data: the parameters table of
#'     [parameters::model_parameters()] without the intercept, with the
#'     formatted coefficient (`coeff_label`) and the variable labels of the
#'     predictors (`label`, `label_withPred`).
#'   * `p`: the ggplot2 object.
#'
#' @family key driver analysis
#' @export
#' @examples
#' m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)
#'
#' fp <- kda_forestPlot(m)
#' fp$p
#'
#' # Standardized coefficients
#' kda_forestPlot(m, model_parameters_args = list(standardize = "refit"))$p
#'
#' # Odds ratios of a logistic regression model
#' m_bin <- glm(
#'   F600 ~ F800_1 + F800_2 + F800_3,
#'   data = bkw_bin_outcome,
#'   family = binomial()
#' )
#' kda_forestPlot(m_bin, model_parameters_args = list(exponentiate = TRUE))$p
kda_forestPlot <- function(model, model_parameters_args = list()) {
  # Extract data used in model
  data <- insight::get_data(model, source = "mf")

  # Define partial function for model parameters with user-specified arguments
  partial_model_parameters <- purrr::partial(
    parameters::model_parameters,
    !!!model_parameters_args
  )

  # Check wheter data is labelled and has variable/value labels
  if (!kda_data_is_haven_labelled(data)) {
    cli::cli_abort(
      "Data used in the model does not have complete haven labels."
    )
  }

  # Get model parameters
  m_params <- partial_model_parameters(model)

  R2 <- kda_r2_value(model)
  N <- nrow(data)

  kda_forestPlot_from_parameters(
    m_params = m_params,
    model = model,
    subtitle = paste0(
      "R\u00b2 = ",
      ya_format_numeric(R2 * 100),
      "%; N = ",
      N
    )
  )
}

#' R-squared of a KDA model as a single number
#'
#' Returns the first element of [performance::r2()]: \eqn{R^2} for linear
#' models, Tjur's \eqn{R^2} for logistic regression models (which
#' [performance::r2()] returns under the name `R2_Tjur`).
#'
#' @param model A fitted linear ([stats::lm()]) or logistic ([stats::glm()]) model.
#' @returns A single number.
#' @keywords internal
#' @noRd
kda_r2_value <- function(model) {
  as.numeric(performance::r2(model)[[1]])
}

#' Forest plot from a parameters table
#'
#' Internal workhorse of [kda_forestPlot()], also used by
#' [kda_regression_with_imputation()] with pooled parameters
#' ([parameters::pool_parameters()]).
#'
#' @param m_params A parameters table of [parameters::model_parameters()] or
#'   [parameters::pool_parameters()].
#' @param model A fitted model whose data is haven-labelled; used for the
#'   variable labels of the predictors and the outcome.
#' @param subtitle A single string: the subtitle of the plot.
#' @returns A list with the plot data `d` and the ggplot2 object `p`.
#' @keywords internal
#' @noRd
kda_forestPlot_from_parameters <- function(m_params, model, subtitle) {
  predictor_labels <- ya_get_predictor_labels(model)

  # Create data frame for plotting
  d_plot <- m_params |>
    dplyr::filter(Parameter != "(Intercept)") |>
    dplyr::mutate(
      coeff_label = paste0(
        ya_format_numeric(Coefficient),
        " [",
        ya_format_numeric(CI_low),
        ", ",
        ya_format_numeric(CI_high),
        "]"
      )
    ) |>
    dplyr::left_join(predictor_labels, by = c("Parameter" = "predictor")) |>
    dplyr::mutate(
      label_withPred = forcats::fct_reorder(
        label_withPred,
        Coefficient
      )
    )

  x_intercept <- if (isTRUE(attr(m_params, "exponentiate"))) 1 else 0
  coefficient_name <- attr(m_params, "coefficient_name")
  if (is.null(coefficient_name)) {
    coefficient_name <- "Coefficient"
  }

  p_plot <- d_plot |>
    ggplot2::ggplot(ggplot2::aes(x = Coefficient, y = label_withPred)) +
    ggplot2::geom_vline(
      xintercept = x_intercept,
      linetype = "dotted",
      color = "darkgrey"
    ) +
    ggplot2::geom_pointrange(ggplot2::aes(
      xmin = CI_low,
      xmax = CI_high,
      color = if (x_intercept == 1) {
        Coefficient > 1
      } else {
        Coefficient > 0
      },
      alpha = p < 0.05
    )) +
    ggplot2::geom_text(
      ggplot2::aes(x = Inf, label = coeff_label),
      hjust = 1.1
    ) +
    ggplot2::scale_color_manual(
      values = c(
        `TRUE` = yougov_colors[["Teal 1"]],
        `FALSE` = yougov_colors[["Red 1"]]
      ),
      name = "Positive Effect"
    ) +
    ggplot2::scale_alpha_manual(values = c(`TRUE` = 1, `FALSE` = 0.2)) +
    ggplot2::scale_x_continuous(
      expand = ggplot2::expansion(mult = c(0, 0.30))
    ) +
    ggplot2::labs(
      title = "Forest Plot of Regression Results",
      x = coefficient_name,
      subtitle = subtitle,
      caption = paste0(
        "Outcome: ",
        stringr::str_wrap(
          sjlabelled::get_label(insight::get_response(model)),
          width = 80
        )
      )
    ) +
    ggplot2::theme_classic() +
    ggplot2::theme(
      axis.title.y = ggplot2::element_blank()
    )

  return(list(
    d = d_plot,
    p = p_plot
  ))
}

#' Bar plot of the predictor importance
#'
#' @description
#' Plots the importance of each predictor as horizontal bars, sorted by
#' importance and labelled with the variable labels of the predictors.
#'
#' @details
#' The bars show the importance ratio (share of the total importance). Each
#' bar is labelled with the importance in percent and the raw importance
#' (the share of \eqn{R^2} for [kda_importance_domir()] and
#' [kda_importance_jrw()], the absolute coefficient for
#' [kda_importance_sumOfCoefficients()]). The subtitle reports the total
#' \eqn{R^2} of the model (Tjur's \eqn{R^2} for logistic regression models)
#' and the number of respondents, the caption the variable label of the
#' outcome.
#'
#' All variables of the model must be haven-labelled with a variable label
#' and value labels; otherwise an error is thrown.
#'
#' @param model The fitted regression model the importance was computed for.
#'   Used for the variable labels, the outcome and the number of
#'   respondents.
#' @param importance_obj An importance object, i.e. the output of
#'   [kda_importance_domir()], [kda_importance_jrw()] or
#'   [kda_importance_sumOfCoefficients()].
#' @param color A single string: the color of the bars. Defaults to YouGov
#'   red (`yougov_colors[["Red 1"]]`).
#' @param label_size A single number: the size of the labels on the bars.
#'   Defaults to 3.
#'
#' @returns A list with the elements:
#'   * `d`: tibble with the plot data: the element `out` of `importance_obj`
#'     with the variable labels of the predictors (`label`,
#'     `label_withPred`) and the bar labels (`label_geomLabel`).
#'   * `p`: the ggplot2 object.
#'
#' @family key driver analysis
#' @export
#' @examples
#' m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)
#'
#' imp_plot <- kda_importance_barPlot(m, kda_importance_domir(m))
#' imp_plot$p
#'
#' # Other importance measure and color
#' kda_importance_barPlot(
#'   m,
#'   kda_importance_sumOfCoefficients(m),
#'   color = yougov_colors[["Teal 1"]]
#' )$p
kda_importance_barPlot <- function(
  model,
  importance_obj,
  color = yougov_colors[["Red 1"]],
  label_size = 3
) {
  # Extract data used in model
  data <- insight::get_data(model, source = "mf")
  predictor_labels <- ya_get_predictor_labels(model)

  # Check wheter data is labelled and has variable/value labels
  if (!kda_data_is_haven_labelled(data)) {
    cli::cli_abort(
      "Data used in the model does not have complete haven labels."
    )
  }

  # Total R2: the sum of the importances for R2-based methods, the R2 of the
  # model for the sum of coefficients
  is_sum_of_coefficients <- attr(importance_obj$out, "importance_type") ==
    "Sum of Coefficients"
  total_r2 <- if (is_sum_of_coefficients) {
    as.numeric(performance::r2(model)[[1]])
  } else {
    sum(importance_obj$out$Importance_Raw)
  }

  # Data for plot
  d_plot <- importance_obj$out |>
    dplyr::left_join(predictor_labels, by = "predictor") |>
    dplyr::mutate(
      label_geomLabel = paste0(
        ya_format_numeric(Importance_Percent),
        "%\n(",
        paste0(
          ifelse(
            attr(importance_obj$out, "importance_type") == "R\u00b2",
            "R\u00b2 = ",
            "Coeff = "
          ),
          ya_format_numeric(Importance_Raw)
        ),
        ")"
      )
    )

  # Create bar plot
  p_plot <- d_plot |>
    dplyr::mutate(
      label_withPred = forcats::fct_reorder(
        label_withPred,
        Importance_Raw
      )
    ) |>
    ggplot2::ggplot(ggplot2::aes(y = label_withPred, x = Importance_Ratio)) +
    ggplot2::geom_col(fill = color) +
    ggplot2::geom_label(
      ggplot2::aes(label = label_geomLabel),
      hjust = 0.5,
      fill = "white",
      size = label_size
    ) +
    ggplot2::scale_x_continuous(labels = scales::label_percent()) +
    ggplot2::labs(
      title = paste0(
        "Predictor Importance based on ",
        attr(importance_obj$out, "importance_type")
      ),
      subtitle = paste0(
        ifelse(
          is_sum_of_coefficients,
          paste0(
            "Sum of Coefficients = ",
            ya_format_numeric(sum(importance_obj$out$Importance_Raw)),
            "; "
          ),
          ""
        ),
        "Total R\u00b2 = ",
        ya_format_numeric(total_r2 * 100),
        "%; N = ",
        nrow(data)
      ),
      caption = paste0(
        "Outcome: ",
        data[[insight::find_response(model)]] |>
          sjlabelled::get_label() |>
          stringr::str_wrap(width = 80)
      ),
      x = paste0(
        "Importance (% Contribution to ",
        attr(importance_obj$out, "importance_type"),
        ")"
      ),
    ) +
    ggplot2::theme_classic() +
    ggplot2::theme(
      axis.title.y = ggplot2::element_blank()
    )

  return(list(
    d = d_plot,
    p = p_plot
  ))
}

#' Bar plot of the predictor performance
#'
#' @description
#' Plots the performance of each predictor (its mean rescaled to the range of
#' the scale, see [kda_performance()]) as horizontal bars, sorted by
#' performance and labelled with the variable labels of the predictors.
#'
#' @details
#' Each bar is labelled with the performance in percent of the maximum
#' possible score and the mean on the original scale. The subtitle reports
#' the mean performance across all predictors and the number of respondents,
#' the caption the variable label of the outcome.
#'
#' All variables of the model must be haven-labelled with a variable label
#' and value labels; otherwise an error is thrown.
#'
#' @param model The fitted regression model the performance was computed for.
#'   Used for the variable labels, the outcome and the number of
#'   respondents.
#' @param performance_obj A performance object, i.e. the output of
#'   [kda_performance()].
#' @inheritParams kda_importance_barPlot
#'
#' @returns A list with the elements:
#'   * `d`: tibble with the plot data: the element `out` of
#'     `performance_obj` with the variable labels of the predictors (`label`,
#'     `label_withPred`) and the bar labels (`label_geomLabel`).
#'   * `p`: the ggplot2 object.
#'
#' @family key driver analysis
#' @export
#' @examples
#' m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)
#'
#' perf_plot <- kda_performance_barPlot(m, kda_performance(m))
#' perf_plot$p
kda_performance_barPlot <- function(
  model,
  performance_obj,
  color = yougov_colors[["Red 1"]],
  label_size = 3
) {
  # Extract data used in model
  data <- insight::get_data(model, source = "mf")
  predictor_labels <- ya_get_predictor_labels(model)

  # Check wheter data is labelled and has variable/value labels
  if (!kda_data_is_haven_labelled(data)) {
    cli::cli_abort(
      "Data used in the model does not have complete haven labels."
    )
  }

  # Data for plot
  d_plot <- performance_obj$out |>
    dplyr::left_join(predictor_labels, by = "predictor") |>
    dplyr::mutate(
      label_geomLabel = paste0(
        ya_format_numeric(Performance_Percent),
        "%\n(",
        ya_format_numeric(Performance_Raw),
        ")"
      )
    )

  # Create bar plot
  p_plot <- d_plot |>
    dplyr::mutate(
      label_withPred = forcats::fct_reorder(
        label_withPred,
        Performance_Raw
      )
    ) |>
    ggplot2::ggplot(ggplot2::aes(y = label_withPred, x = Performance_Ratio)) +
    ggplot2::geom_col(fill = color) +
    ggplot2::geom_label(
      ggplot2::aes(label = label_geomLabel),
      hjust = 0.5,
      fill = "white",
      size = label_size
    ) +
    ggplot2::scale_x_continuous(labels = scales::label_percent()) +
    ggplot2::labs(
      title = "Predictor Performance based on Rescaled Means",
      subtitle = paste0(
        "Mean Performance = ",
        ya_format_numeric(mean(performance_obj$out$Performance_Percent)),
        "%; N = ",
        nrow(data)
      ),
      caption = paste0(
        "Outcome: ",
        data[[insight::find_response(model)]] |>
          sjlabelled::get_label() |>
          stringr::str_wrap(width = 80)
      ),
      x = "Performance (% of Maximum Possible Score)"
    ) +
    ggplot2::theme_classic() +
    ggplot2::theme(
      axis.title.y = ggplot2::element_blank()
    )

  return(list(
    d = d_plot,
    p = p_plot
  ))
}

#' IPMA scatter plot
#'
#' @description
#' Plots the Importance-Performance Matrix Analysis ([kda_ipma()]): each
#' predictor is a point with its importance on the x-axis and its
#' performance on the y-axis, colored by its quadrant (recommendation). This
#' is the main output of a KDA.
#'
#' @details
#' The grey lines mark the mean importance and the mean performance, which
#' define the four quadrants (see [kda_ipma()]). The points are numbered in
#' the order of the predictors in the model and, with `show_labels = TRUE`,
#' labelled with the variable labels of the predictors. The subtitle reports
#' the mean importance, the mean performance, the \eqn{R^2} of the model
#' (Tjur's \eqn{R^2} for logistic regression models) and the number of
#' respondents, the caption the variable label of the outcome.
#'
#' All variables of the model must be haven-labelled with a variable label
#' and value labels; otherwise an error is thrown.
#'
#' The element `d` of the output can be written into the KDA Excel chart
#' template with [kda_save_data_for_chart()].
#'
#' @param model The fitted regression model the IPMA was computed for. Used
#'   for the variable labels, the outcome, the \eqn{R^2} and the number of
#'   respondents.
#' @param ipma_obj An IPMA object, i.e. the output of [kda_ipma()].
#' @param show_labels Logical. Whether to label the points with the variable
#'   labels of the predictors. Defaults to `TRUE`.
#' @param quadrant_colors A named character vector with the colors of the
#'   four quadrants; the names must be the recommendations
#'   (`"Concentrate here"`, `"Keep up the good work"`, `"Possible overkill"`
#'   and `"Low priority"`). Defaults to YouGov red, purple, teal and blue.
#' @param geom_point_size A single number: the size of the points. The
#'   numbers in the points are 2 smaller. Defaults to 6.
#'
#' @returns A list with the elements:
#'   * `d`: tibble with the plot data: `predictor_nr` (the number shown in
#'     the point), `predictor`, `label` (variable label), `recommendation`
#'     and the `Importance_*` and `Performance_*` columns.
#'   * `p`: the ggplot2 object.
#'
#' @family key driver analysis
#' @export
#' @examples
#' m <- lm(F600 ~ ., data = bkw_processed)
#'
#' ipma <- kda_ipma(kda_importance_jrw(m), kda_performance(m))
#' ipma_plot <- kda_ipma_scatterPlot(m, ipma)
#' ipma_plot$p
#' ipma_plot$d
#'
#' # Without labels, with smaller points
#' kda_ipma_scatterPlot(m, ipma, show_labels = FALSE, geom_point_size = 5)$p
kda_ipma_scatterPlot <- function(
  model,
  ipma_obj,
  show_labels = TRUE,
  quadrant_colors = c(
    "Concentrate here" = yougov_colors[["Red 1"]],
    "Keep up the good work" = yougov_colors[["Purple 1"]],
    "Possible overkill" = yougov_colors[["Teal 1"]],
    "Low priority" = yougov_colors[["Blue 1"]]
  ),
  geom_point_size = 6
) {
  # Extract data used in model
  data <- insight::get_data(model, source = "mf")
  predictor_labels <- ya_get_predictor_labels(model) |>
    dplyr::mutate(predictor_nr = dplyr::row_number()) |>
    dplyr::relocate(predictor_nr, .after = predictor)

  # Check wheter data is labelled and has variable/value labels
  if (!kda_data_is_haven_labelled(data)) {
    cli::cli_abort(
      "Data used in the model does not have complete haven labels."
    )
  }

  # Data for plot
  d_plot <- ipma_obj$out |>
    dplyr::left_join(predictor_labels, by = "predictor")

  # Create scatter plot
  p_plot <- d_plot |>
    ggplot2::ggplot(ggplot2::aes(x = Importance_Ratio, y = Performance_Ratio)) +
    ggplot2::geom_vline(
      xintercept = ipma_obj$means$Importance_Ratio_Mean,
      linetype = "solid",
      color = "darkgrey"
    ) +
    ggplot2::geom_hline(
      yintercept = ipma_obj$means$Performance_Ratio_Mean,
      linetype = "solid",
      color = "darkgrey"
    ) +
    {
      if (show_labels) {
        ggrepel::geom_label_repel(
          ggplot2::aes(label = stringr::str_wrap(label, width = 30)),
          size = 3,
          box.padding = 0.5,
          point.padding = 0.5,
          min.segment.length = 0,
          show.legend = FALSE
        )
      }
    } +
    ggplot2::geom_point(
      ggplot2::aes(color = recommendation),
      size = geom_point_size
    ) +
    ggplot2::geom_text(
      ggplot2::aes(label = predictor_nr),
      size = geom_point_size - 2,
      color = "white"
    ) +
    ggplot2::scale_x_continuous(labels = scales::label_percent()) +
    ggplot2::scale_y_continuous(labels = scales::label_percent()) +
    ggplot2::scale_color_manual(
      values = quadrant_colors,
      name = "Recommendation"
    ) +
    ggplot2::labs(
      title = "Importance-Performance Matrix Analysis (IPMA)",
      subtitle = paste0(
        "Mean Importance = ",
        ya_format_numeric(ipma_obj$means$Importance_Ratio_Mean * 100),
        "%; ",
        "Mean Performance = ",
        ya_format_numeric(ipma_obj$means$Performance_Ratio_Mean * 100),
        "%; ",
        "R\u00b2 = ",
        ya_format_numeric(performance::r2(model)$R2 * 100),
        "%; N = ",
        nrow(data)
      ),
      caption = paste0(
        "Grey lines represent mean Importance and Performance which define the quadrants of the IPMA plot.\n",
        "Outcome: ",
        data[[insight::find_response(model)]] |>
          sjlabelled::get_label() |>
          stringr::str_wrap(width = 80)
      ),
      x = paste0(
        "Importance (% Contribution to ",
        attr(ipma_obj$out, "importance_type"),
        ")"
      ),
      y = "Performance (% of Maximum Possible Score)"
    ) +
    ggplot2::theme_classic() +
    ggplot2::theme(legend.position = "bottom")

  # Select only relevant data for output
  d <- d_plot |>
    dplyr::select(
      predictor_nr,
      predictor,
      label,
      recommendation,
      dplyr::starts_with("Importance"),
      dplyr::starts_with("Performance")
    )

  return(list(
    d = d,
    p = p_plot
  ))
}

# ---- KDA Main Function -------------------------------------------------------

#' Key Driver Analysis (KDA)
#'
#' @description
#' Runs a complete Key Driver Analysis: fits a regression model of the
#' outcome on the predictors (drivers), computes the importance and the
#' performance of each predictor, combines them into an
#' Importance-Performance Matrix Analysis (IPMA) and creates all plots. This
#' is the main function of the KDA module; the steps are also available as
#' separate functions (see "Details").
#'
#' @details
#' The analysis consists of the following steps:
#'
#' 1. **Model.** If `data`, `outcome` and `predictors` are supplied, a linear
#'    regression model ([stats::lm()]) is fitted, or a logistic regression model
#'    ([stats::glm()] with `family = binomial()`) if the outcome has exactly two distinct
#'    values (which must then be coded 0 and 1). Alternatively, an already
#'    fitted model can be supplied with `model`. The coefficients are shown
#'    in a forest plot ([kda_forestPlot()]).
#' 2. **Diagnostics** (optional, `diagnostics = TRUE`). The correlations
#'    between all variables of the model ([eda_correlation()]) and the
#'    checks of the model assumptions ([performance::check_model()]).
#' 3. **Importance** of each predictor, with the method chosen by
#'    `importance_method`:
#'    * `"auto"` (default): dominance analysis for models with up to 15
#'      predictors, Johnson's relative weights for more predictors.
#'    * `"domir"`: dominance analysis ([kda_importance_domir()]), the most
#'      accurate decomposition of \eqn{R^2}, but slow for many predictors.
#'    * `"jrw"`: Johnson's relative weights ([kda_importance_jrw()]), a fast
#'      approximation of dominance analysis.
#'    * `"sumOfCoefficients"`: absolute standardized coefficients
#'      ([kda_importance_sumOfCoefficients()]); does not account for
#'      correlated predictors.
#' 4. **Performance** of each predictor: its mean rescaled to the range of
#'    its value labels ([kda_performance()]).
#' 5. **IPMA**: each predictor is assigned to a quadrant by comparing its
#'    importance and performance with the mean importance and performance
#'    ([kda_ipma()], [kda_ipma_scatterPlot()]).
#'
#' All variables of the model must be haven-labelled with a variable label
#' and value labels (e.g. read with [haven::read_sav()]), as the labels are
#' used in the plots and the value labels define the range of the scales.
#' If `data` is supplied, *all* of its columns must be haven-labelled, so
#' select the outcome and predictors first. Missing values are excluded
#' listwise by [stats::lm()]/[stats::glm()]; use [kda_regression_with_imputation()] to
#' impute them instead.
#'
#' For a guided workflow including the export to PowerPoint, see
#' [kda_interactive_workflow()] and `vignette("kda", package =
#' "YouAnalyser")`.
#'
#' @param data A data frame with the outcome and the predictors, all
#'   haven-labelled. Required unless `model` is supplied.
#' @param outcome A single string: the name of the outcome variable.
#'   Required unless `model` is supplied.
#' @param predictors A character vector with the names of the predictors.
#'   Required unless `model` is supplied.
#' @param model A fitted linear ([stats::lm()]) or logistic ([stats::glm()] with
#'   `family = binomial()`) regression model, fitted on haven-labelled data. If
#'   supplied, `data`, `outcome` and `predictors` are ignored for the model
#'   (but `data` is still checked for labels if supplied).
#' @param diagnostics Logical. Whether to compute the model diagnostics
#'   (correlation matrix and [performance::check_model()]). Defaults to
#'   `FALSE`. See [performance::check_model()] and the
#'   [performance documentation](https://easystats.github.io/performance/articles/check_model.html)
#'   for the interpretation of the checks and possible solutions.
#' @param importance_method The importance measure: one of `"auto"`
#'   (default), `"domir"`, `"jrw"` or `"sumOfCoefficients"` (see "Details").
#' @param importance_barPlot_args A list of further arguments passed to
#'   [kda_importance_barPlot()], e.g. `list(color = "black")`.
#' @param performance_barPlot_args A list of further arguments passed to
#'   [kda_performance_barPlot()].
#' @param ipma_scatterPlot_args A list of further arguments passed to
#'   [kda_ipma_scatterPlot()], e.g. `list(show_labels = FALSE)`.
#'
#' @returns A list with the elements:
#'   * `model`: list with the fitted `model` and its `parameters` (the
#'     parameters table of [parameters::model_parameters()] with the
#'     variable label of each predictor in `Label`).
#'   * `importance`: the importance object (see [kda_importance_domir()],
#'     [kda_importance_jrw()] or [kda_importance_sumOfCoefficients()]).
#'   * `performance`: the performance object (see [kda_performance()]).
#'   * `ipma`: the IPMA object (see [kda_ipma()]).
#'   * `plots`: list of the plots, each a list with the plot data `d` and
#'     the ggplot2 object `p`:
#'     * `diagnostics_correlation`: correlation matrix ([eda_correlation()];
#'       `NULL` unless `diagnostics = TRUE`).
#'     * `diagnostics_model`: the output of [performance::check_model()],
#'       which can be plotted with [plot()] (`NULL` unless
#'       `diagnostics = TRUE`).
#'     * `model_forestPlot`: forest plot of the coefficients
#'       ([kda_forestPlot()]).
#'     * `importance_barPlot`: bar plot of the importance
#'       ([kda_importance_barPlot()]).
#'     * `performance_barPlot`: bar plot of the performance
#'       ([kda_performance_barPlot()]).
#'     * `ipma_scatterPlot`: IPMA scatter plot ([kda_ipma_scatterPlot()]),
#'       the main output.
#'
#' @family key driver analysis
#' @export
#' @examples
#' kda <- kda_regression(
#'   bkw_processed,
#'   outcome = "F600",
#'   predictors = c("F800_1", "F800_2", "F800_3", "F800_4", "F800_5")
#' )
#' kda$plots$ipma_scatterPlot$p
#' kda$ipma$out
#'
#' # All 14 predictors with Johnson's relative weights and model diagnostics
#' kda_all <- kda_regression(
#'   bkw_processed,
#'   outcome = "F600",
#'   predictors = paste0("F800_", 1:14),
#'   importance_method = "jrw",
#'   diagnostics = TRUE,
#'   ipma_scatterPlot_args = list(show_labels = FALSE)
#' )
#' kda_all$plots$importance_barPlot$p
#'
#' # Binary outcome (logistic regression)
#' kda_bin <- kda_regression(
#'   bkw_bin_outcome,
#'   outcome = "F600",
#'   predictors = c("F800_1", "F800_2", "F800_3")
#' )
#' kda_bin$plots$model_forestPlot$p
#'
#' # Supply a fitted model
#' m <- lm(F600 ~ F800_1 + F800_2 + F800_3, data = bkw_processed)
#' kda_regression(model = m)$importance$out
kda_regression <- function(
  data = NULL,
  outcome = NULL,
  predictors = NULL,
  model = NULL,
  diagnostics = FALSE,
  importance_method = "auto",
  importance_barPlot_args = list(),
  performance_barPlot_args = list(),
  ipma_scatterPlot_args = list()
) {
  # ---- 1. Preparation ----

  if (
    is.null(model) && (is.null(data) || is.null(outcome) || is.null(predictors))
  ) {
    cli::cli_abort(
      c(
        "Insufficient arguments provided.",
        "i" = "Either {.arg model} or all of {.arg data}, {.arg outcome}, and {.arg predictors} must be supplied.",
        "x" = "{.arg model} is {.val NULL} and one or more of {.arg data}, {.arg outcome}, {.arg predictors} is missing."
      )
    )
  }

  if (!is.null(data)) {
    non_labelled_vars <- names(data)[!purrr::map_lgl(data, haven::is.labelled)]

    if (length(non_labelled_vars) > 0) {
      cli::cli_abort(c(
        "{.arg data} needs to be in {.fn haven::labelled} format.",
        "x" = "The following variable{?s} {?is/are} not in this format: {.val {non_labelled_vars}}"
      ))
    }
  }

  # Get or define model
  if (!is.null(model)) {
    model <- model
  } else {
    formula_obj <- kda_formula(outcome, predictors)
    model <- kda_model_reg(data, formula_obj)
  }

  # Get model information
  m_data <- insight::get_data(model, source = "mf")

  # ---- 2. Inspect Model Results ----

  m_parameters <- parameters::model_parameters(model) |>
    dplyr::left_join(
      ya_get_predictor_labels(model),
      by = c("Parameter" = "predictor")
    ) |>
    dplyr::select(-label_withPred) |>
    dplyr::select(Parameter, Label = label, dplyr::everything())

  p_forestPlot <- kda_forestPlot(model)

  model_obj = list(
    model = model,
    parameters = m_parameters
  )

  # ---- 3. Model Diagnostics ----

  # Define model diagnostics if requested
  if (diagnostics) {
    p_correlation <- eda_correlation(
      data = m_data,
      correlation_type = "auto"
    )
    p_model_diagnostics <- performance::check_model(model)
    diagnostics_correlation <- p_correlation
    diagnostics_model <- p_model_diagnostics
    diagnostics_model$p <- diagnostics_model
  } else {
    diagnostics_correlation <- NULL
    diagnostics_model <- NULL
  }

  # ---- 4. Variable Importance & Performance ----

  # Importance
  imp_obj <- if (importance_method == "auto") {
    if (ncol(insight::get_predictors(model)) <= 15) {
      kda_importance_domir(model)
    } else {
      kda_importance_jrw(model)
    }
  } else if (importance_method == "domir") {
    kda_importance_domir(model)
  } else if (importance_method == "jrw") {
    kda_importance_jrw(model)
  } else if (importance_method == "sumOfCoefficients") {
    kda_importance_sumOfCoefficients(model)
  } else {
    cli::cli_abort(
      c(
        "Invalid {.arg importance_method}: {.val {importance_method}}.",
        "i" = "Must be one of {.val auto}, {.val domir}, {.val jrw}, {.val sumOfCoefficients}."
      )
    )
  }
  p_imp <-
    do.call(
      kda_importance_barPlot,
      c(list(model = model, importance_obj = imp_obj), importance_barPlot_args)
    )

  # Performance
  perf_obj <- kda_performance(model)
  p_perf <- do.call(
    kda_performance_barPlot,
    c(list(model = model, performance_obj = perf_obj), performance_barPlot_args)
  )

  # ---- 5. Importance-Performance Matrix Analysis ----

  ipma_obj <- kda_ipma(imp_obj, perf_obj)
  p_ipma <- do.call(
    kda_ipma_scatterPlot,
    c(list(model = model, ipma_obj = ipma_obj), ipma_scatterPlot_args)
  )

  return(list(
    model = model_obj,
    importance = imp_obj,
    performance = perf_obj,
    ipma = ipma_obj,
    plots = list(
      diagnostics_correlation = diagnostics_correlation,
      diagnostics_model = diagnostics_model,
      model_forestPlot = p_forestPlot,
      importance_barPlot = p_imp,
      performance_barPlot = p_perf,
      ipma_scatterPlot = p_ipma
    )
  ))
}

#' Interactive KDA workflow in the console
#'
#' @description
#' Guides the user through a complete Key Driver Analysis in the console:
#' data import, exploratory data analysis (EDA) with checks of the data,
#' [kda_regression()] (or [kda_regression_with_imputation()] if the data has
#' missing values), checks of the results, export of all plots and,
#' optionally, the preparation of the PowerPoint report. The function is
#' meant to be run from the template script of a KDA project created with
#' `ya_setup_folder_structure(template = "kda")`, with the working directory
#' set to the project folder.
#'
#' @details
#' The workflow consists of the following steps:
#'
#' 1. **Import.** The SPSS file is copied to `./01_input/data/raw/` and read
#'    with [haven::read_sav()] (user-defined missing values become `NA`).
#'    Only `outcome` and `predictors` are kept.
#' 2. **EDA.** [eda_summary()] opens a summary of the data in the browser and
#'    [eda_correlation()] shows the correlation matrix as an image. The
#'    workflow stops with an error if a predictor correlates negatively with
#'    the outcome. If the data has missing values, the number of missing
#'    values per variable and of affected respondents is reported, together
#'    with a warning that the workflow relies on a thorough inspection of the
#'    data and that the missing values (also in the outcome) will be imputed;
#'    variables with more than 20% missing values are flagged in red. You are
#'    then asked to confirm that the data is fine (no unexpected values such
#'    as `99`, only genuine missing values, all predictors positively
#'    correlated with the outcome).
#' 3. **KDA.** Without missing values, [kda_regression()] is run with
#'    `diagnostics = TRUE`. With missing values,
#'    [kda_regression_with_imputation()] is run with 100 imputations
#'    (predictive mean matching, seed 123) and the results are aggregated
#'    with the median; this takes several minutes. The \eqn{R^2} of the
#'    model (with imputation: the median across the imputed datasets) is
#'    reported with a rating (low < 0.2, moderate < 0.4, high), and
#'    significant negative coefficients (with imputation: pooled with
#'    Rubin's rules) are flagged.
#' 4. **Export.** All plots are saved as JPEG files (30 x 20 cm, named by their
#'    names in `plots`, see [ya_save_plot()]) to `./03_output/plots/` (with imputation also the missing data pattern,
#'    `missings_pattern.jpeg`), and the IPMA plot is printed.
#' 5. **PowerPoint** (optional, `preparePPTX = TRUE`). You are asked for a
#'    file name; the IPMA data is written to `./03_output/data/<name>.xlsx`
#'    ([kda_save_data_for_chart()]) and the PowerPoint template is copied to
#'    `./03_output/reports/<name>.pptx` ([kda_copy_pptx_template()]).
#'
#' The function requires an interactive session ([utils::menu()] and
#' [readline()]). The console output of a complete run, with and without
#' missing values, is shown in `vignette("kda", package = "YouAnalyser")`.
#'
#' @param path_to_data A single string: the path to the SPSS data file
#'   (`.sav`). The file is copied into the project folder and read from
#'   there.
#' @param outcome A single string: the name of the outcome variable.
#' @param predictors A character vector with the names of the predictors.
#' @param preparePPTX Logical. Whether to prepare the PowerPoint report (step
#'   5). Defaults to `FALSE`.
#' @inheritParams kda_regression
#'
#' @returns `NULL`, invisibly. Called for its side effects: the messages and
#'   checks in the console and the files saved to the project folder.
#'
#' @family key driver analysis
#' @export
#' @examplesIf interactive()
#' # Set up a KDA project in a temporary folder
#' ya_setup_folder_structure("my_kda", base_path = tempdir(), template = "kda")
#' project <- file.path(tempdir(), "my_kda")
#'
#' # Write example data as SPSS file
#' path_sav <- file.path(tempdir(), "bkw.sav")
#' haven::write_sav(bkw_processed, path_sav)
#'
#' # Run the workflow from the project folder
#' old_wd <- setwd(project)
#' kda_interactive_workflow(
#'   path_to_data = path_sav,
#'   outcome = "F600",
#'   predictors = c("F800_1", "F800_2", "F800_3", "F800_4", "F800_5"),
#'   preparePPTX = TRUE
#' )
#' setwd(old_wd)
kda_interactive_workflow <- function(
  path_to_data,
  outcome,
  predictors,
  preparePPTX = FALSE,
  importance_method = "auto"
) {
  #---- 1. Project Setup and Read in Data --------------------------------------

  # Check that path_to_data is a single non-missing string
  if (
    !is.character(path_to_data) ||
      length(path_to_data) != 1L ||
      is.na(path_to_data)
  ) {
    cli::cli_abort(
      c(
        "{.arg path_to_data} must be a single non-missing string.",
        "x" = "Received type {.val {typeof(path_to_data)}} with length {.val {length(path_to_data)}}."
      )
    )
  }

  # Check that a valid .sav file is provided
  is_sav_file <- tolower(fs::path_ext(path_to_data)) == "sav"
  if (!is_sav_file) {
    cli::cli_abort(
      c(
        "Invalid input file type.",
        "x" = "{.arg path_to_data} must point to an SPSS file ending in {.val .sav}.",
        "i" = "Received: {.path {path_to_data}}"
      )
    )
  }

  # Copy raw data to project folder
  new_path_to_data <- fs::path(
    ".",
    "01_input",
    "data",
    "raw",
    basename(path_to_data)
  )
  fs::file_copy(
    path = path_to_data,
    new_path = new_path_to_data,
    overwrite = TRUE
  )

  # Read in data, select only outcome and predictors
  data <- haven::read_sav(new_path_to_data) |>
    dplyr::select(
      dplyr::all_of(outcome),
      dplyr::all_of(predictors)
    )

  #---- 2. EDA -----------------------------------------------------------------

  cli::cli_h1("Exploratory Data Analysis (EDA)")

  # Summary
  eda_summary(data, console_output = FALSE)

  # Correlation matrix
  eda_corrs <- eda_correlation(data)
  tmp_file <- tempfile(fileext = ".jpeg")
  ya_save_plot(
    plot = eda_corrs$p,
    file_path = tmp_file,
    width = 30,
    height = 20,
    verbose = FALSE
  )
  kda_workflow_open_file(tmp_file)

  # Systematic checking
  cols_with_missing <- names(data)[vapply(data, \(x) any(is.na(x)), logical(1))]
  has_missings <- length(cols_with_missing) > 0L
  if (has_missings) {
    kda_workflow_report_missings(
      data = data,
      outcome = outcome,
      cols_with_missing = cols_with_missing
    )
  }
  cols_with_negative_corr <- eda_corrs$d |>
    dplyr::filter(Parameter1 == outcome) |>
    dplyr::filter(r < 0) |>
    dplyr::pull(Parameter2)
  if (!length(cols_with_negative_corr) == 0L) {
    cli::cli_abort(
      c(
        "Negative correlations detected.",
        "i" = "Affected variable{?s}: {.val {cols_with_negative_corr}}"
      )
    )
  }

  # Interactive checking
  cli::cli_text("")
  cli::cli_div(
    theme = list(
      .alert = list(color = "blue"),
      li = list(color = "blue")
    )
  )
  cli::cli_alert_info(
    "Check the data summary (browser) and correlation matrix (picture) and confirm the following:"
  )
  cli::cli_ol(
    items = c(
      if (has_missings) {
        "Are there no unexpected values (e.g., values like {.val 99}), and are all missing values genuine missing values that may be imputed?"
      } else {
        "Are there no unexpected values (e.g., values like {.val 99}) and no missing values in the data?"
      },
      "Are all predictors positively correlated with the outcome variable? (bottom row in correlation matrix)"
    )
  )
  cli::cli_end()

  # Ask for confirmation
  run_kda <- kda_workflow_ask_menu(
    choices = c("Yes!", "No, I need to work on my data again."),
    title = "\nCould you confirm the above points? Are you ready to run the KDA?"
  )

  if (run_kda == 2L) {
    cli::cli_abort("KDA canceled by user.")
  }

  if (run_kda == 0L) {
    cli::cli_abort("No option selected. KDA canceled.")
  }

  #---- 3. KDA -----------------------------------------------------------------

  if (has_missings) {
    cli::cli_h1("Key Driver Analysis (KDA) with multiple imputation")
    cli::cli_div(theme = list(.bullet = list(color = "blue")))
    cli::cli_bullets(
      c(
        "i" = "Your data has missing values, so {.strong {.fun kda_regression_with_imputation}} is run instead of {.fun kda_regression}.",
        " " = "Imputation: {.strong m = 100} imputed datasets, predictive mean matching ({.val pmm}), seed 123.",
        " " = "Aggregation of importance, performance and R\u00b2 across the imputed datasets: {.strong median}.",
        " " = "Coefficients: pooled across the imputed datasets with Rubin's rules.",
        "!" = "This may take several minutes. Please be patient..."
      )
    )
    cli::cli_end()

    # Perform Key Driver Analysis with multiple imputation
    kda <- kda_regression_with_imputation(
      data = data,
      outcome = outcome,
      predictors = predictors,
      imputation_args = list(
        m = 100,
        method = "pmm",
        seed = 123,
        printFlag = FALSE
      ),
      importance_method = importance_method,
      show_progress = TRUE,
      imputation_aggregation_function = "median"
    )

    cli::cli_alert_success(
      "KDA with multiple imputation (m = 100) completed successfully!"
    )

    r2_value <- kda$model$r2_aggregated
    r2_text <- "R\u00b2 (median across the 100 imputed datasets)"
  } else {
    cli::cli_h1("Key Driver Analysis (KDA)")
    cli::cli_alert_info("Running {.fun kda_regression} with default settings...")

    # Perform Key Driver Analysis
    kda <- kda_regression(
      data = data,
      outcome = outcome,
      predictors = predictors,
      diagnostics = TRUE,
      importance_method = importance_method
    )

    cli::cli_alert_success("KDA completed successfully!")

    print(performance::r2(kda$model$model))
    r2_value <- kda_r2_value(kda$model$model)
    r2_text <- "R\u00b2"
  }

  # Systematic checking of KDA results
  kda_workflow_check_r2(r2_value, r2_text = r2_text)
  kda_workflow_check_negative_coefficients(
    kda$model$parameters,
    pooled = has_missings
  )

  # Save plots
  cli::cli_alert_info(
    "Saving all created plots ..."
  )

  suppressMessages(
    ya_save_plot(
      plot = kda$plots,
      file_path = "./03_output/plots",
      width = 30,
      height = 20,
      verbose = FALSE
    )
  )

  # Missing data pattern (base R plot of mice::md.pattern())
  if (has_missings) {
    grDevices::jpeg(
      filename = "./03_output/plots/missings_pattern.jpeg",
      width = 30,
      height = 20,
      units = "cm",
      res = 300
    )
    utils::capture.output(kda$imputation_objects$missings_pattern())
    invisible(grDevices::dev.off())
  }

  cli::cli_alert_success(
    "All plots saved successfully to the folder {.path ./03_output/plots}!"
  )

  # Inspect the Importance Performance Matrix Analysis (IPMA) plot
  cli::cli_h2("Your Main Output: The IPMA Plot")
  print(kda$plots$ipma_scatterPlot$p)
  cli::cli_alert(
    "Have a look at the IPMA plot in your plots pane, also saved here: {.file ./03_output/plots/ipma_scatterPlot.jpeg}"
  )

  if (preparePPTX) {
    cli::cli_h1("Charting in PowerPoint")
    cli::cli_text()
    cli::cli_text("How would you like to name your PowerPoint Reporting file?")
    cli::cli_text()
    file_name <- kda_workflow_ask_text(
      prompt = "Enter the file name (without extension, no special characters, no spaces): "
    )

    kda_save_data_for_chart(
      ipma_scatterPlot_data = kda$plots$ipma_scatterPlot$d,
      file_path = paste0(
        "./03_output/data/",
        paste0(file_name, ".xlsx")
      )
    )
    kda_copy_pptx_template(
      file_path = paste0(
        "./03_output/reports/",
        paste0(file_name, ".pptx")
      )
    )

    cli::cli_bullets(
      c(
        "v" = "Setup for PowerPoint reporting has been created successfully!",
        "i" = "Open {.file ./03_output/data/{file_name}.xlsx} to copy the data for the IPMA scatter plot into the PowerPoint template.",
        "i" = "Open the PowerPoint template {.file ./03_output/reports/{file_name}.pptx} and paste the data using 'Edit Data' > 'Edit Data in Excel'."
      )
    )
  }

  cli::cli_text()
  cli::cli_div(
    theme = list(
      .alert = list(color = "green")
    )
  )
  cli::cli_alert_success("Workflow completed successfully!")
  cli::cli_end()
  cli::cli_text()
  cli::cli_alert(
    "You can now find all outputs in the {.path ./03_output} folder."
  )
  cli::cli_text()
  cli::cli_rule()

  invisible(NULL)
}

#' User interaction in the interactive KDA workflow
#'
#' Thin wrappers around [utils::menu()], [readline()] and
#' [utils::browseURL()]. They exist so that the user interaction of
#' [kda_interactive_workflow()] can be replaced with
#' [testthat::local_mocked_bindings()], e.g. in the tests and in the KDA
#' vignette, which shows the console output of a complete run.
#'
#' @param choices,title Passed to [utils::menu()].
#' @param prompt Passed to [readline()].
#' @param path Passed to [utils::browseURL()].
#' @returns The value of the wrapped function.
#' @keywords internal
#' @noRd
kda_workflow_ask_menu <- function(choices, title) {
  utils::menu(choices = choices, title = title)
}

#' @rdname kda_workflow_ask_menu
#' @noRd
kda_workflow_ask_text <- function(prompt) {
  readline(prompt = prompt)
}

#' @rdname kda_workflow_ask_menu
#' @noRd
kda_workflow_open_file <- function(path) {
  utils::browseURL(path)
}

#' Report missing values in the interactive KDA workflow
#'
#' Prints the number of missing values per variable and of affected rows,
#' announces the KDA with multiple imputation, warns (orange) that the
#' workflow relies on a thorough EDA, and flags variables with more than
#' `threshold` missing values (red).
#'
#' @param data The data of the workflow (outcome and predictors).
#' @param outcome A single string: the name of the outcome variable.
#' @param cols_with_missing Character vector of the variables with missing
#'   values.
#' @param threshold Proportion of missing values above which a variable is
#'   flagged in red.
#' @returns `NULL`, invisibly.
#' @keywords internal
#' @noRd
kda_workflow_report_missings <- function(
  data,
  outcome,
  cols_with_missing,
  threshold = 0.2
) {
  n_total <- nrow(data)
  n_missing <- vapply(data[cols_with_missing], \(x) sum(is.na(x)), integer(1))
  prop_missing <- n_missing / n_total
  n_rows_missing <- sum(!stats::complete.cases(data))
  fmt_pct <- \(x) paste0(trimws(ya_format_numeric(x * 100)), "%")

  cli::cli_h2("Missing data detected")

  # Missing values per variable
  cli::cli_text("Missing values per variable (N = {n_total}):")
  cli::cli_ul(
    paste0(
      "{.field ", cols_with_missing, "}: ",
      n_missing, " (", fmt_pct(prop_missing), ")"
    )
  )
  cli::cli_text(
    "Respondents with at least one missing value: {.strong {n_rows_missing} of {n_total} ({fmt_pct(n_rows_missing / n_total)})}"
  )
  cli::cli_text()

  # Information on the imputation
  cli::cli_div(theme = list(.bullet = list(color = "blue")))
  cli::cli_bullets(
    c(
      "i" = "The KDA will therefore be run with {.strong {.fun kda_regression_with_imputation}} instead of {.fun kda_regression}:",
      " " = "the missing values are imputed {.strong 100 times} (multiple imputation with {.pkg mice}, predictive mean matching, seed 123),",
      " " = "the KDA is run on each imputed dataset, and the results are aggregated with the median.",
      " " = "This may take several minutes."
    )
  )
  cli::cli_end()
  cli::cli_text()

  # Warning: the workflow relies on a thorough EDA
  outcome_missing <- outcome %in% cols_with_missing
  cli::cli_div(
    theme = list(
      .bullet = list(color = "orange"),
      span.strong = list(color = "orange")
    )
  )
  cli::cli_bullets(
    c(
      "!" = "{.strong IMPORTANT: This workflow assumes that you inspected your data very well during the EDA.}",
      "!" = "Every missing value must be a genuine missing value that may be imputed: answer codes such as {.val 99} or 'don't know' must be set as (user-defined) missing values, and there must be no structural missing values (e.g., questions not asked due to filters).",
      "!" = "Multiple imputation assumes that the values are missing at random (i.e., the missingness can be explained by the observed data).",
      "!" = if (outcome_missing) {
        "The outcome {.field {outcome}} has missing values, which are imputed as well."
      } else {
        "Missing values in the outcome would be imputed as well."
      }
    )
  )
  cli::cli_end()

  # Stronger warning for variables with many missing values
  cols_many_missing <- cols_with_missing[prop_missing > threshold]
  if (length(cols_many_missing) > 0L) {
    cli::cli_text()
    cli::cli_div(
      theme = list(
        .bullet = list(color = "red"),
        span.strong = list(color = "red")
      )
    )
    cli::cli_bullets(
      c(
        "x" = "{.strong More than {threshold * 100}% missing values in {length(cols_many_missing)} variable{?s}: {.field {cols_many_missing}}}",
        "x" = "{cli::qty(length(cols_many_missing))}The results for {?this variable/these variables} depend heavily on the imputation. Check whether {?it/they} should be part of the KDA at all, and interpret {?its/their} results with great caution."
      )
    )
    cli::cli_end()
  }

  invisible(NULL)
}

#' Rate the R-squared in the interactive KDA workflow
#'
#' @param r2_value A single number: the R-squared.
#' @param r2_text A single string: the name of the R-squared in the
#'   messages.
#' @returns `NULL`, invisibly.
#' @keywords internal
#' @noRd
kda_workflow_check_r2 <- function(r2_value, r2_text = "R\u00b2") {
  r2_pct <- ya_format_numeric(r2_value * 100)

  if (r2_value < 0.2) {
    cli::cli_div(theme = list(.bullet = list(color = "red")))
    cli::cli_bullets(
      c(
        "x" = "Low {r2_text} detected (R\u00b2 < 0.2): {r2_pct}% of variance explained.",
        "i" = "Consider reviewing your model specification, adding relevant predictors, or checking for data quality issues."
      )
    )
  } else if (r2_value < 0.4) {
    cli::cli_div(theme = list(.bullet = list(color = "orange")))
    cli::cli_bullets(
      c(
        ">" = "Moderate {r2_text} detected (0.2 \u2264 R\u00b2 < 0.4): {r2_pct}% of variance explained.",
        "i" = "While this is not necessarily a problem, consider whether additional predictors or model adjustments could improve the explanatory power."
      )
    )
  } else {
    cli::cli_div(theme = list(.bullet = list(color = "green")))
    cli::cli_bullets(
      c(
        "v" = "High {r2_text} detected (R\u00b2 \u2265 0.4): {r2_pct}% of variance explained.",
        "i" = "This suggests that your model is capturing a substantial portion of the variance in the outcome variable."
      )
    )
  }
  cli::cli_end()

  invisible(NULL)
}

#' Flag significant negative coefficients in the interactive KDA workflow
#'
#' @param parameters A parameters table with the columns `Parameter`,
#'   `Coefficient` and `p` (e.g. `kda$model$parameters`).
#' @param pooled Logical. Whether the coefficients are pooled across imputed
#'   datasets (only changes the message).
#' @returns `NULL`, invisibly.
#' @keywords internal
#' @noRd
kda_workflow_check_negative_coefficients <- function(parameters, pooled = FALSE) {
  negative_sig_coeffs <- parameters |>
    dplyr::filter(Parameter != "(Intercept)") |>
    dplyr::filter(Coefficient < 0, p < 0.05) |>
    dplyr::pull(Parameter)

  if (length(negative_sig_coeffs) > 0L) {
    coeff_text <- if (pooled) {
      "(pooled across the imputed datasets) "
    } else {
      ""
    }
    cli::cli_div(theme = list(.bullet = list(color = "orange")))
    cli::cli_bullets(
      c(
        # qty(): {?s} is followed by two values, cli cannot choose one itself
        "!" = "{cli::qty(length(negative_sig_coeffs))}Statistically significant negative coefficient{?s} {coeff_text}detected: {.val {negative_sig_coeffs}}",
        "i" = "If simple correlations were positive, this might indicate suppression effects or multicollinearity.",
        "i" = "The importance methods {.val domir} and {.val jrw} (used by the default {.code importance_method = \"auto\"}) can help mitigate this issue.",
        ">" = "After the creation of plots, check {.file ./03_output/plots/model_forestPlot.jpeg} for a visual representation of the coefficients and their confidence intervals."
      )
    )
    cli::cli_end()
  }

  invisible(NULL)
}


#' Key Driver Analysis with multiple imputation of missing values
#'
#' @description
#' Runs a Key Driver Analysis like [kda_regression()] on data with missing
#' values. Instead of excluding respondents with missing values, the missing
#' values are imputed several times with multiple imputation by chained
#' equations ([mice::mice()], van Buuren & Groothuis-Oudshoorn, 2011), the
#' KDA is run on each imputed dataset, and the importance, performance and
#' IPMA results are aggregated across the imputed datasets.
#'
#' @details
#' The analysis consists of the following steps:
#'
#' 1. **Imputation.** The labels are removed (mice does not handle them),
#'    `data` is imputed `m` times with [mice::mice()] (by default 100 times
#'    with predictive mean matching, which only imputes values observed in
#'    the data), and the labels are restored on the completed datasets.
#'    *All* columns of `data` are imputed and used to predict the missing
#'    values, so `data` should only contain the outcome, the predictors and
#'    optionally further variables that help to predict the missing values.
#' 2. **KDA per imputed dataset.** On each completed dataset, the model is
#'    fitted ([stats::lm()], or [stats::glm()] with `family = binomial()` if the outcome has
#'    exactly two distinct values), and the importance
#'    (`importance_method`, as in [kda_regression()]), the performance
#'    ([kda_performance()]) and the IPMA ([kda_ipma()]) are computed.
#' 3. **Aggregation.** For each predictor, the `Importance_*` and
#'    `Performance_*` columns are aggregated across the imputed datasets
#'    with `imputation_aggregation_function` (by default the median, which
#'    is robust to single extreme imputations). The quadrants of the IPMA are
#'    then determined from the aggregated importance and performance ratios.
#' 4. **Pooling of the coefficients.** The regression models of all imputed
#'    datasets are pooled with Rubin's rules
#'    ([parameters::pool_parameters()]): the pooled coefficients, confidence
#'    intervals and p-values account for the uncertainty due to the
#'    imputation. The \eqn{R^2} of the models (Tjur's \eqn{R^2} for logistic
#'    regression models) is aggregated with `imputation_aggregation_function`.
#' 5. **Plots.** The importance and performance bar plots and the IPMA
#'    scatter plot are created from the aggregated results, the forest plot
#'    from the pooled coefficients. Labels and the number of respondents in
#'    the subtitles are taken from the model fitted on the first imputed
#'    dataset; the \eqn{R^2} in the subtitle of the forest plot is the
#'    aggregated \eqn{R^2}. Two diagnostic plots show the distribution of
#'    the importance and performance ratios of each predictor across the
#'    imputed datasets: wide distributions indicate that the results depend
#'    on the imputation. The correlation matrix ([eda_correlation()]) shows
#'    Pearson correlations of the original (not imputed) data with pairwise
#'    deletion of missing values.
#'
#' Unlike [kda_regression()], all plots are always created and there is no
#' `diagnostics_model` ([performance::check_model()]): checking the
#' assumptions of the models of all imputed datasets is not meaningful, and
#' the model of a single imputed dataset would be arbitrary.
#'
#' Note that the aggregated ranks (`Importance_Rank`, `Performance_Rank`)
#' are aggregated like the other columns and may therefore not be whole
#' numbers. All columns of `data` must be haven-labelled.
#'
#' @param data A data frame with missing values, containing the outcome and
#'   the predictors, all haven-labelled. Required; all of its columns are
#'   used for the imputation.
#' @param outcome A single string: the name of the outcome variable.
#'   Required unless `model` is supplied.
#' @param predictors A character vector with the names of the predictors.
#'   Required unless `model` is supplied.
#' @param model A fitted regression model whose formula is used instead of
#'   `outcome` and `predictors`. Only the formula is used: the model is
#'   refitted on each imputed dataset (as [stats::lm()] or logistic [stats::glm()],
#'   depending on the outcome).
#' @param imputation_args A list of arguments passed to [mice::mice()].
#'   Defaults to `list(m = 100, method = "pmm", seed = 123, printFlag =
#'   FALSE)`: 100 imputations with predictive mean matching, a seed of 123
#'   for reproducibility, and no printed iteration history. A supplied list
#'   replaces the default list as a whole, so include `m` and `seed`.
#' @param importance_method The importance measure: one of `"auto"`
#'   (default), `"domir"`, `"jrw"` or `"sumOfCoefficients"` (see
#'   [kda_regression()]).
#' @param show_progress Logical. Whether to show progress bars while the
#'   importance, performance and IPMA are computed on the imputed datasets.
#'   Defaults to `TRUE`.
#' @param imputation_aggregation_function A single string: the name of the
#'   function used to aggregate the importance, performance and \eqn{R^2}
#'   across the imputed datasets, `"median"` (default) or `"mean"`.
#' @param display_imputation_info Logical. Whether to add the number of rows
#'   with missing values, the number of imputations and the aggregation
#'   function to the subtitles of the plots. Defaults to `TRUE`.
#'
#' @returns A list with the elements:
#'   * `imputation_objects`: list with
#'     * `missings_pattern`: a function without arguments that plots the
#'       missing data pattern of `data` ([mice::md.pattern()]).
#'     * `imp`: the `mids` object of [mice::mice()].
#'     * `cpl`: tibble with all completed datasets in long format (with the
#'       columns `.imp` and `.id`), labelled.
#'     * `res_grid`: tibble with one row per imputed dataset (`.imp`) and
#'       list columns with the completed `data`, the fitted `model`, and the
#'       importance (`imp_obj`), performance (`perf_obj`) and IPMA
#'       (`ipma_obj`) objects.
#'   * `model`: list with
#'     * `models`: list of the fitted models, one per imputed dataset.
#'     * `parameters`: the pooled parameters table of
#'       [parameters::pool_parameters()] with the variable label of each
#'       predictor in `Label` (same layout as in [kda_regression()]).
#'     * `r2`: tibble with the \eqn{R^2} of each imputed dataset (`.imp`,
#'       `R2`).
#'     * `r2_aggregated`: the \eqn{R^2} aggregated with
#'       `imputation_aggregation_function`.
#'   * `importance`: list with `out`, the aggregated importance per
#'     predictor (attribute `importance_type` as in the importance object),
#'     and `data_long`, the importance of each predictor in each imputed
#'     dataset.
#'   * `performance`: list with `out`, the aggregated performance per
#'     predictor, and `data_long`, the performance of each predictor in each
#'     imputed dataset.
#'   * `ipma`: list with `out`, the aggregated importance and performance
#'     with the `recommendation`, `data_long`, and `means`, the mean
#'     importance and performance ratios that define the quadrants (as in
#'     [kda_ipma()]).
#'   * `plots`: list of the plots, each a list with the plot data `d` and the
#'     ggplot2 object `p` (as in [kda_regression()]):
#'     * `diagnostics_correlation`: correlation matrix of the original data
#'       ([eda_correlation()]).
#'     * `diagnostics_importance`, `diagnostics_performance`: distribution of
#'       the importance and performance ratios of each predictor across the
#'       imputed datasets.
#'     * `model_forestPlot`: forest plot of the pooled coefficients (see
#'       [kda_forestPlot()]).
#'     * `importance_barPlot`, `performance_barPlot`, `ipma_scatterPlot`:
#'       see [kda_importance_barPlot()], [kda_performance_barPlot()] and
#'       [kda_ipma_scatterPlot()].
#'
#' @references
#' van Buuren, S. and Groothuis-Oudshoorn, K. (2011). mice: Multivariate
#' imputation by chained equations in R. *Journal of Statistical Software,
#' 45*(3), 1-67. \doi{10.18637/jss.v045.i03}
#'
#' @family key driver analysis
#' @export
#' @examples
#' d <- bkw_missings[, c("F600", "F800_1", "F800_2", "F800_3", "F800_4", "F800_5")]
#'
#' # 5 imputations to keep the example fast; use more (e.g. the default 100)
#' # in practice
#' kda_imp <- kda_regression_with_imputation(
#'   d,
#'   outcome = "F600",
#'   predictors = c("F800_1", "F800_2", "F800_3", "F800_4", "F800_5"),
#'   imputation_args = list(m = 5, method = "pmm", seed = 123, printFlag = FALSE),
#'   show_progress = FALSE
#' )
#' kda_imp$plots$ipma_scatterPlot$p
#' kda_imp$plots$model_forestPlot$p
#' kda_imp$plots$diagnostics_importance$p
#' kda_imp$model$parameters
#' kda_imp$ipma$out
kda_regression_with_imputation <- function(
  data,
  outcome = NULL,
  predictors = NULL,
  model = NULL,
  imputation_args = list(
    m = 100,
    method = "pmm",
    seed = 123,
    printFlag = FALSE
  ),
  importance_method = "auto",
  show_progress = TRUE,
  imputation_aggregation_function = "median",
  display_imputation_info = TRUE
) {
  # ---- 1. Preparation ----

  if (
    is.null(model) && (is.null(data) || is.null(outcome) || is.null(predictors))
  ) {
    cli::cli_abort(
      c(
        "Insufficient arguments provided.",
        "i" = "Either {.arg model} or all of {.arg data}, {.arg outcome}, and {.arg predictors} must be supplied.",
        "x" = "{.arg model} is {.val NULL} and one or more of {.arg data}, {.arg outcome}, {.arg predictors} is missing."
      )
    )
  }

  if (!is.null(data)) {
    non_labelled_vars <- names(data)[!purrr::map_lgl(data, haven::is.labelled)]

    if (length(non_labelled_vars) > 0) {
      cli::cli_abort(c(
        "{.arg data} needs to be in {.fn haven::labelled} format.",
        "x" = "The following variable{?s} {?is/are} not in this format: {.val {non_labelled_vars}}"
      ))
    }
  }

  if (!importance_method %in% c("auto", "domir", "jrw", "sumOfCoefficients")) {
    cli::cli_abort(c(
      "Invalid {.arg importance_method} provided.",
      "x" = "{.arg importance_method} must be one of 'auto', 'domir', 'jrw', or 'sumOfCoefficients'."
    ))
  }

  #---- 2. Impute Missing Values Using MICE ------------------------------------

  # Check missing data pattern
  missings_pattern <- function() {
    mice::md.pattern(data, plot = TRUE, rotate.names = TRUE)
  }

  # Save labels before imputation
  saved_labels <- data |>
    purrr::map(\(x) {
      list(
        var_label = attr(x, "label", exact = TRUE),
        val_labels = attr(x, "labels", exact = TRUE)
      )
    })

  # Remove labels as mice does not handle them
  data_for_imp <- data |>
    dplyr::mutate(dplyr::across(dplyr::everything(), \(x) {
      x |>
        haven::zap_label() |>
        haven::zap_labels()
    }))

  # Perform imputation using mice
  imp <- do.call(mice::mice, c(list(data = data_for_imp), imputation_args))

  # Get the completed datasets in long format
  cpl <- imp |>
    mice::complete(action = "long", include = FALSE) |>
    tibble::as_tibble()

  # Add backthe varaible labels to the imputed datasets
  cpl <- cpl |>
    dplyr::mutate(
      dplyr::across(
        dplyr::everything(),
        \(x) {
          current_var <- dplyr::cur_column()
          var_info <- saved_labels[[current_var]]

          if (is.null(var_info$val_labels) && is.null(var_info$var_label)) {
            x
          } else {
            haven::labelled(
              x,
              labels = var_info$val_labels,
              label = var_info$var_label
            )
          }
        }
      )
    )

  # Create a grid of imputed datasets
  res_grid <- cpl |>
    dplyr::select(-.id) |>
    tidyr::nest(.by = ".imp")

  #---- 3. Define Models and Functions -----------------------------------------

  # Get or define model
  if (!is.null(model)) {
    formula_obj <- insight::find_formula(model)$conditional
  } else {
    formula_obj <- kda_formula(outcome, predictors)
  }

  # Importance
  f_importance <- function(model) {
    if (importance_method == "auto") {
      if (ncol(insight::get_predictors(model)) <= 15) {
        kda_importance_domir(model)
      } else {
        kda_importance_jrw(model)
      }
    } else if (importance_method == "domir") {
      kda_importance_domir(model)
    } else if (importance_method == "jrw") {
      kda_importance_jrw(model)
    } else if (importance_method == "sumOfCoefficients") {
      kda_importance_sumOfCoefficients(model)
    }
  }

  #----4. Apply KDA Functions to Each Imputed Dataset --------------------------

  # Define progress messages
  prgrbr_importance <- if (show_progress) {
    list(
      name = "Calculating variable importances",
      clear = FALSE
    )
  } else {
    FALSE
  }
  prgrbr_performance <- if (show_progress) {
    list(
      name = "Calculating model performances",
      clear = FALSE
    )
  } else {
    FALSE
  }
  prgrbr_ipma <- if (show_progress) {
    list(
      name = "Creating IPMA objects",
      clear = FALSE
    )
  } else {
    FALSE
  }

  # Apply the model, importance, performance, and IPMA functions to each imputed dataset
  res_grid <- res_grid |>
    dplyr::mutate(
      model = purrr::map(data, \(x) {
        kda_model_reg(x, formula_obj)
      }),
      imp_obj = purrr::map(
        model,
        f_importance,
        .progress = prgrbr_importance
      ),
      perf_obj = purrr::map(
        model,
        kda_performance,
        .progress = prgrbr_performance
      ),
      ipma_obj = purrr::map2(
        imp_obj,
        perf_obj,
        kda_ipma,
        .progress = prgrbr_ipma
      )
    )

  #---- 5. Summarise Grid ------------------------------------------------------

  example_data <- res_grid$data[[1]]
  example_model <- kda_model_reg(data = example_data, formula_obj)

  # Function to summarise objects across imputed datasets
  f_summarizing_objects <- function(
    grid,
    obj,
    summary_function = match.fun(imputation_aggregation_function)
  ) {
    data_long <- purrr::map2_dfr(grid$.imp, grid[[obj]], \(imp, obj) {
      obj$out |>
        dplyr::mutate(.imp = imp) |>
        dplyr::relocate(.imp)
    })
    data_summarized <- data_long |>
      dplyr::summarise(
        dplyr::across(
          dplyr::starts_with("Importance_") |
            dplyr::starts_with("Performance_"),
          summary_function
        ),
        .by = "predictor"
      )
    return(list(
      out = data_summarized,
      data_long = data_long
    ))
  }

  # Summarise importance, performance, and IPMA objects across imputed datasets
  summ_imp_obj <- f_summarizing_objects(res_grid, "imp_obj")
  summ_perf_obj <- f_summarizing_objects(res_grid, "perf_obj")
  summ_ipma_obj <- f_summarizing_objects(res_grid, "ipma_obj")

  # Add infos to importance object
  attr(summ_imp_obj$out, "importance_type") <- attr(
    res_grid$imp_obj[[1]]$out,
    "importance_type"
  )

  # Add infos to ipma object
  summ_ipma_obj$means <- summ_ipma_obj$out |>
    dplyr::summarise(
      Importance_Ratio_Mean = mean(Importance_Ratio),
      Performance_Ratio_Mean = mean(Performance_Ratio)
    )
  summ_ipma_obj$out <- summ_ipma_obj$out |>
    dplyr::mutate(
      recommendation = dplyr::case_when(
        Importance_Ratio >= summ_ipma_obj$means$Importance_Ratio_Mean &
          Performance_Ratio >=
            summ_ipma_obj$means$Performance_Ratio_Mean ~ "Keep up the good work",
        Importance_Ratio >= summ_ipma_obj$means$Importance_Ratio_Mean &
          Performance_Ratio <
            summ_ipma_obj$means$Performance_Ratio_Mean ~ "Concentrate here",
        Importance_Ratio < summ_ipma_obj$means$Importance_Ratio_Mean &
          Performance_Ratio >=
            summ_ipma_obj$means$Performance_Ratio_Mean ~ "Possible overkill",
        Importance_Ratio < summ_ipma_obj$means$Importance_Ratio_Mean &
          Performance_Ratio <
            summ_ipma_obj$means$Performance_Ratio_Mean ~ "Low priority"
      ) |>
        factor(
          levels = c(
            "Low priority",
            "Possible overkill",
            "Keep up the good work",
            "Concentrate here"
          )
        )
    )
  attr(summ_ipma_obj$out, "importance_type") <- attr(
    summ_imp_obj$out,
    "importance_type"
  )

  # Pool the regression models across imputed datasets (Rubin's rules)
  pooled_parameters <- parameters::pool_parameters(res_grid$model)
  pooled_parameters_labelled <- pooled_parameters |>
    dplyr::left_join(
      ya_get_predictor_labels(example_model),
      by = c("Parameter" = "predictor")
    ) |>
    dplyr::select(-label_withPred) |>
    dplyr::select(Parameter, Label = label, dplyr::everything())

  # R2 per imputed dataset, aggregated like importance and performance
  r2_per_imp <- tibble::tibble(
    .imp = res_grid$.imp,
    R2 = purrr::map_dbl(res_grid$model, kda_r2_value)
  )
  r2_aggregated <- match.fun(imputation_aggregation_function)(r2_per_imp$R2)

  model_obj <- list(
    models = res_grid$model,
    parameters = pooled_parameters_labelled,
    r2 = r2_per_imp,
    r2_aggregated = r2_aggregated
  )

  #---- 6. Create Plots --------------------------------------------------------

  n_rows_with_missings <- data |>
    dplyr::filter(dplyr::if_any(dplyr::everything(), \(x) is.na(x))) |>
    nrow()

  subtitle_imputation <- glue::glue(
    "Rows with missing values: {n_rows_with_missings}; Number of imputations: {imputation_args$m}; Imputation aggregation function: {stringr::str_to_title(imputation_aggregation_function)}"
  )

  f_update_subtitle <- function(plot_obj) {
    subtitle_old <- plot_obj$p$labels$subtitle
    subtitle_new <- paste(subtitle_old, subtitle_imputation, sep = "\n")
    plot_obj$p$labels$subtitle <- subtitle_new
    return(plot_obj)
  }

  # Main output plots for importance, performance, and IPMA
  p_imp <- kda_importance_barPlot(example_model, summ_imp_obj)
  p_perf <- kda_performance_barPlot(example_model, summ_perf_obj)
  p_ipma <- kda_ipma_scatterPlot(example_model, summ_ipma_obj)

  # Forest plot of the pooled coefficients
  p_forestPlot <- kda_forestPlot_from_parameters(
    m_params = pooled_parameters,
    model = example_model,
    subtitle = paste0(
      "R\u00b2 (",
      imputation_aggregation_function,
      " across imputations) = ",
      ya_format_numeric(r2_aggregated * 100),
      "%; N = ",
      nrow(example_data),
      "\nCoefficients pooled across imputations with Rubin's rules"
    )
  )

  if (display_imputation_info) {
    p_imp <- f_update_subtitle(p_imp)
    p_perf <- f_update_subtitle(p_perf)
    p_ipma <- f_update_subtitle(p_ipma)
    p_forestPlot <- f_update_subtitle(p_forestPlot)
  }

  # Correlation matrix of the original data (pairwise deletion). Pearson, as
  # correlation_type = "auto" fails on data with missing values.
  p_correlation <- eda_correlation(
    data = data,
    correlation_type = "pearson"
  )

  # Diagnostic plots for imputation: Importance
  d_imp_diag <- ya_get_predictor_labels(example_model) |>
    dplyr::left_join(summ_imp_obj$data_long, by = "predictor") |>
    dplyr::mutate(
      label_withPred = forcats::fct_reorder(label_withPred, Importance_Ratio)
    )
  p_imp_diag <- d_imp_diag |>
    ggplot2::ggplot(ggplot2::aes(x = Importance_Ratio, y = label_withPred)) +
    ggdist::stat_dotsinterval() +
    # ggplot2::geom_boxplot(color = "darkgrey", outlier.shape = NA) +
    # ggplot2::geom_point(
    #   color = "black",
    #   position = ggplot2::position_jitter(width = 0, height = 0.1)
    # ) +
    ggplot2::scale_x_continuous(labels = scales::label_percent()) +
    ggplot2::theme_classic() +
    ggplot2::labs(
      title = "Variance In Predictor Importance Due To Imputation",
      subtitle = subtitle_imputation
    ) +
    ggplot2::theme(
      axis.title.y = ggplot2::element_blank()
    )

  # Diagnostic plots for imputation: Performance
  d_perf_diag <- ya_get_predictor_labels(example_model) |>
    dplyr::left_join(summ_perf_obj$data_long, by = "predictor") |>
    dplyr::mutate(
      label_withPred = forcats::fct_reorder(label_withPred, Performance_Ratio)
    )
  p_perf_diag <- d_perf_diag |>
    ggplot2::ggplot(ggplot2::aes(x = Performance_Ratio, y = label_withPred)) +
    ggdist::stat_dotsinterval() +
    # ggplot2::geom_boxplot(color = "darkgrey", outlier.shape = NA) +
    # ggplot2::geom_point(
    #   color = "black",
    #   position = ggplot2::position_jitter(width = 0, height = 0.1)
    # ) +
    ggplot2::scale_x_continuous(labels = scales::label_percent()) +
    ggplot2::theme_classic() +
    ggplot2::labs(
      title = "Variance In Predictor Performance Due To Imputation",
      subtitle = subtitle_imputation
    ) +
    ggplot2::theme(
      axis.title.y = ggplot2::element_blank()
    )

  #---- RETURN -----------------------------------------------------------------

  return(list(
    imputation_objects = list(
      missings_pattern = missings_pattern,
      imp = imp,
      cpl = cpl,
      res_grid = res_grid
    ),
    model = model_obj,
    importance = summ_imp_obj,
    performance = summ_perf_obj,
    ipma = summ_ipma_obj,
    plots = list(
      diagnostics_correlation = p_correlation,
      diagnostics_importance = list(d = d_imp_diag, p = p_imp_diag),
      diagnostics_performance = list(d = d_perf_diag, p = p_perf_diag),
      model_forestPlot = p_forestPlot,
      importance_barPlot = p_imp,
      performance_barPlot = p_perf,
      ipma_scatterPlot = p_ipma
    )
  ))
}

#' Exploratory data analysis: Summary of data
#'
#' @description
#' Generate a summary table of the data, including variable types, missing values, and basic statistics. The summary is displayed in the browser for easy inspection.
#' Use it as a first look at new data: to check the value ranges, the value
#' labels, unexpected codes (e.g. 99 = "don't know") and the number of
#' missing values per variable.
#'
#' @details
#' Two summaries are created:
#'
#' * **Data frame summary** ([summarytools::dfSummary()]): one row per
#'   variable with its name and variable label, statistics or the frequencies
#'   of its values (with value labels), a small histogram or bar chart, and
#'   the number and share of valid and missing values. It is shown in the
#'   browser (`browser_output = TRUE`) or, if `browser_output = FALSE` and
#'   `console_output = TRUE`, printed in the console.
#' * **Descriptive statistics** ([datawizard::describe_distribution()]),
#'   printed in the console if `console_output = TRUE`: by default the mean,
#'   standard deviation, range, quartiles, skewness, kurtosis and the number
#'   of valid and missing values of each numeric variable. Value labels are
#'   removed first, so labelled variables are treated as numeric.
#'
#' User-defined missing values (e.g. read with
#' `haven::read_sav(path, user_na = TRUE)`) are shown as values in the data
#' frame summary and are included in the descriptive statistics. Recode them
#' to `NA` first (e.g. with [dp_recode_missing()]) to exclude them.
#'
#' @param data A data frame to be inspected.
#' @param variables An optional vector of variable names to include in the inspection. If NULL, all variables are included.
#' @param console_output A logical value indicating whether to print descriptive statistics in the console. Defaults to TRUE.
#' @param browser_output A logical value indicating whether to display the summary table in the browser. Defaults to TRUE.
#' @param describe_distribution_args A list of additional arguments passed to
#'   [datawizard::describe_distribution()]. The default reports the mean, standard
#'   deviation, range, quartiles, skewness and kurtosis. Use e.g.
#'   `list(centrality = "median", indices = c("iqr", "range"))` for the median and
#'   the interquartile range.
#'
#' @returns Called mainly for its side effects (browser and console output).
#'   Invisibly returns a list with the elements:
#'   * `summary`: the data frame summary (class `summarytools`, a data frame),
#'     which can be shown again with `print()` or [summarytools::view()].
#'   * `descriptives`: the descriptive statistics (class
#'     `parameters_distribution`, a data frame), or `NULL` if
#'     `console_output = FALSE`.
#'
#' @family eda
#' @export
#' @examples
#' # Inspect a subset of variables in the console
#' eda_summary(
#'   data = bkw_missings,
#'   variables = c("F600", "F800_1", "F800_2"),
#'   console_output = TRUE,
#'   browser_output = FALSE
#' )
#'
#' # Median and interquartile range instead of mean and standard deviation
#' eda_summary(
#'   data = bkw_missings,
#'   variables = c("F600", "F800_1", "F800_2"),
#'   browser_output = FALSE,
#'   describe_distribution_args = list(centrality = "median", indices = c("iqr", "range"))
#' )
#'
#' @examplesIf interactive()
#' # Summary of all variables in the browser
#' eda_summary(bkw_missings)
eda_summary <- function(
  data,
  variables = NULL,
  console_output = TRUE,
  browser_output = TRUE,
  describe_distribution_args = list(
    indices = c("dispersion", "range", "quartiles", "skewness", "kurtosis")
  )
) {
  if (!is.null(variables)) {
    data <- data[variables]
  }

  # Create summary table
  d_summary <- summarytools::dfSummary(x = data, varnumbers = FALSE)
  d_descriptive <- NULL

  if (browser_output) {
    cli::cli_h3("Data Frame Summary")
    cli::cli_alert_info(
      "Summary table is displayed in the browser. Please check your browser windows or tabs."
    )
    # Display summary table in browser
    summarytools::view(d_summary, method = "browser", silent = TRUE)
  }

  if (console_output) {
    # Print summary table in console
    if (!browser_output) {
      cli::cli_h3("Data Frame Summary")
      print(d_summary)
    }

    # Create descriptive statistics table
    d_descriptive <- do.call(
      datawizard::describe_distribution,
      c(list(x = haven::zap_labels(data)), describe_distribution_args)
    )

    # Print descriptive statistics table in console
    cli::cli_h3("Descriptive Statistics")
    print(d_descriptive)
  }

  invisible(list(summary = d_summary, descriptives = d_descriptive))
}

#' Exploratory data analysis: correlation
#'
#' @description
#' Compute and visualize correlations between variables. Use it to see which
#' variables are related, to find redundant items (very high correlations)
#' and, before a regression such as [kda_regression()], to check the
#' predictors for multicollinearity.
#'
#' @details
#' The correlations are computed with [correlation::correlation()] for all
#' pairs of numeric variables (other variables are ignored), each pair on
#' the respondents with valid values in both variables (pairwise deletion).
#' Value labels are ignored, so haven-labelled variables are treated as
#' numeric. Recode user-defined missing values (e.g. 99 = "don't know") to
#' `NA` first, e.g. with [dp_recode_missing()], as they would otherwise be
#' treated as valid values.
#'
#' Choosing the correlation type:
#'
#' * `"pearson"` (default): linear relationship between (quasi-)metric
#'   variables, e.g. rating scales with 5 or more points.
#' * `"spearman"`: monotonic relationship, based on ranks. More robust to
#'   outliers and skewed distributions. Can take several seconds per pair of
#'   variables in large samples with many tied values (e.g. rating scales).
#' * `"tetrachoric"` / `"polychoric"`: binary / ordinal variables, assuming
#'   an underlying continuous variable.
#'
#' The plot ([GGally::ggcorr()]) shows the correlation matrix with the
#' coefficients as labels, positive correlations in red and negative ones in
#' blue. As a rule of thumb, correlations above about 0.8 between predictors
#' of a regression indicate problematic multicollinearity.
#'
#' @param data A data frame.
#' @param variables Optional. A character vector of variable names to include in the correlation analysis. If `NULL`, all variables are used.
#' @param correlation_type Optional. Can be `"pearson"`, `"spearman"`, or `"tetrachoric"` (useful if variables are binary) among others. Check `method` argument in [correlation::correlation()] to see all options. Defaults to `"pearson"`.
#' @param correlation_args Optional. A list of additional arguments passed to [correlation::correlation()].
#' @param ggcorr_args Optional. A list of arguments passed to [GGally::ggcorr()].
#'
#' @returns
#' A list with the elements:
#' * `d`: the correlations (class `easycorrelation`, a data frame) as returned
#'   by [correlation::correlation()], with one row per pair of variables
#'   (`Parameter1`, `Parameter2`), the coefficient (e.g. `r` or `rho`), its
#'   95% confidence interval (`CI_low`, `CI_high`), the test statistic, the
#'   p-value `p` (adjusted for multiple testing with the Holm method by
#'   default, see `correlation_args`) and the number of observations
#'   `n_Obs`. Use `summary(d)` for a correlation matrix with significance
#'   stars, or `as.matrix(d)` for the full matrix of coefficients.
#' * `p`: a ggplot object visualizing the correlation matrix.
#'
#' @family eda
#' @export
#' @examples
#' # Compute and visualize correlations for a subset of variables
#' corrs <- eda_correlation(
#'   bkw_processed,
#'   variables = c("F600", "F800_1", "F800_2", "F800_3", "F800_4", "F800_5")
#' )
#' corrs$d
#' corrs$p
#'
#' # Correlation matrix
#' summary(corrs$d)
#'
#' # Without adjusting the p-values for multiple testing
#' eda_correlation(
#'   bkw_processed,
#'   variables = c("F600", "F800_1", "F800_2"),
#'   correlation_args = list(p_adjust = "none")
#' )$d
#'
#' # Use e.g. `correlation_type = "tetrachoric"` if variables are binary
#' eda_correlation(bkw_bin, correlation_type = "tetrachoric")$p
eda_correlation <- function(
  data,
  variables = NULL,
  correlation_type = "pearson",
  correlation_args = list(),
  ggcorr_args = list(
    label = TRUE,
    label_size = 2,
    low = yougov_colors[["Blue 1"]],
    mid = "white",
    high = yougov_colors[["Red 1"]]
  )
) {
  if (!is.null(variables)) {
    data <- data[variables]
  }

  partial_correlation <- purrr::partial(
    correlation::correlation,
    method = correlation_type,
    !!!correlation_args
  )

  partial_ggcorr <- purrr::partial(
    GGally::ggcorr,
    !!!ggcorr_args
  )

  d_corr <- partial_correlation(data)

  p_corr <- partial_ggcorr(
    data = NULL,
    cor_matrix = as.matrix(d_corr),
    name = paste0("r (", stringr::str_to_sentence(correlation_type), ")")
  )

  return(list(
    d = d_corr,
    p = p_corr
  ))
}

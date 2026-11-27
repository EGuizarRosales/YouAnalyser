#' @keywords internal
"_PACKAGE"

## usethis namespace: start
#' @importFrom rlang %||% .data :=
## usethis namespace: end
NULL

# psych is not called directly, but is required by `correlation` for
# tetrachoric and polychoric correlations (e.g.
# `eda_correlation(correlation_type = "tetrachoric")`).
#' @importFrom psych tetrachoric
NULL

# Column names used with data masking (dplyr, tidyr, ggplot2), declared to
# avoid the R CMD check NOTE "no visible binding for global variable".
utils::globalVariables(c(
  # kda
  ".id", ".imp", "CI_high", "CI_low", "Coefficient", "coeff_label",
  "imp_obj", "Importance_Percent", "Importance_Ratio", "Importance_Raw",
  "label", "label_geomLabel", "label_withPred", "p", "Parameter",
  "perf_obj", "Performance_Percent", "Performance_Ratio", "Performance_Raw",
  "predictor", "predictor_nr", "Raw.RelWeight", "recommendation", "values",
  "Variables",
  # eda
  "Parameter1", "Parameter2", "r",
  # dp
  "haven_labels", "line", "suspicious_value", "variable", "variable_label",
  # psm
  "ecdf_not_cheap", "ecdf_not_expensive", "ecdf_toocheap",
  "ecdf_tooexpensive", "price", "reach", "revenue", "x", "y"
))

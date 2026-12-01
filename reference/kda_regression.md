# Key Driver Analysis (KDA)

Runs a complete Key Driver Analysis: fits a regression model of the
outcome on the predictors (drivers), computes the importance and the
performance of each predictor, combines them into an
Importance-Performance Matrix Analysis (IPMA) and creates all plots.
This is the main function of the KDA module; the steps are also
available as separate functions (see "Details").

## Usage

``` r
kda_regression(
  data = NULL,
  outcome = NULL,
  predictors = NULL,
  model = NULL,
  diagnostics = FALSE,
  importance_method = "auto",
  importance_barPlot_args = list(),
  performance_barPlot_args = list(),
  ipma_scatterPlot_args = list()
)
```

## Arguments

- data:

  A data frame with the outcome and the predictors, all haven-labelled.
  Required unless `model` is supplied.

- outcome:

  A single string: the name of the outcome variable. Required unless
  `model` is supplied.

- predictors:

  A character vector with the names of the predictors. Required unless
  `model` is supplied.

- model:

  A fitted linear ([`stats::lm()`](https://rdrr.io/r/stats/lm.html)) or
  logistic ([`stats::glm()`](https://rdrr.io/r/stats/glm.html) with
  `family = binomial()`) regression model, fitted on haven-labelled
  data. If supplied, `data`, `outcome` and `predictors` are ignored for
  the model (but `data` is still checked for labels if supplied).

- diagnostics:

  Logical. Whether to compute the model diagnostics (correlation matrix
  and
  [`performance::check_model()`](https://easystats.github.io/performance/reference/check_model.html)).
  Defaults to `FALSE`. See
  [`performance::check_model()`](https://easystats.github.io/performance/reference/check_model.html)
  and the [performance
  documentation](https://easystats.github.io/performance/articles/check_model.html)
  for the interpretation of the checks and possible solutions.

- importance_method:

  The importance measure: one of `"auto"` (default), `"domir"`, `"jrw"`
  or `"sumOfCoefficients"` (see "Details").

- importance_barPlot_args:

  A list of further arguments passed to
  [`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md),
  e.g. `list(color = "black")`.

- performance_barPlot_args:

  A list of further arguments passed to
  [`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md).

- ipma_scatterPlot_args:

  A list of further arguments passed to
  [`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md),
  e.g. `list(show_labels = FALSE)`.

## Value

A list with the elements:

- `model`: list with the fitted `model` and its `parameters` (the
  parameters table of
  [`parameters::model_parameters()`](https://easystats.github.io/parameters/reference/model_parameters.html)
  with the variable label of each predictor in `Label`).

- `importance`: the importance object (see
  [`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md),
  [`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md)
  or
  [`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md)).

- `performance`: the performance object (see
  [`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md)).

- `ipma`: the IPMA object (see
  [`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md)).

- `plots`: list of the plots, each a list with the plot data `d` and the
  ggplot2 object `p`:

  - `diagnostics_correlation`: correlation matrix
    ([`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md);
    `NULL` unless `diagnostics = TRUE`).

  - `diagnostics_model`: the output of
    [`performance::check_model()`](https://easystats.github.io/performance/reference/check_model.html),
    which can be plotted with
    [`plot()`](https://rdrr.io/r/graphics/plot.default.html) (`NULL`
    unless `diagnostics = TRUE`).

  - `model_forestPlot`: forest plot of the coefficients
    ([`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md)).

  - `importance_barPlot`: bar plot of the importance
    ([`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md)).

  - `performance_barPlot`: bar plot of the performance
    ([`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md)).

  - `ipma_scatterPlot`: IPMA scatter plot
    ([`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md)),
    the main output.

## Details

The analysis consists of the following steps:

1.  **Model.** If `data`, `outcome` and `predictors` are supplied, a
    linear regression model
    ([`stats::lm()`](https://rdrr.io/r/stats/lm.html)) is fitted, or a
    logistic regression model
    ([`stats::glm()`](https://rdrr.io/r/stats/glm.html) with
    `family = binomial()`) if the outcome has exactly two distinct
    values (which must then be coded 0 and 1). Alternatively, an already
    fitted model can be supplied with `model`. The coefficients are
    shown in a forest plot
    ([`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md)).

2.  **Diagnostics** (optional, `diagnostics = TRUE`). The correlations
    between all variables of the model
    ([`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md))
    and the checks of the model assumptions
    ([`performance::check_model()`](https://easystats.github.io/performance/reference/check_model.html)).

3.  **Importance** of each predictor, with the method chosen by
    `importance_method`:

    - `"auto"` (default): dominance analysis for models with up to 15
      predictors, Johnson's relative weights for more predictors.

    - `"domir"`: dominance analysis
      ([`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md)),
      the most accurate decomposition of \\R^2\\, but slow for many
      predictors.

    - `"jrw"`: Johnson's relative weights
      ([`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md)),
      a fast approximation of dominance analysis.

    - `"sumOfCoefficients"`: absolute standardized coefficients
      ([`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md));
      does not account for correlated predictors.

4.  **Performance** of each predictor: its mean rescaled to the range of
    its value labels
    ([`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md)).

5.  **IPMA**: each predictor is assigned to a quadrant by comparing its
    importance and performance with the mean importance and performance
    ([`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md),
    [`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md)).

All variables of the model must be haven-labelled with a variable label
and value labels (e.g. read with
[`haven::read_sav()`](https://haven.tidyverse.org/reference/read_spss.html)),
as the labels are used in the plots and the value labels define the
range of the scales. If `data` is supplied, *all* of its columns must be
haven-labelled, so select the outcome and predictors first. Missing
values are excluded listwise by
[`stats::lm()`](https://rdrr.io/r/stats/lm.html)/[`stats::glm()`](https://rdrr.io/r/stats/glm.html);
use
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
to impute them instead.

For a guided workflow including the export to PowerPoint, see
[`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md)
and
[`vignette("kda", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/kda.md).

## See also

Other key driver analysis:
[`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md),
[`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md),
[`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md),
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md),
[`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md),
[`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md),
[`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md),
[`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md),
[`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md),
[`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md),
[`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md),
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md),
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)

## Examples

``` r
kda <- kda_regression(
  bkw_processed,
  outcome = "F600",
  predictors = c("F800_1", "F800_2", "F800_3", "F800_4", "F800_5")
)
kda$plots$ipma_scatterPlot$p

kda$ipma$out
#> # A tibble: 5 × 10
#>   predictor Importance_Raw Importance_Ratio Importance_Percent Importance_Rank
#>   <chr>              <dbl>            <dbl>              <dbl>           <dbl>
#> 1 F800_1            0.0241           0.0869               8.69               5
#> 2 F800_2            0.0627           0.226               22.6                3
#> 3 F800_3            0.0496           0.179               17.9                4
#> 4 F800_4            0.0773           0.279               27.9                1
#> 5 F800_5            0.0636           0.229               22.9                2
#> # ℹ 5 more variables: Performance_Raw <dbl>, Performance_Ratio <dbl>,
#> #   Performance_Percent <dbl>, Performance_Rank <int>, recommendation <fct>

# All 14 predictors with Johnson's relative weights and model diagnostics
kda_all <- kda_regression(
  bkw_processed,
  outcome = "F600",
  predictors = paste0("F800_", 1:14),
  importance_method = "jrw",
  diagnostics = TRUE,
  ipma_scatterPlot_args = list(show_labels = FALSE)
)
kda_all$plots$importance_barPlot$p


# Binary outcome (logistic regression)
kda_bin <- kda_regression(
  bkw_bin_outcome,
  outcome = "F600",
  predictors = c("F800_1", "F800_2", "F800_3")
)
kda_bin$plots$model_forestPlot$p


# Supply a fitted model
m <- lm(F600 ~ F800_1 + F800_2 + F800_3, data = bkw_processed)
kda_regression(model = m)$importance$out
#> # A tibble: 3 × 5
#>   predictor Importance_Raw Importance_Ratio Importance_Percent Importance_Rank
#>   <chr>              <dbl>            <dbl>              <dbl>           <dbl>
#> 1 F800_1            0.0393            0.175               17.5               3
#> 2 F800_2            0.105             0.466               46.6               1
#> 3 F800_3            0.0811            0.360               36.0               2
```

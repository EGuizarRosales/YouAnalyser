# Key Driver Analysis with multiple imputation of missing values

Runs a Key Driver Analysis like
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
on data with missing values. Instead of excluding respondents with
missing values, the missing values are imputed several times with
multiple imputation by chained equations
([`mice::mice()`](https://amices.org/mice/reference/mice.html), van
Buuren & Groothuis-Oudshoorn, 2011), the KDA is run on each imputed
dataset, and the importance, performance and IPMA results are aggregated
across the imputed datasets.

## Usage

``` r
kda_regression_with_imputation(
  data,
  outcome = NULL,
  predictors = NULL,
  model = NULL,
  imputation_args = list(m = 100, method = "pmm", seed = 123, printFlag = FALSE),
  importance_method = "auto",
  show_progress = TRUE,
  imputation_aggregation_function = "median",
  display_imputation_info = TRUE
)
```

## Arguments

- data:

  A data frame with missing values, containing the outcome and the
  predictors, all haven-labelled. Required; all of its columns are used
  for the imputation.

- outcome:

  A single string: the name of the outcome variable. Required unless
  `model` is supplied.

- predictors:

  A character vector with the names of the predictors. Required unless
  `model` is supplied.

- model:

  A fitted regression model whose formula is used instead of `outcome`
  and `predictors`. Only the formula is used: the model is refitted on
  each imputed dataset (as
  [`stats::lm()`](https://rdrr.io/r/stats/lm.html) or logistic
  [`stats::glm()`](https://rdrr.io/r/stats/glm.html), depending on the
  outcome).

- imputation_args:

  A list of arguments passed to
  [`mice::mice()`](https://amices.org/mice/reference/mice.html).
  Defaults to
  `list(m = 100, method = "pmm", seed = 123, printFlag = FALSE)`: 100
  imputations with predictive mean matching, a seed of 123 for
  reproducibility, and no printed iteration history. A supplied list
  replaces the default list as a whole, so include `m` and `seed`.

- importance_method:

  The importance measure: one of `"auto"` (default), `"domir"`, `"jrw"`
  or `"sumOfCoefficients"` (see
  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)).

- show_progress:

  Logical. Whether to show progress bars while the importance,
  performance and IPMA are computed on the imputed datasets. Defaults to
  `TRUE`.

- imputation_aggregation_function:

  A single string: the name of the function used to aggregate the
  importance, performance and \\R^2\\ across the imputed datasets,
  `"median"` (default) or `"mean"`.

- display_imputation_info:

  Logical. Whether to add the number of rows with missing values, the
  number of imputations and the aggregation function to the subtitles of
  the plots. Defaults to `TRUE`.

## Value

A list with the elements:

- `imputation_objects`: list with

  - `missings_pattern`: a function without arguments that plots the
    missing data pattern of `data`
    ([`mice::md.pattern()`](https://amices.org/mice/reference/md.pattern.html)).

  - `imp`: the `mids` object of
    [`mice::mice()`](https://amices.org/mice/reference/mice.html).

  - `cpl`: tibble with all completed datasets in long format (with the
    columns `.imp` and `.id`), labelled.

  - `res_grid`: tibble with one row per imputed dataset (`.imp`) and
    list columns with the completed `data`, the fitted `model`, and the
    importance (`imp_obj`), performance (`perf_obj`) and IPMA
    (`ipma_obj`) objects.

- `model`: list with

  - `models`: list of the fitted models, one per imputed dataset.

  - `parameters`: the pooled parameters table of
    [`parameters::pool_parameters()`](https://easystats.github.io/parameters/reference/pool_parameters.html)
    with the variable label of each predictor in `Label` (same layout as
    in
    [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)).

  - `r2`: tibble with the \\R^2\\ of each imputed dataset (`.imp`,
    `R2`).

  - `r2_aggregated`: the \\R^2\\ aggregated with
    `imputation_aggregation_function`.

- `importance`: list with `out`, the aggregated importance per predictor
  (attribute `importance_type` as in the importance object), and
  `data_long`, the importance of each predictor in each imputed dataset.

- `performance`: list with `out`, the aggregated performance per
  predictor, and `data_long`, the performance of each predictor in each
  imputed dataset.

- `ipma`: list with `out`, the aggregated importance and performance
  with the `recommendation`, `data_long`, and `means`, the mean
  importance and performance ratios that define the quadrants (as in
  [`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md)).

- `plots`: list of the plots, each a list with the plot data `d` and the
  ggplot2 object `p` (as in
  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)):

  - `diagnostics_correlation`: correlation matrix of the original data
    ([`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md)).

  - `diagnostics_importance`, `diagnostics_performance`: distribution of
    the importance and performance ratios of each predictor across the
    imputed datasets.

  - `model_forestPlot`: forest plot of the pooled coefficients (see
    [`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md)).

  - `importance_barPlot`, `performance_barPlot`, `ipma_scatterPlot`: see
    [`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md),
    [`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md)
    and
    [`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md).

## Details

The analysis consists of the following steps:

1.  **Imputation.** The labels are removed (mice does not handle them),
    `data` is imputed `m` times with
    [`mice::mice()`](https://amices.org/mice/reference/mice.html) (by
    default 100 times with predictive mean matching, which only imputes
    values observed in the data), and the labels are restored on the
    completed datasets. *All* columns of `data` are imputed and used to
    predict the missing values, so `data` should only contain the
    outcome, the predictors and optionally further variables that help
    to predict the missing values.

2.  **KDA per imputed dataset.** On each completed dataset, the model is
    fitted ([`stats::lm()`](https://rdrr.io/r/stats/lm.html), or
    [`stats::glm()`](https://rdrr.io/r/stats/glm.html) with
    `family = binomial()` if the outcome has exactly two distinct
    values), and the importance (`importance_method`, as in
    [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)),
    the performance
    ([`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md))
    and the IPMA
    ([`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md))
    are computed.

3.  **Aggregation.** For each predictor, the `Importance_*` and
    `Performance_*` columns are aggregated across the imputed datasets
    with `imputation_aggregation_function` (by default the median, which
    is robust to single extreme imputations). The quadrants of the IPMA
    are then determined from the aggregated importance and performance
    ratios.

4.  **Pooling of the coefficients.** The regression models of all
    imputed datasets are pooled with Rubin's rules
    ([`parameters::pool_parameters()`](https://easystats.github.io/parameters/reference/pool_parameters.html)):
    the pooled coefficients, confidence intervals and p-values account
    for the uncertainty due to the imputation. The \\R^2\\ of the models
    (Tjur's \\R^2\\ for logistic regression models) is aggregated with
    `imputation_aggregation_function`.

5.  **Plots.** The importance and performance bar plots and the IPMA
    scatter plot are created from the aggregated results, the forest
    plot from the pooled coefficients. Labels and the number of
    respondents in the subtitles are taken from the model fitted on the
    first imputed dataset; the \\R^2\\ in the subtitle of the forest
    plot is the aggregated \\R^2\\. Two diagnostic plots show the
    distribution of the importance and performance ratios of each
    predictor across the imputed datasets: wide distributions indicate
    that the results depend on the imputation. The correlation matrix
    ([`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md))
    shows Pearson correlations of the original (not imputed) data with
    pairwise deletion of missing values.

Unlike
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
all plots are always created and there is no `diagnostics_model`
([`performance::check_model()`](https://easystats.github.io/performance/reference/check_model.html)):
checking the assumptions of the models of all imputed datasets is not
meaningful, and the model of a single imputed dataset would be
arbitrary.

Note that the aggregated ranks (`Importance_Rank`, `Performance_Rank`)
are aggregated like the other columns and may therefore not be whole
numbers. All columns of `data` must be haven-labelled.

## References

van Buuren, S. and Groothuis-Oudshoorn, K. (2011). mice: Multivariate
imputation by chained equations in R. *Journal of Statistical Software,
45*(3), 1-67.
[doi:10.18637/jss.v045.i03](https://doi.org/10.18637/jss.v045.i03)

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
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)

## Examples

``` r
d <- bkw_missings[, c("F600", "F800_1", "F800_2", "F800_3", "F800_4", "F800_5")]

# 5 imputations to keep the example fast; use more (e.g. the default 100)
# in practice
kda_imp <- kda_regression_with_imputation(
  d,
  outcome = "F600",
  predictors = c("F800_1", "F800_2", "F800_3", "F800_4", "F800_5"),
  imputation_args = list(m = 5, method = "pmm", seed = 123, printFlag = FALSE),
  show_progress = FALSE
)
kda_imp$plots$ipma_scatterPlot$p

kda_imp$plots$model_forestPlot$p

kda_imp$plots$diagnostics_importance$p

kda_imp$model$parameters
#> # Fixed Effects
#> 
#> Parameter   |                                                   Label
#> ---------------------------------------------------------------------
#> (Intercept) |                                                        
#> F800_1      | Sicherheit und langfristige Stabilität des Arbeitgebers
#> F800_2      |                 Karriere- und Entwicklungsmöglichkeiten
#> F800_3      |      Sinnvolle Tätigkeit und gesellschaftlicher Beitrag
#> F800_4      |                      Gute Zusammenarbeit und Teamkultur
#> F800_5      |                 Vereinbarkeit von Beruf und Privatleben
#> 
#> Parameter   | Coefficient |   SE |            CI | Statistic |      df |      p
#> -------------------------------------------------------------------------------
#> (Intercept) |        1.01 | 0.16 | [ 0.69, 1.32] |      6.28 |  974.76 | < .001
#> F800_1      |       -0.04 | 0.03 | [-0.10, 0.03] |     -1.04 | 1023.44 | 0.301 
#> F800_2      |        0.19 | 0.04 | [ 0.12, 0.26] |      5.17 | 1197.04 | < .001
#> F800_3      |        0.13 | 0.04 | [ 0.05, 0.20] |      3.46 |  538.10 | < .001
#> F800_4      |        0.24 | 0.04 | [ 0.16, 0.32] |      6.05 | 1183.20 | < .001
#> F800_5      |        0.18 | 0.03 | [ 0.12, 0.25] |      5.29 | 1197.60 | < .001
kda_imp$ipma$out
#> # A tibble: 5 × 10
#>   predictor Importance_Raw Importance_Ratio Importance_Percent Importance_Rank
#>   <chr>              <dbl>            <dbl>              <dbl>           <dbl>
#> 1 F800_1            0.0265           0.0897               8.97               5
#> 2 F800_2            0.0685           0.232               23.2                2
#> 3 F800_3            0.0515           0.175               17.5                4
#> 4 F800_4            0.0826           0.280               28.0                1
#> 5 F800_5            0.0665           0.225               22.5                3
#> # ℹ 5 more variables: Performance_Raw <dbl>, Performance_Ratio <dbl>,
#> #   Performance_Percent <dbl>, Performance_Rank <int>, recommendation <fct>
```

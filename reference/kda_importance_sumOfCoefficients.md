# Predictor importance from the (standardized) regression coefficients

Computes the importance of each predictor as the absolute value of its
(by default standardized) regression coefficient, expressed as a share
of the sum of all absolute coefficients. This is the simplest and
fastest importance measure, but, unlike
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md)
and
[`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md),
it does not account for the correlations between the predictors.

## Usage

``` r
kda_importance_sumOfCoefficients(model, standardize = TRUE)
```

## Arguments

- model:

  A fitted linear ([`stats::lm()`](https://rdrr.io/r/stats/lm.html)) or
  logistic ([`stats::glm()`](https://rdrr.io/r/stats/glm.html) with
  `family = binomial()`) regression model.

- standardize:

  Whether to standardize the coefficients. `TRUE` (default) refits the
  model on standardized data, `FALSE` uses the unstandardized
  coefficients. A string (e.g. `"basic"`) is passed to the `standardize`
  argument of
  [`parameters::model_parameters()`](https://easystats.github.io/parameters/reference/model_parameters.html).

## Value

A list with the elements:

- `out`: tibble with one row per predictor and the columns `predictor`,
  `Importance_Raw`, `Importance_Ratio`, `Importance_Percent` and
  `Importance_Rank` (see "Details"). The attribute `importance_type` is
  `"Sum of Coefficients"`.

- `coef`: the parameters table of
  [`parameters::model_parameters()`](https://easystats.github.io/parameters/reference/model_parameters.html),
  including the intercept.

## Details

With `standardize = TRUE`, the model is refitted on standardized data
(`parameters::model_parameters(model, standardize = "refit")`), so that
the coefficients of predictors measured on different scales are
comparable. For logistic regression models, only the predictors are
standardized and the coefficients are log-odds.

For each predictor (the intercept is dropped):

- `Importance_Raw`: the absolute coefficient \\\|b_j\|\\.

- `Importance_Ratio`: \\\|b_j\| / \sum_k \|b_k\|\\, i.e. the importances
  sum to 1.

- `Importance_Percent`: `Importance_Ratio * 100`.

- `Importance_Rank`: the rank of the predictor (1 = most important).

As the absolute values are used, a negative coefficient counts as
important as a positive one of the same size. With correlated predictors
(multicollinearity), coefficients can be unstable or even change their
sign; prefer
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md)
or
[`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md)
in this case.

## See also

Other key driver analysis:
[`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md),
[`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md),
[`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md),
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md),
[`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md),
[`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md),
[`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md),
[`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md),
[`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md),
[`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md),
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md),
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)

## Examples

``` r
m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)

imp <- kda_importance_sumOfCoefficients(m)
imp$out
#> # A tibble: 5 × 5
#>   predictor Importance_Raw Importance_Ratio Importance_Percent Importance_Rank
#>   <chr>              <dbl>            <dbl>              <dbl>           <int>
#> 1 F800_1            0.0422           0.0588               5.88               5
#> 2 F800_2            0.166            0.231               23.1                3
#> 3 F800_3            0.130            0.181               18.1                4
#> 4 F800_4            0.205            0.286               28.6                1
#> 5 F800_5            0.174            0.243               24.3                2

# Unstandardized coefficients
kda_importance_sumOfCoefficients(m, standardize = FALSE)$out
#> # A tibble: 5 × 5
#>   predictor Importance_Raw Importance_Ratio Importance_Percent Importance_Rank
#>   <chr>              <dbl>            <dbl>              <dbl>           <int>
#> 1 F800_1            0.0422           0.0546               5.46               5
#> 2 F800_2            0.179            0.231               23.1                3
#> 3 F800_3            0.134            0.173               17.3                4
#> 4 F800_4            0.233            0.301               30.1                1
#> 5 F800_5            0.186            0.240               24.0                2
```

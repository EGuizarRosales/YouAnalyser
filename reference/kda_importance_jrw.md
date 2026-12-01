# Predictor importance with Johnson's relative weights

Computes the importance of each predictor with Johnson's relative
weights (Johnson, 2000), using
[`rwa::rwa()`](https://martinctc.github.io/rwa/reference/rwa.html). Like
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md),
the explained variance (\\R^2\\) of the model is decomposed into the
contributions of the individual predictors, taking the correlations
between the predictors into account. Relative weights closely
approximate the general dominance statistics, but are computed in a
single step and therefore scale to many predictors. This is the default
importance measure of
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
for models with more than 15 predictors. For logistic regression models,
the relative weights are rescaled to sum to Tjur's \\R^2\\ (see
"Details").

## Usage

``` r
kda_importance_jrw(model)
```

## Arguments

- model:

  A fitted linear ([`stats::lm()`](https://rdrr.io/r/stats/lm.html)) or
  logistic ([`stats::glm()`](https://rdrr.io/r/stats/glm.html) with
  `family = binomial()`) regression model.

## Value

A list with the elements:

- `out`: tibble with one row per predictor (sorted by importance) and
  the columns of `rwa::rwa()$result` (`predictor`, `Raw.RelWeight`,
  `Rescaled.RelWeight`, `Sign`) as well as `Importance_Raw`,
  `Importance_Ratio`, `Importance_Percent` and `Importance_Rank` (see
  "Details"). The attribute `importance_type` is `"R²"`.

- `jrw`: the object returned by
  [`rwa::rwa()`](https://martinctc.github.io/rwa/reference/rwa.html).

## Details

The predictors are transformed into a set of uncorrelated variables that
are as close as possible to the original predictors. The outcome is
regressed on these uncorrelated variables, and their contributions to
\\R^2\\ are allocated back to the original predictors according to how
strongly each predictor is related to them. The raw relative weights sum
to the \\R^2\\ of the model.

For logistic regression models, the extension to logistic regression
(Tonidandel & LeBreton, 2010) is used.
[`rwa::rwa()`](https://martinctc.github.io/rwa/reference/rwa.html) then
decomposes the squared correlation between the predicted probabilities
and the outcome (`jrw$rsquare`), a pseudo-\\R^2\\ that differs from
Tjur's \\R^2\\ reported everywhere else in the KDA (e.g. in
[`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md)
and
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md)).
To keep the reported \\R^2\\ consistent, `Importance_Raw` is therefore
rescaled so that it sums to Tjur's \\R^2\\; the shares of the predictors
(`Importance_Ratio`) are not affected. The original weights of
[`rwa::rwa()`](https://martinctc.github.io/rwa/reference/rwa.html) are
kept in the columns `Raw.RelWeight` and `Rescaled.RelWeight`. Whether
the linear or the logistic variant is used is determined by the model
([`stats::lm()`](https://rdrr.io/r/stats/lm.html) or
[`stats::glm()`](https://rdrr.io/r/stats/glm.html) with
`family = binomial()`), not by the number of distinct values of the
outcome.

For each predictor:

- `Importance_Raw`: the raw relative weight (share of \\R^2\\; for
  logistic regression models rescaled to a share of Tjur's \\R^2\\).

- `Importance_Ratio`: the raw relative weight divided by the sum of all
  raw relative weights, i.e. the importances sum to 1.

- `Importance_Percent`: `Importance_Ratio * 100`.

- `Importance_Rank`: the rank of the predictor (1 = most important).

Only the variables of the model are used (from the model frame, i.e.
complete cases). No bootstrap confidence intervals are computed.

## References

Johnson, J. W. (2000). A heuristic method for estimating the relative
weight of predictor variables in multiple regression. *Multivariate
Behavioral Research, 35*(1), 1-19.
[doi:10.1207/S15327906MBR3501_1](https://doi.org/10.1207/S15327906MBR3501_1)

Tonidandel, S. and LeBreton, J. M. (2010). Determining the relative
importance of predictors in logistic regression: An extension of
relative weight analysis. *Organizational Research Methods, 13*(4),
767-781.
[doi:10.1177/1094428109341993](https://doi.org/10.1177/1094428109341993)

## See also

[`rwa::rwa()`](https://martinctc.github.io/rwa/reference/rwa.html)

Other key driver analysis:
[`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md),
[`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md),
[`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md),
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md),
[`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md),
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
m <- lm(F600 ~ ., data = bkw_processed)

imp <- kda_importance_jrw(m)
imp$out
#> # A tibble: 14 × 8
#>    predictor Raw.RelWeight Rescaled.RelWeight Sign  Importance_Raw
#>    <chr>             <dbl>              <dbl> <chr>          <dbl>
#>  1 F800_12          0.0430              12.8  +             0.0430
#>  2 F800_9           0.0419              12.5  +             0.0419
#>  3 F800_4           0.0306               9.11 +             0.0306
#>  4 F800_14          0.0285               8.48 +             0.0285
#>  5 F800_8           0.0254               7.55 +             0.0254
#>  6 F800_5           0.0239               7.12 +             0.0239
#>  7 F800_13          0.0234               6.97 +             0.0234
#>  8 F800_2           0.0227               6.77 +             0.0227
#>  9 F800_3           0.0217               6.45 +             0.0217
#> 10 F800_11          0.0207               6.17 +             0.0207
#> 11 F800_7           0.0199               5.93 +             0.0199
#> 12 F800_10          0.0134               3.98 +             0.0134
#> 13 F800_6           0.0107               3.19 +             0.0107
#> 14 F800_1           0.0100               2.98 +             0.0100
#> # ℹ 3 more variables: Importance_Ratio <dbl>, Importance_Percent <dbl>,
#> #   Importance_Rank <int>

# Compare with dominance analysis (on fewer predictors, as it is slower)
m_small <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)
kda_importance_jrw(m_small)$out[, c("predictor", "Importance_Raw")]
#> # A tibble: 5 × 2
#>   predictor Importance_Raw
#>   <chr>              <dbl>
#> 1 F800_4            0.0760
#> 2 F800_5            0.0652
#> 3 F800_2            0.0631
#> 4 F800_3            0.0504
#> 5 F800_1            0.0227
kda_importance_domir(m_small)$out[, c("predictor", "Importance_Raw")]
#> # A tibble: 5 × 2
#>   predictor Importance_Raw
#>   <chr>              <dbl>
#> 1 F800_1            0.0241
#> 2 F800_2            0.0627
#> 3 F800_3            0.0496
#> 4 F800_4            0.0773
#> 5 F800_5            0.0636
```

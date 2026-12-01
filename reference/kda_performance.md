# Predictor performance as rescaled means

Computes the performance of each predictor of a model, i.e. how well the
brand (or product, employer, ...) performs on each driver, as the mean
of the predictor rescaled to its theoretical range. Together with the
importance (e.g.
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md)),
the performance forms the Importance-Performance Matrix Analysis
([`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md)).

## Usage

``` r
kda_performance(model)
```

## Arguments

- model:

  A fitted linear ([`stats::lm()`](https://rdrr.io/r/stats/lm.html)) or
  logistic ([`stats::glm()`](https://rdrr.io/r/stats/glm.html) with
  `family = binomial()`) regression model, fitted on haven-labelled
  data.

## Value

A list with the elements:

- `out`: tibble with one row per predictor and the columns `predictor`,
  `Performance_Raw`, `Performance_Ratio`, `Performance_Percent` and
  `Performance_Rank` (see "Details").

- `perf`: tibble with descriptive statistics of each predictor on the
  original scale: `mean`, `sd`, `n`, standard error `se` and 95%
  confidence interval (`ciLower`, `ciUpper`, based on the
  t-distribution).

## Details

The theoretical minimum and maximum of each predictor are taken from its
value labels (the smallest and largest labelled value), and the mean is
rescaled to this range: \$\$Performance_j = (\bar{x}\_j - min_j) /
(max_j - min_j)\$\$ A performance of 0 means that all respondents chose
the lowest, 1 that all respondents chose the highest scale point. This
makes the performance of predictors measured on different scales
comparable.

The value labels must therefore cover exactly the valid scale: remove
the value labels of codes such as "don't know" (e.g. `99`) before the
analysis, otherwise they are taken as the maximum of the scale. All
predictors of the model must be haven-labelled with a variable label and
value labels (e.g. read with
[`haven::read_sav()`](https://haven.tidyverse.org/reference/read_spss.html));
otherwise an error is thrown.

For each predictor:

- `Performance_Raw`: the mean on the original scale.

- `Performance_Ratio`: the rescaled mean (0 to 1).

- `Performance_Percent`: `Performance_Ratio * 100`.

- `Performance_Rank`: the rank of the predictor (1 = best performance).

The statistics are computed on the respondents used to fit the model
(model frame, i.e. complete cases).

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
[`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md),
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md),
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)

## Examples

``` r
m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)

perf <- kda_performance(m)
perf$out
#> # A tibble: 5 × 5
#>   predictor Performance_Raw Performance_Ratio Performance_Percent
#>   <chr>               <dbl>             <dbl>               <dbl>
#> 1 F800_1               5.07             0.679                67.9
#> 2 F800_2               4.71             0.618                61.8
#> 3 F800_3               4.81             0.635                63.5
#> 4 F800_4               4.62             0.604                60.4
#> 5 F800_5               4.59             0.598                59.8
#> # ℹ 1 more variable: Performance_Rank <int>
perf$perf
#> # A tibble: 5 × 7
#>   predictor  mean    sd     n     se ciLower ciUpper
#>   <chr>     <dbl> <dbl> <dbl>  <dbl>   <dbl>   <dbl>
#> 1 F800_1     5.07  1.29  1104 0.0389    5.00    5.15
#> 2 F800_2     4.71  1.20  1104 0.0360    4.64    4.78
#> 3 F800_3     4.81  1.26  1104 0.0378    4.74    4.89
#> 4 F800_4     4.62  1.14  1104 0.0342    4.56    4.69
#> 5 F800_5     4.59  1.21  1104 0.0364    4.52    4.66
```

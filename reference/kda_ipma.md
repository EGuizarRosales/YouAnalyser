# Importance-Performance Matrix Analysis (IPMA)

Combines the importance and the performance of the predictors into an
Importance-Performance Matrix Analysis (Martilla & James, 1977; Ringle &
Sarstedt, 2016) and assigns each predictor to one of four quadrants with
a recommendation for action. Plot the result with
[`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md).

## Usage

``` r
kda_ipma(importance_obj, performance_obj)
```

## Arguments

- importance_obj:

  An importance object, i.e. the output of
  [`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md),
  [`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md)
  or
  [`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md).
  Its element `out` must contain the columns `predictor` and
  `Importance_Ratio`.

- performance_obj:

  A performance object, i.e. the output of
  [`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md).
  Its element `out` must contain the columns `predictor` and
  `Performance_Ratio`.

## Value

A list with the elements:

- `out`: tibble with one row per predictor, the `Importance_*` and
  `Performance_*` columns of both objects, and the factor
  `recommendation` (levels `"Low priority"`, `"Possible overkill"`,
  `"Keep up the good work"`, `"Concentrate here"`). The attribute
  `importance_type` is taken from `importance_obj`.

- `means`: tibble with the mean importance ratio
  (`Importance_Ratio_Mean`) and the mean performance ratio
  (`Performance_Ratio_Mean`) that define the quadrants.

## Details

The quadrants are defined by the mean importance ratio and the mean
performance ratio across all predictors:

|            |             |                       |
|------------|-------------|-----------------------|
| Importance | Performance | Recommendation        |
| \>= mean   | \< mean     | Concentrate here      |
| \>= mean   | \>= mean    | Keep up the good work |
| \< mean    | \>= mean    | Possible overkill     |
| \< mean    | \< mean     | Low priority          |

"Concentrate here" are the drivers with the largest potential: they are
important for the outcome, but performance is below average. As the
quadrants are defined relative to the means of the analysed predictors,
the recommendations depend on which predictors are included.

## References

Martilla, J. A. and James, J. C. (1977). Importance-performance
analysis. *Journal of Marketing, 41*(1), 77-79.
[doi:10.1177/002224297704100112](https://doi.org/10.1177/002224297704100112)

Ringle, C. M. and Sarstedt, M. (2016). Gain more insight from your
PLS-SEM results: The importance-performance map analysis. *Industrial
Management & Data Systems, 116*(9), 1865-1886.
[doi:10.1108/IMDS-10-2015-0449](https://doi.org/10.1108/IMDS-10-2015-0449)

## See also

Other key driver analysis:
[`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md),
[`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md),
[`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md),
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md),
[`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md),
[`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md),
[`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md),
[`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md),
[`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md),
[`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md),
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md),
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)

## Examples

``` r
m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)

ipma <- kda_ipma(kda_importance_domir(m), kda_performance(m))
ipma$out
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
ipma$means
#> # A tibble: 1 × 2
#>   Importance_Ratio_Mean Performance_Ratio_Mean
#>                   <dbl>                  <dbl>
#> 1                   0.2                  0.627
```

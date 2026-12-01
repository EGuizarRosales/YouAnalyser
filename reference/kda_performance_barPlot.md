# Bar plot of the predictor performance

Plots the performance of each predictor (its mean rescaled to the range
of the scale, see
[`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md))
as horizontal bars, sorted by performance and labelled with the variable
labels of the predictors.

## Usage

``` r
kda_performance_barPlot(
  model,
  performance_obj,
  color = yougov_colors[["Red 1"]],
  label_size = 3
)
```

## Arguments

- model:

  The fitted regression model the performance was computed for. Used for
  the variable labels, the outcome and the number of respondents.

- performance_obj:

  A performance object, i.e. the output of
  [`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md).

- color:

  A single string: the color of the bars. Defaults to YouGov red
  (`yougov_colors[["Red 1"]]`).

- label_size:

  A single number: the size of the labels on the bars. Defaults to 3.

## Value

A list with the elements:

- `d`: tibble with the plot data: the element `out` of `performance_obj`
  with the variable labels of the predictors (`label`, `label_withPred`)
  and the bar labels (`label_geomLabel`).

- `p`: the ggplot2 object.

## Details

Each bar is labelled with the performance in percent of the maximum
possible score and the mean on the original scale. The subtitle reports
the mean performance across all predictors and the number of
respondents, the caption the variable label of the outcome.

All variables of the model must be haven-labelled with a variable label
and value labels; otherwise an error is thrown.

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
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md),
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)

## Examples

``` r
m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)

perf_plot <- kda_performance_barPlot(m, kda_performance(m))
perf_plot$p
```

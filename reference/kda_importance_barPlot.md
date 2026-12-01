# Bar plot of the predictor importance

Plots the importance of each predictor as horizontal bars, sorted by
importance and labelled with the variable labels of the predictors.

## Usage

``` r
kda_importance_barPlot(
  model,
  importance_obj,
  color = yougov_colors[["Red 1"]],
  label_size = 3
)
```

## Arguments

- model:

  The fitted regression model the importance was computed for. Used for
  the variable labels, the outcome and the number of respondents.

- importance_obj:

  An importance object, i.e. the output of
  [`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md),
  [`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md)
  or
  [`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md).

- color:

  A single string: the color of the bars. Defaults to YouGov red
  (`yougov_colors[["Red 1"]]`).

- label_size:

  A single number: the size of the labels on the bars. Defaults to 3.

## Value

A list with the elements:

- `d`: tibble with the plot data: the element `out` of `importance_obj`
  with the variable labels of the predictors (`label`, `label_withPred`)
  and the bar labels (`label_geomLabel`).

- `p`: the ggplot2 object.

## Details

The bars show the importance ratio (share of the total importance). Each
bar is labelled with the importance in percent and the raw importance
(the share of \\R^2\\ for
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md)
and
[`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md),
the absolute coefficient for
[`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md)).
The subtitle reports the total \\R^2\\ of the model (Tjur's \\R^2\\ for
logistic regression models) and the number of respondents, the caption
the variable label of the outcome.

All variables of the model must be haven-labelled with a variable label
and value labels; otherwise an error is thrown.

## See also

Other key driver analysis:
[`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md),
[`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md),
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md),
[`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md),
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
m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)

imp_plot <- kda_importance_barPlot(m, kda_importance_domir(m))
imp_plot$p


# Other importance measure and color
kda_importance_barPlot(
  m,
  kda_importance_sumOfCoefficients(m),
  color = yougov_colors[["Teal 1"]]
)$p
```

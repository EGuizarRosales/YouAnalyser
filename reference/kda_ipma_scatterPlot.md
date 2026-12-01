# IPMA scatter plot

Plots the Importance-Performance Matrix Analysis
([`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md)):
each predictor is a point with its importance on the x-axis and its
performance on the y-axis, colored by its quadrant (recommendation).
This is the main output of a KDA.

## Usage

``` r
kda_ipma_scatterPlot(
  model,
  ipma_obj,
  show_labels = TRUE,
  quadrant_colors = c(`Concentrate here` = yougov_colors[["Red 1"]],
    `Keep up the good work` = yougov_colors[["Purple 1"]], `Possible overkill` =
    yougov_colors[["Teal 1"]], `Low priority` = yougov_colors[["Blue 1"]]),
  geom_point_size = 6
)
```

## Arguments

- model:

  The fitted regression model the IPMA was computed for. Used for the
  variable labels, the outcome, the \\R^2\\ and the number of
  respondents.

- ipma_obj:

  An IPMA object, i.e. the output of
  [`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md).

- show_labels:

  Logical. Whether to label the points with the variable labels of the
  predictors. Defaults to `TRUE`.

- quadrant_colors:

  A named character vector with the colors of the four quadrants; the
  names must be the recommendations (`"Concentrate here"`,
  `"Keep up the good work"`, `"Possible overkill"` and
  `"Low priority"`). Defaults to YouGov red, purple, teal and blue.

- geom_point_size:

  A single number: the size of the points. The numbers in the points are
  2 smaller. Defaults to 6.

## Value

A list with the elements:

- `d`: tibble with the plot data: `predictor_nr` (the number shown in
  the point), `predictor`, `label` (variable label), `recommendation`
  and the `Importance_*` and `Performance_*` columns.

- `p`: the ggplot2 object.

## Details

The grey lines mark the mean importance and the mean performance, which
define the four quadrants (see
[`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md)).
The points are numbered in the order of the predictors in the model and,
with `show_labels = TRUE`, labelled with the variable labels of the
predictors. The subtitle reports the mean importance, the mean
performance, the \\R^2\\ of the model (Tjur's \\R^2\\ for logistic
regression models) and the number of respondents, the caption the
variable label of the outcome.

All variables of the model must be haven-labelled with a variable label
and value labels; otherwise an error is thrown.

The element `d` of the output can be written into the KDA Excel chart
template with
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md).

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
[`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md),
[`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md),
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md),
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)

## Examples

``` r
m <- lm(F600 ~ ., data = bkw_processed)

ipma <- kda_ipma(kda_importance_jrw(m), kda_performance(m))
ipma_plot <- kda_ipma_scatterPlot(m, ipma)
ipma_plot$p

ipma_plot$d
#> # A tibble: 14 × 12
#>    predictor_nr predictor label   recommendation Importance_Raw Importance_Ratio
#>           <int> <chr>     <chr>   <fct>                   <dbl>            <dbl>
#>  1           12 F800_12   Innova… Concentrate h…         0.0430           0.128 
#>  2            9 F800_9    Verant… Concentrate h…         0.0419           0.125 
#>  3            4 F800_4    Gute Z… Concentrate h…         0.0306           0.0911
#>  4           14 F800_14   Divers… Concentrate h…         0.0285           0.0848
#>  5            8 F800_8    Gute F… Concentrate h…         0.0254           0.0755
#>  6            5 F800_5    Verein… Low priority           0.0239           0.0712
#>  7           13 F800_13   Arbeit… Low priority           0.0234           0.0697
#>  8            2 F800_2    Karrie… Possible over…         0.0227           0.0677
#>  9            3 F800_3    Sinnvo… Possible over…         0.0217           0.0645
#> 10           11 F800_11   Intern… Low priority           0.0207           0.0617
#> 11            7 F800_7    Attrak… Possible over…         0.0199           0.0593
#> 12           10 F800_10   Zukunf… Possible over…         0.0134           0.0398
#> 13            6 F800_6    Modern… Possible over…         0.0107           0.0319
#> 14            1 F800_1    Sicher… Possible over…         0.0100           0.0298
#> # ℹ 6 more variables: Importance_Percent <dbl>, Importance_Rank <int>,
#> #   Performance_Raw <dbl>, Performance_Ratio <dbl>, Performance_Percent <dbl>,
#> #   Performance_Rank <int>

# Without labels, with smaller points
kda_ipma_scatterPlot(m, ipma, show_labels = FALSE, geom_point_size = 5)$p
```

# Forest plot of the regression coefficients

Plots the coefficients of a KDA regression model with their 95%
confidence intervals. The predictors are labelled with their variable
labels and sorted by the size of their coefficient.

## Usage

``` r
kda_forestPlot(model, model_parameters_args = list())
```

## Arguments

- model:

  A fitted linear ([`stats::lm()`](https://rdrr.io/r/stats/lm.html)) or
  logistic ([`stats::glm()`](https://rdrr.io/r/stats/glm.html) with
  `family = binomial()`) regression model, fitted on haven-labelled
  data.

- model_parameters_args:

  A list of further arguments passed to
  [`parameters::model_parameters()`](https://easystats.github.io/parameters/reference/model_parameters.html).
  Defaults to [`list()`](https://rdrr.io/r/base/list.html).

## Value

A list with the elements:

- `d`: tibble with the plot data: the parameters table of
  [`parameters::model_parameters()`](https://easystats.github.io/parameters/reference/model_parameters.html)
  without the intercept, with the formatted coefficient (`coeff_label`)
  and the variable labels of the predictors (`label`, `label_withPred`).

- `p`: the ggplot2 object.

## Details

Points are colored by the direction of the effect (positive or negative)
and shown transparent if the coefficient is not significant (\\p \geq
.05\\). Each coefficient and its confidence interval are printed on the
right. The dotted line marks no effect (0, or 1 for exponentiated
coefficients such as odds ratios). The subtitle reports the \\R^2\\ of
the model (Tjur's \\R^2\\ for logistic regression models) and the number
of respondents, the caption the variable label of the outcome.

The coefficients are computed with
[`parameters::model_parameters()`](https://easystats.github.io/parameters/reference/model_parameters.html);
use `model_parameters_args` to e.g. show standardized coefficients
(`list(standardize = "refit")`) or odds ratios for logistic regression
models (`list(exponentiate = TRUE)`).

All variables of the model must be haven-labelled with a variable label
and value labels; otherwise an error is thrown.

## See also

Other key driver analysis:
[`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md),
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
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md),
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)

## Examples

``` r
m <- lm(F600 ~ F800_1 + F800_2 + F800_3 + F800_4 + F800_5, data = bkw_processed)

fp <- kda_forestPlot(m)
fp$p


# Standardized coefficients
kda_forestPlot(m, model_parameters_args = list(standardize = "refit"))$p


# Odds ratios of a logistic regression model
m_bin <- glm(
  F600 ~ F800_1 + F800_2 + F800_3,
  data = bkw_bin_outcome,
  family = binomial()
)
kda_forestPlot(m_bin, model_parameters_args = list(exponentiate = TRUE))$p
```

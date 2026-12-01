# Predictor importance with dominance analysis

Computes the importance of each predictor with dominance analysis
(Budescu, 1993; Azen & Budescu, 2003), using
[`domir::domin()`](https://jluchman.github.io/domir/reference/domin.html).
The explained variance (\\R^2\\) of the model is decomposed into the
contributions of the individual predictors, taking the correlations
between the predictors into account. This is the default importance
measure of
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
for models with up to 15 predictors.

## Usage

``` r
kda_importance_domir(
  model,
  domir_args = list(sets = NULL, all = NULL, conditional = TRUE, complete = FALSE,
    consmodel = NULL, reverse = FALSE),
  verbose = FALSE
)
```

## Arguments

- model:

  A fitted linear ([`stats::lm()`](https://rdrr.io/r/stats/lm.html)) or
  logistic ([`stats::glm()`](https://rdrr.io/r/stats/glm.html) with
  `family = binomial()`) regression model.

- domir_args:

  A list of further arguments passed to
  [`domir::domin()`](https://jluchman.github.io/domir/reference/domin.html),
  e.g. `sets` (predictors that enter the submodels together) or `all`
  (predictors included in every submodel). A supplied list replaces the
  default list as a whole; arguments not supplied take the defaults of
  [`domir::domin()`](https://jluchman.github.io/domir/reference/domin.html).
  The default computes the general and conditional, but not the complete
  dominance statistics.

- verbose:

  Logical. Whether to print the number of submodels before and a message
  after the dominance analysis. Defaults to `FALSE`.

## Value

A list with the elements:

- `out`: tibble with one row per predictor and the columns `predictor`,
  `Importance_Raw`, `Importance_Ratio`, `Importance_Percent` and
  `Importance_Rank` (see "Details"). The attribute `importance_type` is
  `"R²"`.

- `da`: the dominance analysis object returned by
  [`domir::domin()`](https://jluchman.github.io/domir/reference/domin.html),
  including e.g. the conditional dominance statistics
  (`da$Conditional_Dominance`).

## Details

Dominance analysis fits the model for every subset of the predictors
(\\2^p - 1\\ submodels for \\p\\ predictors) and records how much each
predictor increases the \\R^2\\ when it is added to each subset of the
other predictors. The *general dominance* of a predictor is its average
increase in \\R^2\\, first averaged within each subset size and then
across subset sizes. The general dominance statistics of all predictors
sum to the \\R^2\\ of the full model, so they can be read as the share
of the explained variance attributable to each predictor.

For linear regression models, the fit statistic is \\R^2\\; for logistic
regression models, it is Tjur's \\R^2\\ (Tjur, 2009), both computed with
[`performance::r2()`](https://easystats.github.io/performance/reference/r2.html).

For each predictor:

- `Importance_Raw`: the general dominance statistic (increase in
  \\R^2\\).

- `Importance_Ratio`: the general dominance divided by the \\R^2\\ of
  the full model, i.e. the importances sum to 1.

- `Importance_Percent`: `Importance_Ratio * 100`.

- `Importance_Rank`: the rank of the predictor (1 = most important).

The number of submodels doubles with each additional predictor, so the
computation becomes slow with more than about 15 predictors (32,767
submodels), especially for logistic regression models. In this case, use
[`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md),
which approximates the general dominance statistics.

## References

Azen, R. and Budescu, D. V. (2003). The dominance analysis approach for
comparing predictors in multiple regression. *Psychological Methods,
8*(2), 129-148.
[doi:10.1037/1082-989X.8.2.129](https://doi.org/10.1037/1082-989X.8.2.129)

Budescu, D. V. (1993). Dominance analysis: A new approach to the problem
of relative importance of predictors in multiple regression.
*Psychological Bulletin, 114*(3), 542-551.
[doi:10.1037/0033-2909.114.3.542](https://doi.org/10.1037/0033-2909.114.3.542)

Tjur, T. (2009). Coefficients of determination in logistic regression
models - A new proposal: The coefficient of discrimination. *The
American Statistician, 63*(4), 366-372.
[doi:10.1198/tast.2009.08210](https://doi.org/10.1198/tast.2009.08210)

## See also

Other key driver analysis:
[`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md),
[`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md),
[`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md),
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

imp <- kda_importance_domir(m, verbose = TRUE)
#> ℹ Running dominance analysis with 2^5 = 32 submodels...
#> ✔ Dominance analysis completed.
imp$out
#> # A tibble: 5 × 5
#>   predictor Importance_Raw Importance_Ratio Importance_Percent Importance_Rank
#>   <chr>              <dbl>            <dbl>              <dbl>           <dbl>
#> 1 F800_1            0.0241           0.0869               8.69               5
#> 2 F800_2            0.0627           0.226               22.6                3
#> 3 F800_3            0.0496           0.179               17.9                4
#> 4 F800_4            0.0773           0.279               27.9                1
#> 5 F800_5            0.0636           0.229               22.9                2

# The general dominance statistics sum to the R2 of the model
sum(imp$out$Importance_Raw)
#> [1] 0.2773724

# Logistic regression (binary outcome): decomposition of Tjur's R2
m_bin <- glm(
  F600 ~ F800_1 + F800_2 + F800_3,
  data = bkw_bin_outcome,
  family = binomial()
)
kda_importance_domir(m_bin)$out
#> # A tibble: 3 × 5
#>   predictor Importance_Raw Importance_Ratio Importance_Percent Importance_Rank
#>   <chr>              <dbl>            <dbl>              <dbl>           <dbl>
#> 1 F800_1            0.0161            0.137               13.7               3
#> 2 F800_2            0.0466            0.396               39.6               2
#> 3 F800_3            0.0549            0.466               46.6               1
```

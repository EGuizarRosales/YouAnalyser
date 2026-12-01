# Synthetic BKW Employer Brand Positioning Study Data (Processed)

Processed data created based on
[bkw_missings](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md),
ready for a key driver analysis. Only the dependent variable (F600) and
the 14 independent variables (F800_1 to F800_14) used in the regression
model are included. It is the example data of most `kda_` functions.

## Usage

``` r
bkw_processed
```

## Format

### `bkw_processed`

A tibble with 1,104 rows and 15 columns:

- F600:

  Dependent variable: Wie attraktiv finden Sie die BKW als
  Arbeitgeberin? (1: Überhaupt nicht attraktiv - 7: Sehr attraktiv)

- F800_1, ..., F800_14:

  Independent variables used in the regression model. Main question: Wie
  gut passt die BKW Ihrer Meinung nach zu den folgenden Aspekten, die
  Ihnen bei einem Arbeitgeber wichtig sind? (1: Überhaupt nicht gut - 7:
  Sehr gut); F800_1: "Sicherheit und langfristige Stabilität des
  Arbeitgebers", ... , F800_14: "Diversität, Gleichstellung und
  Inklusion"

## Details

Respondents with a missing value in any of the 15 variables were removed
(listwise deletion,
[`tidyr::drop_na()`](https://tidyr.tidyverse.org/reference/drop_na.html)),
so 1,104 of the 1,216 respondents of
[bkw_missings](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md)
remain (see `data-raw/bkw_processed.R`). All variables are
haven-labelled with variable and value labels.

## See also

Other datasets:
[`bkw_bin`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin.md),
[`bkw_bin_outcome`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md),
[`bkw_bin_predictors`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_predictors.md),
[`bkw_labels`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_labels.md),
[`bkw_missings`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md),
[`bkw_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_synthetic.md),
[`bkw_unlabelled`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_unlabelled.md),
[`chm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/chm_synthetic.md),
[`deka_sample`](https://eguizarrosales.github.io/YouAnalyser/reference/deka_sample.md),
[`sim_segments`](https://eguizarrosales.github.io/YouAnalyser/reference/sim_segments.md),
[`sm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/sm_synthetic.md),
[`yougov_colors`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_colors.md),
[`yougov_palette`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_palette.md)

## Examples

``` r
# Linear regression of the attractiveness on the first three predictors
m <- lm(F600 ~ F800_1 + F800_2 + F800_3, data = bkw_processed)
parameters::model_parameters(m)
#> Parameter   | Coefficient |   SE |        95% CI | t(1100) |      p
#> -------------------------------------------------------------------
#> (Intercept) |        1.54 | 0.16 | [ 1.22, 1.85] |    9.45 | < .001
#> F800 1      |        0.03 | 0.04 | [-0.04, 0.10] |    0.76 | 0.450 
#> F800 2      |        0.32 | 0.04 | [ 0.24, 0.39] |    8.72 | < .001
#> F800 3      |        0.23 | 0.04 | [ 0.16, 0.30] |    6.51 | < .001
#> 
#> Uncertainty intervals (equal-tailed) and p-values (two-tailed) computed
#>   using a Wald t-distribution approximation.

# Importance of the predictors
kda_importance_jrw(m)$out
#> # A tibble: 3 × 8
#>   predictor Raw.RelWeight Rescaled.RelWeight Sign  Importance_Raw
#>   <chr>             <dbl>              <dbl> <chr>          <dbl>
#> 1 F800_2           0.105                46.8 +             0.105 
#> 2 F800_3           0.0813               36.1 +             0.0813
#> 3 F800_1           0.0385               17.1 +             0.0385
#> # ℹ 3 more variables: Importance_Ratio <dbl>, Importance_Percent <dbl>,
#> #   Importance_Rank <int>
```

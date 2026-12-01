# BKW Employer Brand Positioning Study Data (Binary Outcome)

[bkw_processed](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md)
with a binary dependent variable, to illustrate a key driver analysis
with logistic regression (e.g. with
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
which fits a logistic regression model for binary outcomes).

## Usage

``` r
bkw_bin_outcome
```

## Format

### `bkw_bin_outcome`

A tibble with 1,104 rows and 15 columns:

- F600:

  Dependent variable: Wie attraktiv finden Sie die BKW als
  Arbeitgeberin? (0: Nicht attraktiv, 1: Attraktiv)

- F800_1, ..., F800_14:

  Independent variables. Main question: Wie gut passt die BKW Ihrer
  Meinung nach zu den folgenden Aspekten, die Ihnen bei einem
  Arbeitgeber wichtig sind? (1: Überhaupt nicht gut - 7: Sehr gut);
  F800_1: "Sicherheit und langfristige Stabilität des Arbeitgebers", ...
  , F800_14: "Diversität, Gleichstellung und Inklusion"

## Details

The dependent variable `F600` was dichotomized at the middle of the
7-point scale: values of 4 or higher became 1 ("Attraktiv"), values
below 4 became 0 ("Nicht attraktiv"); about 80% of the respondents are
coded 1 (see `data-raw/bkw_bin.R`). The independent variables are
unchanged.

## See also

Other datasets:
[`bkw_bin`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin.md),
[`bkw_bin_predictors`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_predictors.md),
[`bkw_labels`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_labels.md),
[`bkw_missings`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md),
[`bkw_processed`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md),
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
m <- stats::glm(
  F600 ~ F800_1 + F800_2 + F800_3,
  data = bkw_bin_outcome,
  family = stats::binomial()
)
parameters::model_parameters(m, exponentiate = TRUE)
#> Parameter   | Odds Ratio |   SE |       95% CI |     z |      p
#> ---------------------------------------------------------------
#> (Intercept) |       0.10 | 0.04 | [0.05, 0.22] | -5.84 | < .001
#> F800 1      |       0.96 | 0.08 | [0.82, 1.12] | -0.49 | 0.624 
#> F800 2      |       1.52 | 0.13 | [1.28, 1.81] |  4.79 | < .001
#> F800 3      |       1.55 | 0.13 | [1.31, 1.83] |  5.16 | < .001
#> 
#> Uncertainty intervals (profile-likelihood) and p-values (two-tailed)
#>   computed using a Wald z-distribution approximation.
```

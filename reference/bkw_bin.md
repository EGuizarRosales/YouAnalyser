# Synthetic BKW Employer Brand Positioning Study Data (Binary)

[bkw_processed](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md)
with a binary dependent variable *and* binary independent variables, to
illustrate a key driver analysis with logistic regression and
correlations of binary variables (e.g. tetrachoric correlations with
[`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md)).

## Usage

``` r
bkw_bin
```

## Format

### `bkw_bin`

A tibble with 1,104 rows and 15 columns:

- F600:

  Dependent variable: Wie attraktiv finden Sie die BKW als
  Arbeitgeberin? (0: Nicht attraktiv, 1: Attraktiv)

- F800_1, ..., F800_14:

  Independent variables. Main question: Wie gut passt die BKW Ihrer
  Meinung nach zu den folgenden Aspekten, die Ihnen bei einem
  Arbeitgeber wichtig sind? (0: Nicht gut, 1: Gut); F800_1: "Sicherheit
  und langfristige Stabilität des Arbeitgebers", ... , F800_14:
  "Diversität, Gleichstellung und Inklusion"

## Details

All variables were dichotomized at the middle of the 7-point scale:
values of 4 or higher became 1, values below 4 became 0 (see
`data-raw/bkw_bin.R`). The middle category 4 is thus counted as
positive. About 80% of the respondents find the BKW attractive
(`F600 = 1`), and 78% to 91% rate the aspects as good. The variable
labels of
[bkw_processed](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md)
are kept; the value labels are replaced by the two new categories.

See
[bkw_bin_outcome](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md)
and
[bkw_bin_predictors](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_predictors.md)
for data in which only the dependent or only the independent variables
are binary.

## See also

Other datasets:
[`bkw_bin_outcome`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md),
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
table(sjlabelled::as_label(bkw_bin$F600))
#> 
#> Nicht attraktiv       Attraktiv 
#>             218             886 

# Logistic regression with binary predictors
m <- stats::glm(
  F600 ~ F800_1 + F800_2 + F800_3,
  data = bkw_bin,
  family = stats::binomial()
)
parameters::model_parameters(m, exponentiate = TRUE)
#> Parameter   | Odds Ratio |   SE |       95% CI |     z |      p
#> ---------------------------------------------------------------
#> (Intercept) |       0.47 | 0.12 | [0.28, 0.77] | -2.96 | 0.003 
#> F800 1      |       1.17 | 0.34 | [0.66, 2.05] |  0.55 | 0.580 
#> F800 2      |       2.36 | 0.62 | [1.41, 3.92] |  3.30 | < .001
#> F800 3      |       4.63 | 1.05 | [2.96, 7.23] |  6.75 | < .001
#> 
#> Uncertainty intervals (profile-likelihood) and p-values (two-tailed)
#>   computed using a Wald z-distribution approximation.
```

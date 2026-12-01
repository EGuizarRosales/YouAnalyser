# Synthetic BKW Employer Brand Positioning Study Data (With Missing Values)

[bkw_synthetic](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_synthetic.md)
with missing values in the dependent and independent variables, to
illustrate the handling of missing data, e.g. with
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md).

## Usage

``` r
bkw_missings
```

## Format

### `bkw_missings`

A tibble with 1,216 rows and 18 columns, with the same variables as
[bkw_synthetic](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_synthetic.md):

- id:

  unique identifier for each respondent, starting from 1

- country:

  country of the respondent (1: CH, 2: DE)

- cluster:

  job cluster the respondent belongs to (1 to 6, see
  [bkw_synthetic](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_synthetic.md))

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

The missing values were generated with
[`mice::ampute()`](https://amices.org/mice/reference/ampute.html)
(`prop = 0.10`, missing at random (MAR), seed 123) in `F600` and
`F800_1` to `F800_14` (see `data-raw/bkw_synthetic.R`): 112 respondents
(about 10%) have one missing value each. `id`, `country` and `cluster`
are complete.

The data is also available as an SPSS file:
`system.file("extdata", "bkw_missings.sav", package = "YouAnalyser")`.

## See also

Other datasets:
[`bkw_bin`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin.md),
[`bkw_bin_outcome`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md),
[`bkw_bin_predictors`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_predictors.md),
[`bkw_labels`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_labels.md),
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
# Missing values per variable
colSums(is.na(bkw_missings))
#>      id country cluster    F600  F800_1  F800_2  F800_3  F800_4  F800_5  F800_6 
#>       0       0       0       5       6      12       9       7       8       7 
#>  F800_7  F800_8  F800_9 F800_10 F800_11 F800_12 F800_13 F800_14 
#>      10       9       7       9       3       6       8       6 

# Respondents with at least one missing value
sum(!stats::complete.cases(bkw_missings))
#> [1] 112
```

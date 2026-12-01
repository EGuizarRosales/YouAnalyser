# BKW Employer Brand Positioning Study Data (Binary Predictors)

[bkw_processed](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md)
with binary independent variables, to illustrate a key driver analysis
with binary predictors (e.g. aspects that apply or do not apply to a
brand).

## Usage

``` r
bkw_bin_predictors
```

## Format

### `bkw_bin_predictors`

A tibble with 1,104 rows and 15 columns:

- F600:

  Dependent variable: Wie attraktiv finden Sie die BKW als
  Arbeitgeberin? (1: Überhaupt nicht attraktiv - 7: Sehr attraktiv)

- F800_1, ..., F800_14:

  Independent variables. Main question: Wie gut passt die BKW Ihrer
  Meinung nach zu den folgenden Aspekten, die Ihnen bei einem
  Arbeitgeber wichtig sind? (0: Nicht gut, 1: Gut); F800_1: "Sicherheit
  und langfristige Stabilität des Arbeitgebers", ... , F800_14:
  "Diversität, Gleichstellung und Inklusion"

## Details

The independent variables `F800_1` to `F800_14` were dichotomized at the
middle of the 7-point scale: values of 4 or higher became 1 ("Gut"),
values below 4 became 0 ("Nicht gut") (see `data-raw/bkw_bin.R`). The
dependent variable is unchanged. With binary predictors, the performance
of
[`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md)
is the share of respondents who rate an aspect as good.

## See also

Other datasets:
[`bkw_bin`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin.md),
[`bkw_bin_outcome`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md),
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
m <- lm(F600 ~ F800_1 + F800_2 + F800_3, data = bkw_bin_predictors)

# Performance = share of respondents rating the aspect as good
kda_performance(m)$out
#> # A tibble: 3 × 5
#>   predictor Performance_Raw Performance_Ratio Performance_Percent
#>   <chr>               <dbl>             <dbl>               <dbl>
#> 1 F800_1              0.912             0.912                91.2
#> 2 F800_2              0.898             0.898                89.8
#> 3 F800_3              0.886             0.886                88.6
#> # ℹ 1 more variable: Performance_Rank <int>
```

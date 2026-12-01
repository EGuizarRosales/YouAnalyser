# BKW Employer Brand Positioning Study Data (Unlabelled Data)

Data based on
[bkw_processed](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md)
with unlabelled variables. The data contains no variable labels or value
labels, mimicking a typical dataset that a user might have read in from
a .csv or .xlsx file. Together with the codebook
[bkw_labels](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_labels.md),
it illustrates how to label such data with
[`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md).

## Usage

``` r
bkw_unlabelled
```

## Format

### `bkw_unlabelled`

A tibble with 1,104 rows and 15 numeric columns:

- F600:

  Dependent variable: attractiveness of the BKW as an employer (1 - 7)

- F800_1, ..., F800_14:

  Independent variables: fit of the BKW with 14 aspects of an employer
  (1 - 7)

## Details

The labels of
[bkw_processed](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md)
were removed with
[`haven::zap_labels()`](https://haven.tidyverse.org/reference/zap_labels.html)
(see `data-raw/bkw_unlabelled.R`); the values are unchanged. The data is
also available as .csv and .xlsx files:
`system.file("extdata", "bkw_unlabelled.csv", package = "YouAnalyser")`
and
`system.file("extdata", "bkw_unlabelled.xlsx", package = "YouAnalyser")`.

## See also

Other datasets:
[`bkw_bin`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin.md),
[`bkw_bin_outcome`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md),
[`bkw_bin_predictors`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_predictors.md),
[`bkw_labels`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_labels.md),
[`bkw_missings`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md),
[`bkw_processed`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md),
[`bkw_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_synthetic.md),
[`chm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/chm_synthetic.md),
[`deka_sample`](https://eguizarrosales.github.io/YouAnalyser/reference/deka_sample.md),
[`sim_segments`](https://eguizarrosales.github.io/YouAnalyser/reference/sim_segments.md),
[`sm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/sm_synthetic.md),
[`yougov_colors`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_colors.md),
[`yougov_palette`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_palette.md)

## Examples

``` r
# No labels
sjlabelled::get_label(bkw_unlabelled$F600)
#> [1] "Wie attraktiv finden Sie die BKW als Arbeitgeberin?"

# Add the labels from the codebook
bkw_relabelled <- dp_convert_to_labelled(bkw_unlabelled, codebook = bkw_labels)
sjlabelled::get_label(bkw_relabelled$F600)
#> [1] "Wie attraktiv finden Sie die BKW als Arbeitgeberin?"
```

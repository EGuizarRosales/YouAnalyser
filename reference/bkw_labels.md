# BKW Employer Brand Positioning Study Data (Variable and Value Labels)

Codebook with the variable and value labels of
[bkw_processed](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md),
in the format expected by
[`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md).
It is needed to label data that was read in without labels, e.g. from
.csv or .xlsx files (see
[bkw_unlabelled](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_unlabelled.md)).

## Usage

``` r
bkw_labels
```

## Format

### `bkw_labels`

A tibble with 105 rows and 4 columns:

- variable:

  variable name, e.g. `"F600"`

- variable_label:

  variable label, e.g. "Wie attraktiv finden Sie die BKW als
  Arbeitgeberin?"

- value:

  numeric code of the value, e.g. `1`

- value_label:

  label of the value, e.g. "1 - Überhaupt nicht attraktiv"

## Details

The codebook has one row per value label of each variable (15 variables
with 7 value labels each); the variable label is repeated in each row of
a variable (see `data-raw/bkw_unlabelled.R`). The same structure is used
by the codebook template of
[`dp_copy_codebook_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_copy_codebook_template.md).
The codebook is also available as .csv and .xlsx files:
`system.file("extdata", "bkw_labels.csv", package = "YouAnalyser")` and
`system.file("extdata", "bkw_labels.xlsx", package = "YouAnalyser")`.

## See also

Other datasets:
[`bkw_bin`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin.md),
[`bkw_bin_outcome`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md),
[`bkw_bin_predictors`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_predictors.md),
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
# Codebook of the dependent variable
bkw_labels[bkw_labels$variable == "F600", ]
#> # A tibble: 7 × 4
#>   variable variable_label                                      value value_label
#>   <chr>    <chr>                                               <dbl> <chr>      
#> 1 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     1 1 - Überha…
#> 2 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     2 2          
#> 3 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     3 3          
#> 4 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     4 4          
#> 5 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     5 5          
#> 6 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     6 6          
#> 7 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     7 7 - Sehr a…
```

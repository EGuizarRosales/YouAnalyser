# Synthetic CH Media Oneplus Streaming Study Data (Synthetic)

Synthetic data generated from the CH Media Oneplus Streaming Study
conducted in 2025 (14131 Ch Media Oneplus Streaming Markenstudie 2025).
A Van Westendorp Price Sensitivity Meter with Newton Miller Smith
Extension was performed. The data includes the four basic questions
(PSM, `tooCheap`, `cheap`, `tooExpensive`, `expensive`) and the two
extension questions (NMS, `purchaseIntentionCheap` and
`purchaseIntentionExpensive`). It is the example data of the `psm_`
functions.

## Usage

``` r
chm_synthetic
```

## Format

### `chm_synthetic`

A tibble with 815 rows and 8 columns:

- id:

  unique identifier for each respondent, starting from 1

- weight:

  (random) weight for each participant

- tooCheap:

  Price in CHF per month (0 to 600). e.g., "At what price would you
  consider Product X to be priced so low that you would feel the quality
  couldn't be very good?"

- cheap:

  Price in CHF per month (0 to 300). e.g., "At what price would you
  consider Product X to be a bargain - a great buy for the money?"

- tooExpensive:

  Price in CHF per month (0 to 800). e.g., "At what price would you
  consider Product X to be so expensive that you would not consider
  buying it?"

- expensive:

  Price in CHF per month (0 to 700). e.g., "At what price would you
  consider Product X starting to get expensive, so that it is not out of
  the question, but you would have to give some thought to buying it?"

- purchaseIntentionCheap:

  e.g., "How likely are you to purchase Product X at \[pipe answer from
  cheap\]? (1: sehr unwahrscheinlich, 2: eher unwahrscheinlich, 3:
  vielleicht ja, vielleicht nein, 4: eher wahrscheinlich, 5: sehr
  wahrscheinlich)"

- purchaseIntentionExpensive:

  e.g., "How likely are you to purchase Product X at \[pipe answer from
  expensive\]? (1: sehr unwahrscheinlich, 2: eher unwahrscheinlich, 3:
  vielleicht ja, vielleicht nein, 4: eher wahrscheinlich, 5: sehr
  wahrscheinlich)"

## Details

The respondents were asked about the monthly price (in CHF) of a video
streaming service with Swiss and international content. Respondents with
a missing or "weiss nicht" answer to any of the six questions were
excluded, and the data was generated with
[`synthpop::syn()`](https://rdrr.io/pkg/synthpop/man/syn.html) (CART
method, seed 123) from the remaining respondents (see
`data-raw/chm_synthetic.R`). It reproduces the distributions of and the
relationships between the answers, but contains no real respondents.

The answers are not necessarily consistent (e.g. *too cheap* higher than
*cheap*); use `validate = TRUE` in
[`psm_analysis()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis.html)
to keep only the respondents with consistent answers. The `weight` is a
random weight (normally distributed with mean 1 and SD 0.23, truncated
to 0.5 to 2), not a real survey weight; it serves to illustrate
[`psm_analysis_weighted()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis_weighted.html).

The variables are haven-labelled with the original (German) variable
labels. Convert the data with
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) before
passing it to
[`psm_analysis()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis.html).

## See also

Other datasets:
[`bkw_bin`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin.md),
[`bkw_bin_outcome`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md),
[`bkw_bin_predictors`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_predictors.md),
[`bkw_labels`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_labels.md),
[`bkw_missings`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md),
[`bkw_processed`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md),
[`bkw_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_synthetic.md),
[`bkw_unlabelled`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_unlabelled.md),
[`deka_sample`](https://eguizarrosales.github.io/YouAnalyser/reference/deka_sample.md),
[`sim_segments`](https://eguizarrosales.github.io/YouAnalyser/reference/sim_segments.md),
[`sm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/sm_synthetic.md),
[`yougov_colors`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_colors.md),
[`yougov_palette`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_palette.md)

## Examples

``` r
psm <- psm_analysis(
  data = as.data.frame(chm_synthetic),
  toocheap = "tooCheap",
  cheap = "cheap",
  expensive = "expensive",
  tooexpensive = "tooExpensive",
  validate = TRUE
)
summary(psm)
#> Van Westendorp Price Sensitivity Meter Analysis
#> 
#> Accepted Price Range: 6.07 - 19.42 
#> Indifference Price Point: 14.12796 
#> Optimal Price Point: 9.594203 
#> 
#> ---
#> 619 cases with individual price preferences were analyzed (unweighted data).
#> Total data set consists of 815 cases. Analysis was limited to cases with transitive price preferences.
#> (Removed: n = 196 / 24% of data)
```

# Synthetic BKW Employer Brand Positioning Study Data (Synthetic)

Synthetic data generated from the BKW Employer Brand Positioning Study
conducted in 2026 (14713 BKW Zielgruppenumfrage
Arbeitgeberpositionierung 2026). Key Driver Analyses (linear regression
with dominance analysis) were performed. The data includes the dependent
variable (F600) and 14 independent variables (F800_1 to F800_14) used in
the regression model. Additional grouping variables (country and
cluster) are included to allow for subgroup analyses.

## Usage

``` r
bkw_synthetic
```

## Format

### `bkw_synthetic`

A tibble with 1,216 rows and 18 columns:

- id:

  unique identifier for each respondent, starting from 1

- country:

  country of the respondent (1: CH, 2: DE)

- cluster:

  job cluster the respondent belongs to (1: Betrieb, Installation &
  Instandhaltung von Anlagen und Netzen, 2: Planung, Projektierung,
  Engineering, Architektur & Bauplanung, 3: Energie-, Finanz- &
  Commodity-Handel / Trading & Marktsteuerung, 4: IT, Software, Daten &
  digitale Lösungen, 5: Support- & Querschnittsfunktionen, 6: Early
  Careers)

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

The data was generated with
[`synthpop::syn()`](https://rdrr.io/pkg/synthpop/man/syn.html) (CART
method, seed 123) from the respondents of the original study who
answered `F600` (see `data-raw/bkw_synthetic.R`). It reproduces the
distributions of and the relationships between the variables, but
contains no real respondents.

All variables are haven-labelled with variable and value labels, as if
read from an SPSS file. The data is also available as an SPSS file:
`system.file("extdata", "bkw_synthetic.sav", package = "YouAnalyser")`.

The other `bkw_` datasets are derived from this one:

- [bkw_missings](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md):
  with missing values.

- [bkw_processed](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md):
  complete cases of the regression variables of
  [bkw_missings](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md).

- [bkw_bin](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin.md),
  [bkw_bin_outcome](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md),
  [bkw_bin_predictors](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_predictors.md):
  [bkw_processed](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md)
  with dichotomized variables.

- [bkw_unlabelled](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_unlabelled.md),
  [bkw_labels](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_labels.md):
  [bkw_processed](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md)
  without labels, and the labels as a separate codebook.

## See also

Other datasets:
[`bkw_bin`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin.md),
[`bkw_bin_outcome`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md),
[`bkw_bin_predictors`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_predictors.md),
[`bkw_labels`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_labels.md),
[`bkw_missings`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md),
[`bkw_processed`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md),
[`bkw_unlabelled`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_unlabelled.md),
[`chm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/chm_synthetic.md),
[`deka_sample`](https://eguizarrosales.github.io/YouAnalyser/reference/deka_sample.md),
[`sim_segments`](https://eguizarrosales.github.io/YouAnalyser/reference/sim_segments.md),
[`sm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/sm_synthetic.md),
[`yougov_colors`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_colors.md),
[`yougov_palette`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_palette.md)

## Examples

``` r
# Variable and value labels
sjlabelled::get_label(bkw_synthetic$F600)
#> [1] "Wie attraktiv finden Sie die BKW als Arbeitgeberin?"
sjlabelled::get_labels(bkw_synthetic$F600, values = "p")
#> [1] "[1] 1 - Überhaupt nicht attraktiv" "[2] 2"                            
#> [3] "[3] 3"                             "[4] 4"                            
#> [5] "[5] 5"                             "[6] 6"                            
#> [7] "[7] 7 - Sehr attraktiv"           

# Respondents per country
table(sjlabelled::as_label(bkw_synthetic$country))
#> 
#>  CH  DE 
#> 855 361 
```

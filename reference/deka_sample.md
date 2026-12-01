# Anonymized Random Subsample of a DEKA Study

Randomly subsampled data from a DEKA study, containing three variables
(q120, q117, q118) related to assets and income. The data only serves as
illustrative example for the handling of user-defined missing values,
e.g. with
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md).

## Usage

``` r
deka_sample
```

## Format

### `deka_sample`

A tibble with 1,000 rows and 3 columns:

- q120:

  Household financial assets (savings, shares, funds, deposits, ...); 15
  categories (1: "ich habe kein Vermögen", 2: "unter 2.500 Euro", ...,
  15: "1 Mio. Euro und mehr") and 977: "keine Angabe"

- q117:

  Household net income per month; 13 categories (1: "unter EUR 500",
  ..., 13: "EUR 10.000 und mehr") and 777: "keine Angabe"

- q118:

  Individual net income per month; 13 categories as in `q117`, 14: "habe
  kein persönliches Einkommen" and 777: "keine Angabe"

## Details

The 1,000 respondents were sampled with replacement (seed 123) from the
original study (see `data-raw/deka.R`), so some respondents occur more
than once. The variables are haven-labelled with the original variable
and value labels (in German).

The missing codes are ordinary labelled values (not declared as
user-defined missing values) and must be recoded to `NA` before an
analysis:

- 977 (`q120`) and 777 (`q117`, `q118`) = "keine Angabe" (no answer).

- 14 in `q118` = "habe kein persönliches Einkommen" (no personal income)
  is not an income category either, whereas 14 in `q120` is a valid
  answer ("500.000 bis unter 1 Mio. Euro"). Such codes must be recoded
  in the variables concerned only (see
  [`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md)).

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
[`chm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/chm_synthetic.md),
[`sim_segments`](https://eguizarrosales.github.io/YouAnalyser/reference/sim_segments.md),
[`sm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/sm_synthetic.md),
[`yougov_colors`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_colors.md),
[`yougov_palette`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_palette.md)

## Examples

``` r
dp_inspect_codebook(deka_sample)
#> data (1000 rows and 3 variables, 3 shown)
#> 
#> ID | Name | Label                      | Type    | Missings | Values
#> ---+------+----------------------------+---------+----------+-------
#> 1  | q120 | Und wie hoch               | numeric | 0 (0.0%) |      1
#>    |      | ist in etwa                |         |          |      2
#>    |      | das Geld- und              |         |          |      3
#>    |      | Wertpapiervermögen         |         |          |      4
#>    |      | in Ihrem                   |         |          |      5
#>    |      | Haushalt, also             |         |          |      6
#>    |      | die Summe                  |         |          |      7
#>    |      | aller                      |         |          |      8
#>    |      | Geldanlagen                |         |          |      9
#>    |      | wie z.B.                   |         |          |     10
#>    |      | Sparanlagen,               |         |          |     11
#>    |      | Aktien,                    |         |          |     12
#>    |      | Investmentfonds,           |         |          |     13
#>    |      | Festgeld,                  |         |          |     14
#>    |      | Tagesgeld,                 |         |          |     15
#>    |      | Girokonto                  |         |          |    977
#> ---+------+----------------------------+---------+----------+-------
#> 2  | q117 | Wie hoch ist               | numeric | 0 (0.0%) |      1
#>    |      | das                        |         |          |      2
#>    |      | Nettoeinkommen             |         |          |      3
#>    |      | Ihres gesamten             |         |          |      4
#>    |      | Haushaltes pro             |         |          |      5
#>    |      | Monat?                     |         |          |      6
#>    |      |                            |         |          |      7
#>    |      |                            |         |          |      8
#>    |      |                            |         |          |      9
#>    |      |                            |         |          |     10
#>    |      |                            |         |          |     11
#>    |      |                            |         |          |     12
#>    |      |                            |         |          |     13
#>    |      |                            |         |          |    777
#> ---+------+----------------------------+---------+----------+-------
#> 3  | q118 | Wie hoch ist               | numeric | 0 (0.0%) |      1
#>    |      | Ihr                        |         |          |      2
#>    |      | persönliches               |         |          |      3
#>    |      | Nettoeinkommen             |         |          |      4
#>    |      | pro Monat?                 |         |          |      5
#>    |      | Hiermit ist                |         |          |      6
#>    |      |                            |         |          |      7
#>    |      |                            |         |          |      8
#>    |      | Einkommen nach             |         |          |      9
#>    |      | Abzug von                  |         |          |     10
#>    |      | Steuern und                |         |          |     11
#>    |      | Sozialversicherungsabgaben |         |          |     12
#>    |      | gemeint.                   |         |          |     13
#>    |      |                            |         |          |     14
#>    |      |                            |         |          |    777
#> --------------------------------------------------------------------
#> 
#> ID | Value Labels       |           N
#> ---+--------------------+------------
#> 1  | ich habe kein...   | 231 (23.1%)
#>    | unter 2.500...     |  78 ( 7.8%)
#>    | 2.500 bis unter... |  65 ( 6.5%)
#>    | 5.000 bis unter... |  62 ( 6.2%)
#>    | 10.000 bis...      |  51 ( 5.1%)
#>    | 20.000 bis...      |  58 ( 5.8%)
#>    | 30.000 bis...      |  55 ( 5.5%)
#>    | 50.000 bis...      |  29 ( 2.9%)
#>    | 70.000 bis...      |  44 ( 4.4%)
#>    | 100.000 bis...     |  41 ( 4.1%)
#>    | 150.000 bis...     |  21 ( 2.1%)
#>    | 200.000 bis...     |   7 ( 0.7%)
#>    | 250.000 bis...     |  24 ( 2.4%)
#>    | 500.000 bis...     |  12 ( 1.2%)
#>    | 1 Mio. Euro und... |  12 ( 1.2%)
#>    | keine Angabe       | 210 (21.0%)
#> ---+--------------------+------------
#> 2  | unter EUR 500      |  14 ( 1.4%)
#>    | EUR 500 bis...     |  45 ( 4.5%)
#>    | EUR 1.000 bis...   |  64 ( 6.4%)
#>    | EUR 1.500 bis...   |  88 ( 8.8%)
#>    | EUR 2.000 bis...   |  87 ( 8.7%)
#>    | EUR 2.500 bis...   |  82 ( 8.2%)
#>    | EUR 3.000 bis...   |  89 ( 8.9%)
#>    | EUR 3.500 bis...   |  90 ( 9.0%)
#>    | EUR 4.000 bis...   |  81 ( 8.1%)
#>    | EUR 4.500 bis...   |  62 ( 6.2%)
#>    | 5.000 Euro bis...  |  81 ( 8.1%)
#>    | 7.500 Euro bis...  |  55 ( 5.5%)
#>    | EUR 10.000 und...  |  20 ( 2.0%)
#>    | keine Angabe       | 142 (14.2%)
#> ---+--------------------+------------
#> 3  | unter EUR 500      |  46 ( 4.6%)
#>    | EUR 500 bis...     |  87 ( 8.7%)
#>    | EUR 1.000 bis...   | 125 (12.5%)
#>    | EUR 1.500 bis...   | 111 (11.1%)
#>    | EUR 2.000 bis...   | 139 (13.9%)
#>    | EUR 2.500 bis...   |  99 ( 9.9%)
#>    | EUR 3.000 bis...   |  80 ( 8.0%)
#>    | EUR 3.500 bis...   |  63 ( 6.3%)
#>    | EUR 4.000 bis...   |  36 ( 3.6%)
#>    | EUR 4.500 bis...   |  33 ( 3.3%)
#>    | 5.000 Euro bis...  |  17 ( 1.7%)
#>    | 7.500 Euro bis...  |   7 ( 0.7%)
#>    | EUR 10.000 und...  |   8 ( 0.8%)
#>    | habe kein...       |  18 ( 1.8%)
#>    | keine Angabe       | 131 (13.1%)
#> -------------------------------------

# Recode "keine Angabe" to NA
deka_recoded <- dp_recode_missing(deka_sample, missing_values = c(777, 977))
#> ✔ User-defined missing values recoded to NA for values: 777 and 977.
#> ℹ Check the result with `dp_inspect_codebook()`: the recoded values are counted
#>   as missings and their labels are removed.
#> ℹ To remove respondents with missing values, use `tidyr::drop_na()`.
colSums(is.na(deka_recoded))
#> q120 q117 q118 
#>  210  142  131 
```

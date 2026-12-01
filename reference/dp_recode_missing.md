# Recode user-defined missing values to NA

Survey data often codes non-substantive answers such as "weiss nicht" or
"keine Angabe" with special values (e.g. 99, 777, 977). These
*user-defined missing values* must be recoded to `NA` before an
analysis, otherwise they are treated as valid answers and distort means,
correlations and models. `dp_recode_missing()` recodes the given values
to `NA` in all variables of `data` and removes their value labels.

Called without `missing_values`, the function recodes nothing, but stops
with a list of suspicious values per variable and a suggestion for
`missing_values`.

## Usage

``` r
dp_recode_missing(data, missing_values = NULL)
```

## Arguments

- data:

  A data frame, typically a labelled data frame as read from an SPSS
  file with `haven::read_sav(path, user_na = TRUE)`.

- missing_values:

  A numeric vector of the values to recode to `NA`, e.g. `c(777, 977)`.
  If `NULL` (default), nothing is recoded: the function stops with an
  error that lists suspicious values (see Details).

## Value

`data`, with all values in `missing_values` recoded to `NA` and their
value labels removed. All other values and labels are unchanged. A
message confirms the recoding. With `missing_values = NULL`, an error
listing the suspicious values.

## Details

**Detection of suspicious values.** With `missing_values = NULL`, the
value labels of every variable are scanned for values `<= 0` or `>= 99`,
the usual ranges of missing codes. Only *labelled* values are
considered. The rule is a heuristic and has to be checked against the
codebook
([`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md)):
it misses missing codes within the range of the scale (e.g. 14 = "habe
kein persönliches Einkommen" in `deka_sample$q118`), and it flags valid
values such as 0 = "No" in 0/1 variables or 0 = "0 Kinder".

**Recoding.** All values of `data` that are in `missing_values` are set
to `NA`, in *every* variable, and their value labels are removed. If a
variable has user-defined missing values in the SPSS sense (class
`haven_labelled_spss`, read with
`haven::read_sav(path, user_na = TRUE)`), the recoded values are also
removed from its `na_values` attribute.

**Codes that are missing in only some variables.** The same code can
mean "missing" in one variable and be a valid answer in another. In
[deka_sample](https://eguizarrosales.github.io/YouAnalyser/reference/deka_sample.md),
for example, 14 means "habe kein persönliches Einkommen" (no personal
income) in `q118`, but "500.000 bis unter 1 Mio. Euro" in `q120`.
Recoding 14 in the whole data frame would delete valid answers of
`q120`. In this case, apply the function only to the variables
concerned, i.e. to a subset of the data frame, and assign the result
back:

    data[c("q118")] <- dp_recode_missing(data[c("q118")], missing_values = 14)

or, with dplyr,
`dplyr::mutate(data, dp_recode_missing(dplyr::pick(q118), missing_values = 14))`.
See the examples.

## See also

[`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md)
to find the missing codes and to check the result,
[`tidyr::drop_na()`](https://tidyr.tidyverse.org/reference/drop_na.html)
to remove respondents with missing values,
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
to impute them instead,
[`vignette("dp")`](https://eguizarrosales.github.io/YouAnalyser/articles/dp.md)
for the complete data processing workflow.

Other data processing:
[`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md),
[`dp_copy_codebook_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_copy_codebook_template.md),
[`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md),
[`dp_label_automatically()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_label_automatically.md)

## Examples

``` r
# 1. Find the missing codes: 977 and 777 = "keine Angabe"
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

# Without `missing_values`, the function lists suspicious values
try(dp_recode_missing(deka_sample))
#> Error in dp_recode_missing(deka_sample) : 
#>   ✖ Missing values not provided.
#> ℹ Suspicious values were detected in the following variables:
#> ℹ `q120`: "977"
#> ℹ `q117`: "777"
#> ℹ `q118`: "777"
#> ℹ Consider setting `missing_values`: `missing_values = c(777, 977)`

# 2. Recode codes that mean "missing" in all variables
deka_recoded <- dp_recode_missing(deka_sample, missing_values = c(777, 977))
#> ✔ User-defined missing values recoded to NA for values: 777 and 977.
#> ℹ Check the result with `dp_inspect_codebook()`: the recoded values are counted
#>   as missings and their labels are removed.
#> ℹ To remove respondents with missing values, use `tidyr::drop_na()`.
dp_inspect_codebook(deka_recoded)
#> data (1000 rows and 3 variables, 3 shown)
#> 
#> ID | Name | Label                      | Type    |    Missings | Values
#> ---+------+----------------------------+---------+-------------+-------
#> 1  | q120 | Und wie hoch               | numeric | 210 (21.0%) |      1
#>    |      | ist in etwa                |         |             |      2
#>    |      | das Geld- und              |         |             |      3
#>    |      | Wertpapiervermögen         |         |             |      4
#>    |      | in Ihrem                   |         |             |      5
#>    |      | Haushalt, also             |         |             |      6
#>    |      | die Summe                  |         |             |      7
#>    |      | aller                      |         |             |      8
#>    |      | Geldanlagen                |         |             |      9
#>    |      | wie z.B.                   |         |             |     10
#>    |      | Sparanlagen,               |         |             |     11
#>    |      | Aktien,                    |         |             |     12
#>    |      | Investmentfonds,           |         |             |     13
#>    |      | Festgeld,                  |         |             |     14
#>    |      | Tagesgeld,                 |         |             |     15
#> ---+------+----------------------------+---------+-------------+-------
#> 2  | q117 | Wie hoch ist               | numeric | 142 (14.2%) |      1
#>    |      | das                        |         |             |      2
#>    |      | Nettoeinkommen             |         |             |      3
#>    |      | Ihres gesamten             |         |             |      4
#>    |      | Haushaltes pro             |         |             |      5
#>    |      | Monat?                     |         |             |      6
#>    |      |                            |         |             |      7
#>    |      |                            |         |             |      8
#>    |      |                            |         |             |      9
#>    |      |                            |         |             |     10
#>    |      |                            |         |             |     11
#>    |      |                            |         |             |     12
#>    |      |                            |         |             |     13
#> ---+------+----------------------------+---------+-------------+-------
#> 3  | q118 | Wie hoch ist               | numeric | 131 (13.1%) |      1
#>    |      | Ihr                        |         |             |      2
#>    |      | persönliches               |         |             |      3
#>    |      | Nettoeinkommen             |         |             |      4
#>    |      | pro Monat?                 |         |             |      5
#>    |      | Hiermit ist                |         |             |      6
#>    |      |                            |         |             |      7
#>    |      |                            |         |             |      8
#>    |      | Einkommen nach             |         |             |      9
#>    |      | Abzug von                  |         |             |     10
#>    |      | Steuern und                |         |             |     11
#>    |      | Sozialversicherungsabgaben |         |             |     12
#>    |      | gemeint.                   |         |             |     13
#>    |      |                            |         |             |     14
#> -----------------------------------------------------------------------
#> 
#> ID | Value Labels       |           N
#> ---+--------------------+------------
#> 1  | ich habe kein...   | 231 (29.2%)
#>    | unter 2.500...     |  78 ( 9.9%)
#>    | 2.500 bis unter... |  65 ( 8.2%)
#>    | 5.000 bis unter... |  62 ( 7.8%)
#>    | 10.000 bis...      |  51 ( 6.5%)
#>    | 20.000 bis...      |  58 ( 7.3%)
#>    | 30.000 bis...      |  55 ( 7.0%)
#>    | 50.000 bis...      |  29 ( 3.7%)
#>    | 70.000 bis...      |  44 ( 5.6%)
#>    | 100.000 bis...     |  41 ( 5.2%)
#>    | 150.000 bis...     |  21 ( 2.7%)
#>    | 200.000 bis...     |   7 ( 0.9%)
#>    | 250.000 bis...     |  24 ( 3.0%)
#>    | 500.000 bis...     |  12 ( 1.5%)
#>    | 1 Mio. Euro und... |  12 ( 1.5%)
#> ---+--------------------+------------
#> 2  | unter EUR 500      |  14 ( 1.6%)
#>    | EUR 500 bis...     |  45 ( 5.2%)
#>    | EUR 1.000 bis...   |  64 ( 7.5%)
#>    | EUR 1.500 bis...   |  88 (10.3%)
#>    | EUR 2.000 bis...   |  87 (10.1%)
#>    | EUR 2.500 bis...   |  82 ( 9.6%)
#>    | EUR 3.000 bis...   |  89 (10.4%)
#>    | EUR 3.500 bis...   |  90 (10.5%)
#>    | EUR 4.000 bis...   |  81 ( 9.4%)
#>    | EUR 4.500 bis...   |  62 ( 7.2%)
#>    | 5.000 Euro bis...  |  81 ( 9.4%)
#>    | 7.500 Euro bis...  |  55 ( 6.4%)
#>    | EUR 10.000 und...  |  20 ( 2.3%)
#> ---+--------------------+------------
#> 3  | unter EUR 500      |  46 ( 5.3%)
#>    | EUR 500 bis...     |  87 (10.0%)
#>    | EUR 1.000 bis...   | 125 (14.4%)
#>    | EUR 1.500 bis...   | 111 (12.8%)
#>    | EUR 2.000 bis...   | 139 (16.0%)
#>    | EUR 2.500 bis...   |  99 (11.4%)
#>    | EUR 3.000 bis...   |  80 ( 9.2%)
#>    | EUR 3.500 bis...   |  63 ( 7.2%)
#>    | EUR 4.000 bis...   |  36 ( 4.1%)
#>    | EUR 4.500 bis...   |  33 ( 3.8%)
#>    | 5.000 Euro bis...  |  17 ( 2.0%)
#>    | 7.500 Euro bis...  |   7 ( 0.8%)
#>    | EUR 10.000 und...  |   8 ( 0.9%)
#>    | habe kein...       |  18 ( 2.1%)
#> -------------------------------------

# 3. Recode a code that means "missing" in one variable only: in q118,
# 14 = "habe kein persönliches Einkommen" is not an income category,
# but in q120, 14 = "500.000 bis unter 1 Mio. Euro" is a valid answer.
# Recode 14 in a subset of the data frame (here only q118):
deka_recoded["q118"] <- dp_recode_missing(
  deka_recoded["q118"],
  missing_values = 14
)
#> ✔ User-defined missing values recoded to NA for values: 14.
#> ℹ Check the result with `dp_inspect_codebook()`: the recoded values are counted
#>   as missings and their labels are removed.
#> ℹ To remove respondents with missing values, use `tidyr::drop_na()`.
table(deka_recoded$q118, useNA = "ifany") # 14 is now NA
#> 
#>    1    2    3    4    5    6    7    8    9   10   11   12   13 <NA> 
#>   46   87  125  111  139   99   80   63   36   33   17    7    8  149 
table(deka_recoded$q120, useNA = "ifany") # 14 is unchanged
#> 
#>    1    2    3    4    5    6    7    8    9   10   11   12   13   14   15 <NA> 
#>  231   78   65   62   51   58   55   29   44   41   21    7   24   12   12  210 

# The same with dplyr
deka_recoded <- deka_sample |>
  dp_recode_missing(missing_values = c(777, 977)) |>
  dplyr::mutate(dp_recode_missing(dplyr::pick(q118), missing_values = 14))
#> ✔ User-defined missing values recoded to NA for values: 777 and 977.
#> ℹ Check the result with `dp_inspect_codebook()`: the recoded values are counted
#>   as missings and their labels are removed.
#> ℹ To remove respondents with missing values, use `tidyr::drop_na()`.
#> ✔ User-defined missing values recoded to NA for values: 14.
#> ℹ Check the result with `dp_inspect_codebook()`: the recoded values are counted
#>   as missings and their labels are removed.
#> ℹ To remove respondents with missing values, use `tidyr::drop_na()`.

# Do NOT recode 14 in the whole data frame: this also deletes the valid
# answers "500.000 bis unter 1 Mio. Euro" of q120
wrong <- dp_recode_missing(deka_sample, missing_values = c(14, 777, 977))
#> ✔ User-defined missing values recoded to NA for values: 14, 777, and 977.
#> ℹ Check the result with `dp_inspect_codebook()`: the recoded values are counted
#>   as missings and their labels are removed.
#> ℹ To remove respondents with missing values, use `tidyr::drop_na()`.
sum(deka_sample$q120 == 14) # valid answers before
#> [1] 12
sum(wrong$q120 == 14, na.rm = TRUE) # lost
#> [1] 0

# 4. Remove respondents with missing values (if appropriate)
deka_complete <- tidyr::drop_na(deka_recoded)
nrow(deka_complete)
#> [1] 751
```

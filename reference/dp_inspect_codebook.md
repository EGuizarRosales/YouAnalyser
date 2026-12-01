# Inspect the codebook of a labelled data frame

Prints a compact codebook of a (labelled) data frame to the console: for
each variable its name, variable label, type, number of missing values,
and the frequency of each value together with its value label. Use it
right after importing a dataset, to see what the variables measure and
which codes they use (e.g. 977 = "keine Angabe"), and after every
processing step (e.g.
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md),
[`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md),
[`dp_label_automatically()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_label_automatically.md))
to check that it worked as expected.

## Usage

``` r
dp_inspect_codebook(
  data,
  variable_label_width = 15,
  value_label_width = 15,
  max_values = 30,
  ...
)
```

## Arguments

- data:

  A data frame, typically a labelled data frame as read from an SPSS
  file with `haven::read_sav(path, user_na = TRUE)`. Unlabelled data
  frames work as well (the label columns are then empty).

- variable_label_width, value_label_width:

  A single integer: the number of characters after which variable labels
  and value labels are wrapped.

- max_values:

  A single integer: the maximum number of distinct values shown per
  variable. Variables with more values (e.g. ids or open numeric
  answers) are truncated.

- ...:

  Further arguments passed to
  [`datawizard::data_codebook()`](https://easystats.github.io/datawizard/reference/data_codebook.html),
  e.g. `select` to show only some variables or `range_at` to summarize
  numeric variables with many values as a range.

## Value

A `data_codebook` data frame, which prints as the codebook. Called
mainly for the printed output.

## Details

The function is a thin wrapper around
[`datawizard::data_codebook()`](https://easystats.github.io/datawizard/reference/data_codebook.html)
with defaults that suit survey data with long variable labels: labels
are wrapped after 15 characters and up to 30 distinct values are shown
per variable.

Note that the codebook counts the *observed* values of a variable. User-
defined missing values (e.g. 99 = "weiss nicht") are therefore listed as
regular values until they are recoded to `NA` with
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md).
Values that occur in the data but have no value label are shown without
a label, and value labels that never occur are not shown.

## See also

[`vignette("dp")`](https://eguizarrosales.github.io/YouAnalyser/articles/dp.md)
for the complete data processing workflow.

Other data processing:
[`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md),
[`dp_copy_codebook_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_copy_codebook_template.md),
[`dp_label_automatically()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_label_automatically.md),
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md)

## Examples

``` r
# Three income and asset questions; note the codes 777 and 977
# ("keine Angabe") at the end of the value labels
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

# Wider labels and only some variables
dp_inspect_codebook(
  bkw_processed[c("F600", "F800_1")],
  variable_label_width = 40,
  value_label_width = 30
)
#> data (1104 rows and 2 variables, 2 shown)
#> 
#> ID | Name   | Label                                  | Type    | Missings
#> ---+--------+----------------------------------------+---------+---------
#> 1  | F600   | Wie attraktiv finden Sie die BKW als   | numeric | 0 (0.0%)
#>    |        | Arbeitgeberin?                         |         |         
#>    |        |                                        |         |         
#>    |        |                                        |         |         
#>    |        |                                        |         |         
#>    |        |                                        |         |         
#>    |        |                                        |         |         
#> ---+--------+----------------------------------------+---------+---------
#> 2  | F800_1 | Sicherheit und langfristige Stabilität | numeric | 0 (0.0%)
#>    |        | des Arbeitgebers                       |         |         
#>    |        |                                        |         |         
#>    |        |                                        |         |         
#>    |        |                                        |         |         
#>    |        |                                        |         |         
#>    |        |                                        |         |         
#> -------------------------------------------------------------------------
#> 
#> ID | Values | Value Labels                  |           N
#> ---+--------+-------------------------------+------------
#> 1  |      1 | 1 - Überhaupt nicht attraktiv |  42 ( 3.8%)
#>    |      2 | 2                             |  49 ( 4.4%)
#>    |      3 | 3                             | 127 (11.5%)
#>    |      4 | 4                             | 443 (40.1%)
#>    |      5 | 5                             | 282 (25.5%)
#>    |      6 | 6                             | 100 ( 9.1%)
#>    |      7 | 7 - Sehr attraktiv            |  61 ( 5.5%)
#> ---+--------+-------------------------------+------------
#> 2  |      1 | Überhaupt nicht gut  1        |  11 ( 1.0%)
#>    |      2 | 2                             |  21 ( 1.9%)
#>    |      3 | 3                             |  65 ( 5.9%)
#>    |      4 | 4                             | 295 (26.7%)
#>    |      5 | 5                             | 256 (23.2%)
#>    |      6 | 6                             | 300 (27.2%)
#>    |      7 | Sehr gut  7                   | 156 (14.1%)
#> ---------------------------------------------------------

# Unlabelled data: the label columns are empty
dp_inspect_codebook(bkw_unlabelled[c("F600", "F800_1")])
#> data (1104 rows and 2 variables, 2 shown)
#> 
#> ID | Name   | Label          | Type    | Missings | Values |    N
#> ---+--------+----------------+---------+----------+--------+-----
#> 1  | F600   | Wie attraktiv  | numeric | 0 (0.0%) | [1, 7] | 1104
#>    |        | finden Sie die |         |          |        |     
#>    |        | BKW als        |         |          |        |     
#>    |        | Arbeitgeberin? |         |          |        |     
#> ---+--------+----------------+---------+----------+--------+-----
#> 2  | F800_1 | Sicherheit und | numeric | 0 (0.0%) | [1, 7] | 1104
#>    |        | langfristige   |         |          |        |     
#>    |        | Stabilität des |         |          |        |     
#>    |        | Arbeitgebers   |         |          |        |     
#> -----------------------------------------------------------------
```

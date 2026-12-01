# Convert a data frame to a labelled data frame using a codebook

Adds variable labels and value labels from a codebook to an unlabelled
data frame, e.g. one read from a `.csv` or `.xlsx` file. The result is a
labelled data frame, as if the data had been read from an SPSS file with
[`haven::read_sav()`](https://haven.tidyverse.org/reference/read_spss.html),
and can be used with all functions of YouAnalyser and saved as `.sav`
file with
[`haven::write_sav()`](https://haven.tidyverse.org/reference/read_spss.html).

## Usage

``` r
dp_convert_to_labelled(data, codebook)
```

## Arguments

- data:

  A data frame to be labelled, e.g. read with
  [`openxlsx::read.xlsx()`](https://rdrr.io/pkg/openxlsx/man/read.xlsx.html)
  or [`utils::read.csv()`](https://rdrr.io/r/utils/read.table.html).

- codebook:

  A data frame with the columns `variable`, `variable_label`, `value`
  and `value_label`, in long format (one row per value). All variables
  in `codebook$variable` must exist in `data`.

## Value

`data` as a tibble, in which all variables listed in `codebook` are
`haven_labelled` vectors with a variable label (attribute `label`) and
value labels (attribute `labels`).

## Details

The codebook is in *long* format with one row per value (see
[`dp_copy_codebook_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_copy_codebook_template.md)
for a template). For every variable listed in the codebook, the function

1.  collects the value labels from the columns `value` and
    `value_label`,

2.  converts the variable with
    [`haven::labelled()`](https://haven.tidyverse.org/reference/labelled.html),
    using these value labels and the `variable_label` as variable label.

Variables of `data` that are not listed in the codebook are left
unchanged. Values that occur in the data but are not listed in the
codebook remain valid values without a label (check with
[`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md)).

The column `value` must have the same type as the variables in `data`
(numeric codes for numeric variables, which is the usual case), and the
`variable_label` must be identical in all rows of a variable.

## See also

[`dp_label_automatically()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_label_automatically.md)
to label data without a codebook,
[`vignette("dp")`](https://eguizarrosales.github.io/YouAnalyser/articles/dp.md)
for the complete data processing workflow.

Other data processing:
[`dp_copy_codebook_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_copy_codebook_template.md),
[`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md),
[`dp_label_automatically()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_label_automatically.md),
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md)

## Examples

``` r
# `bkw_unlabelled` has no variable labels or value labels
head(bkw_unlabelled, 3)
#> # A tibble: 3 × 15
#>    F600 F800_1 F800_2 F800_3 F800_4 F800_5 F800_6 F800_7 F800_8 F800_9 F800_10
#>   <dbl>  <dbl>  <dbl>  <dbl>  <dbl>  <dbl>  <dbl>  <dbl>  <dbl>  <dbl>   <dbl>
#> 1     5      6      4      7      4      4      5      4      4      5       6
#> 2     3      6      4      4      4      4      4      4      4      4       4
#> 3     6      7      5      6      5      5      5      5      5      5       4
#> # ℹ 4 more variables: F800_11 <dbl>, F800_12 <dbl>, F800_13 <dbl>,
#> #   F800_14 <dbl>

# `bkw_labels` is its codebook, in long format: one row per value
head(bkw_labels, 8)
#> # A tibble: 8 × 4
#>   variable variable_label                                      value value_label
#>   <chr>    <chr>                                               <dbl> <chr>      
#> 1 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     1 1 - Überha…
#> 2 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     2 2          
#> 3 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     3 3          
#> 4 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     4 4          
#> 5 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     5 5          
#> 6 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     6 6          
#> 7 F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     7 7 - Sehr a…
#> 8 F800_1   Sicherheit und langfristige Stabilität des Arbeitg…     1 Überhaupt …

# Convert the unlabelled data using the codebook
bkw_labelled <- dp_convert_to_labelled(bkw_unlabelled, bkw_labels)
dp_inspect_codebook(bkw_labelled[c("F600", "F800_1")])
#> data (1104 rows and 2 variables, 2 shown)
#> 
#> ID | Name   | Label          | Type    | Missings | Values | Value Labels       |           N
#> ---+--------+----------------+---------+----------+--------+--------------------+------------
#> 1  | F600   | Wie attraktiv  | numeric | 0 (0.0%) |      1 | 1 - Überhaupt...   |  42 ( 3.8%)
#>    |        | finden Sie die |         |          |      2 | 2                  |  49 ( 4.4%)
#>    |        | BKW als        |         |          |      3 | 3                  | 127 (11.5%)
#>    |        | Arbeitgeberin? |         |          |      4 | 4                  | 443 (40.1%)
#>    |        |                |         |          |      5 | 5                  | 282 (25.5%)
#>    |        |                |         |          |      6 | 6                  | 100 ( 9.1%)
#>    |        |                |         |          |      7 | 7 - Sehr...        |  61 ( 5.5%)
#> ---+--------+----------------+---------+----------+--------+--------------------+------------
#> 2  | F800_1 | Sicherheit und | numeric | 0 (0.0%) |      1 | Überhaupt nicht... |  11 ( 1.0%)
#>    |        | langfristige   |         |          |      2 | 2                  |  21 ( 1.9%)
#>    |        | Stabilität des |         |          |      3 | 3                  |  65 ( 5.9%)
#>    |        | Arbeitgebers   |         |          |      4 | 4                  | 295 (26.7%)
#>    |        |                |         |          |      5 | 5                  | 256 (23.2%)
#>    |        |                |         |          |      6 | 6                  | 300 (27.2%)
#>    |        |                |         |          |      7 | Sehr gut  7        | 156 (14.1%)
#> ---------------------------------------------------------------------------------------------

# The same with the data and the codebook read from .csv files
path_data <- system.file("extdata", "bkw_unlabelled.csv", package = "YouAnalyser")
path_codebook <- system.file("extdata", "bkw_labels.csv", package = "YouAnalyser")
data_csv <- utils::read.csv(path_data)
codebook_csv <- utils::read.csv(path_codebook)
bkw_labelled_csv <- dp_convert_to_labelled(data_csv, codebook_csv)
sjlabelled::get_label(bkw_labelled_csv$F600)
#> [1] "Wie attraktiv finden Sie die BKW als Arbeitgeberin?"

# Save the labelled data as .sav file to keep the labels
file_sav <- file.path(tempdir(), "bkw_labelled.sav")
haven::write_sav(bkw_labelled, file_sav)
unlink(file_sav)
```

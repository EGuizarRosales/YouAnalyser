# 1. Data Processing

``` r

library(YouAnalyser)
library(dplyr)
```

## Introduction

**Data processing** brings survey data into a shape that can be
analysed: *Is it clear what each variable and each value means? Are
codes such as 977 = “keine Angabe” treated as missing values? Does the
data have the labels that tables and plots need?* It is the first step
of every analysis with YouAnalyser, before the exploratory data analysis
([`vignette("eda")`](https://eguizarrosales.github.io/YouAnalyser/articles/eda.md)),
the Key Driver Analysis
([`vignette("kda")`](https://eguizarrosales.github.io/YouAnalyser/articles/kda.md))
or the segmentation
([`vignette("seg")`](https://eguizarrosales.github.io/YouAnalyser/articles/seg.md)).

Most functions of YouAnalyser work with **labelled data**, i.e. data
that carries its metadata along with the values:

- **Variable labels** describe what a variable measures. The variable
  `F600`, for example, has the label *“Wie attraktiv finden Sie die BKW
  als Arbeitgeberin?”*.
- **Value labels** describe what a value means. The value `1` of `F600`,
  for example, has the label *“1 - Überhaupt nicht attraktiv”*.
- **User-defined missing values** are values that stand for a
  non-substantive answer, such as 99 = “weiss nicht” or 977 = “keine
  Angabe”. They have to be recoded to `NA` before an analysis, otherwise
  they are treated as valid answers: a “keine Angabe” coded as 977 would
  raise the mean income of a sample considerably.

Survey tools such as YouGov’s Gryphon, Quantilope, Qualtrics or
SurveyMonkey export labelled data as SPSS `.sav` files. If the data
comes as a `.csv` or `.xlsx` file instead, the labels are lost and have
to be added from a codebook.

The data processing functions of YouAnalyser all start with `dp_` and
are covered in the following sections:

| Section | Question | Function | Most useful when |
|----|----|----|----|
| 1\. Inspecting labelled data | What do the variables and values mean, and which codes occur? | [`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md) | right after the import, and after every processing step |
| 2\. User-defined missing values | Which codes stand for missing answers, and how do I set them to `NA`? | [`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md) | before every analysis |
| 3\. Converting unlabelled data | How do I add labels to data from a `.csv` or `.xlsx` file? | [`dp_copy_codebook_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_copy_codebook_template.md), [`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md) | when the data comes without labels |
| 4\. Labelling automatically | What if there is no codebook? | [`dp_label_automatically()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_label_automatically.md) | as a last resort, when only some labels are missing |

Section 5 summarizes the complete workflow in one code snippet. The
documentation of each function
(e.g. [`?dp_recode_missing`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md))
contains further details and examples.

### Example data

We use the following datasets, which are shipped with the package:

- **`bkw_missings.sav`**: an SPSS file with synthetic data from an
  employer branding study (see
  [`?bkw_missings`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md)),
  with 1,216 respondents. The outcome `F600` is the attractiveness of
  the company as an employer (1 = “Überhaupt nicht attraktiv” to 7 =
  “Sehr attraktiv”), the 14 drivers `F800_1` to `F800_14` measure how
  well the company fits various aspects of an employer (1 = “Überhaupt
  nicht gut” to 7 = “Sehr gut”).
- **`deka_sample`**: an anonymized random subsample of 1,000 respondents
  of a study on assets and income, with the household assets (`q120`),
  the household net income (`q117`) and the personal net income
  (`q118`). It contains the missing codes 977 and 777 (“keine Angabe”)
  and is used to show how to handle user-defined missing values.
- **`bkw_unlabelled`** and **`bkw_labels`**: the same employer branding
  data without labels (as if read from a `.csv` or `.xlsx` file, also
  shipped as `bkw_unlabelled.csv`/`.xlsx`), and its codebook
  (`bkw_labels.csv`/`.xlsx`).

## 1. Inspecting labelled data: `dp_inspect_codebook()`

Read SPSS files with
[`haven::read_sav()`](https://haven.tidyverse.org/reference/read_spss.html)
and `user_na = TRUE`. This keeps user-defined missing values that are
defined as such in the SPSS file as values (of class
`haven_labelled_spss`) instead of silently converting them to `NA`, so
that you can see and decide how to handle them:

``` r

file_path <- system.file("extdata", "bkw_missings.sav", package = "YouAnalyser")

myData <- haven::read_sav(file_path, user_na = TRUE)
myData[1:3, 1:6]
#> # A tibble: 3 × 6
#>      id country   cluster                                   F600  F800_1  F800_2
#>   <dbl> <dbl+lbl> <dbl+lbl>                                 <dbl> <dbl+l> <dbl+>
#> 1     1 1 [CH]    4 [Cluster 4: IT, Software, Daten & digi… 5 [5] 6 [6]   4 [4] 
#> 2     2 1 [CH]    2 [Cluster 2: Planung, Projektierung, En… 3 [3] 6 [6]   4 [4] 
#> 3     3 1 [CH]    4 [Cluster 4: IT, Software, Daten & digi… 6 [6] 7 [Seh… 5 [5]
```

In your own project, choose the file interactively with
`file_path <- ya_choose_file()`, or use a path relative to your project
folder (see
[`ya_setup_folder_structure()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_setup_folder_structure.md)).

The labels are stored as attributes of each variable. Access them with
the sjlabelled package:

``` r

sjlabelled::get_label(myData$F600)
#> [1] "Wie attraktiv finden Sie die BKW als Arbeitgeberin?"
sjlabelled::get_labels(myData$F600, values = "as.name")
#>                               1                               2 
#> "1 - Überhaupt nicht attraktiv"                             "2" 
#>                               3                               4 
#>                             "3"                             "4" 
#>                               5                               6 
#>                             "5"                             "6" 
#>                               7 
#>            "7 - Sehr attraktiv"
```

[`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md)
shows all of this at once for several variables: the variable label, the
type, the number of missing values, and the frequency of each value
together with its value label:

``` r

dp_inspect_codebook(myData[c("country", "F600")])
#> data (1216 rows and 2 variables, 2 shown)
#> 
#> ID | Name    | Label          | Type    | Missings | Values | Value Labels     |           N
#> ---+---------+----------------+---------+----------+--------+------------------+------------
#> 1  | country | Land           | numeric | 0 (0.0%) |      1 | CH               | 855 (70.3%)
#>    |         |                |         |          |      2 | DE               | 361 (29.7%)
#> ---+---------+----------------+---------+----------+--------+------------------+------------
#> 2  | F600    | Wie attraktiv  | numeric | 5 (0.4%) |      1 | 1 - Überhaupt... |  44 ( 3.6%)
#>    |         | finden Sie die |         |          |      2 | 2                |  50 ( 4.1%)
#>    |         | BKW als        |         |          |      3 | 3                | 132 (10.9%)
#>    |         | Arbeitgeberin? |         |          |      4 | 4                | 472 (39.0%)
#>    |         |                |         |          |      5 | 5                | 312 (25.8%)
#>    |         |                |         |          |      6 | 6                | 117 ( 9.7%)
#>    |         |                |         |          |      7 | 7 - Sehr...      |  84 ( 6.9%)
#> --------------------------------------------------------------------------------------------
```

Use `variable_label_width` and `value_label_width` to show longer
labels, and `max_values` to show more than 30 values per variable. Run
[`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md)
right after the import, and again after every processing step to check
that it worked.

## 2. User-defined missing values: `dp_recode_missing()`

### Finding the missing codes

Inspect the codebook of `deka_sample` and look at the end of the value
labels:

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
```

All three questions have a code for “keine Angabe”: 977 in `q120`, and
777 in `q117` and `q118`. If you call
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md)
without `missing_values`, it recodes nothing, but lists all labelled
values that are `<= 0` or `>= 99`, the usual ranges of missing codes,
and suggests a value for `missing_values`:

``` r

dp_recode_missing(deka_sample)
#> Error in `dp_recode_missing()`:
#> ✖ Missing values not provided.
#> ℹ Suspicious values were detected in the following variables:
#> ℹ `q120`: "977"
#> ℹ `q117`: "777"
#> ℹ `q118`: "777"
#> ℹ Consider setting `missing_values`: `missing_values = c(777, 977)`
```

The detection is a heuristic and does not replace looking at the
codebook: it flags valid values such as 0 = “No” in 0/1 variables, and
it misses missing codes within the range of the scale (see below).

### Recoding codes that are missing in all variables

777 and 977 mean “keine Angabe” in every variable in which they occur,
so we recode them in the whole data frame:

``` r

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
```

The codes are now counted in the column *Missings*, and their value
labels are removed.

### Recoding codes that are missing in only some variables

Looking at the codebook more closely, `q118` (personal net income) has
the category 14 = “habe kein persönliches Einkommen”. This is not an
income bracket: it cannot be ordered between the other categories, and
treating it as the highest income bracket would be plainly wrong. For an
analysis of income, 14 is a missing value in `q118`.

In `q120` (household assets), however, 14 = “500.000 bis unter 1 Mio.
Euro” is a valid answer.
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md)
recodes the values in *all* variables of the data frame, so
`missing_values = c(14, 777, 977)` would delete these valid answers:

``` r

wrong <- dp_recode_missing(deka_sample, missing_values = c(14, 777, 977))

# Answers "500.000 bis unter 1 Mio. Euro" in q120: before and after
sum(deka_sample$q120 == 14)
#> [1] 12
sum(wrong$q120 == 14, na.rm = TRUE)
#> [1] 0
```

Instead, apply
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md)
only to a **subset of the data frame**, here the variable `q118`, and
assign the result back to the same columns:

``` r

deka_recoded["q118"] <- dp_recode_missing(deka_recoded["q118"], missing_values = 14)
#> ✔ User-defined missing values recoded to NA for values: 14.
#> ℹ Check the result with `dp_inspect_codebook()`: the recoded values are counted
#>   as missings and their labels are removed.
#> ℹ To remove respondents with missing values, use `tidyr::drop_na()`.

# q118: 14 is now NA, q120: 14 is unchanged
table(deka_recoded$q118, useNA = "ifany")
#> 
#>    1    2    3    4    5    6    7    8    9   10   11   12   13 <NA> 
#>   46   87  125  111  139   99   80   63   36   33   17    7    8  149
table(deka_recoded$q120, useNA = "ifany")
#> 
#>    1    2    3    4    5    6    7    8    9   10   11   12   13   14   15 <NA> 
#>  231   78   65   62   51   58   55   29   44   41   21    7   24   12   12  210
```

The subset can contain several variables
(e.g. `deka_recoded[c("q117", "q118")]`). With dplyr, the same is done
with [`dplyr::pick()`](https://dplyr.tidyverse.org/reference/pick.html)
inside
[`dplyr::mutate()`](https://dplyr.tidyverse.org/reference/mutate.html),
so that all steps can be written in one pipe:

``` r

deka_recoded <- deka_sample |>
  dp_recode_missing(missing_values = c(777, 977)) |>
  mutate(dp_recode_missing(pick(q118), missing_values = 14))
```

If a variable has user-defined missing values in the SPSS sense (read
with `user_na = TRUE`),
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md)
also removes the recoded values from its definition of missing values
(attribute `na_values`).

### After recoding

The recoded values are now `NA`. How to deal with them depends on the
analysis:

- Remove respondents with missing values in the variables of the
  analysis with
  [`tidyr::drop_na()`](https://tidyr.tidyverse.org/reference/drop_na.html),
  e.g. `tidyr::drop_na(deka_recoded, q117, q118)`. This is simple, but
  loses respondents and can bias the results if those who did not answer
  differ from those who did.
- Impute the missing values, e.g. with
  [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
  in a Key Driver Analysis (see
  [`vignette("kda")`](https://eguizarrosales.github.io/YouAnalyser/articles/kda.md),
  section on missing data).

The functions
[`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md),
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md),
[`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md),
[`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md)
and
[`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md)
set user-defined missing values of class `haven_labelled_spss` to `NA`
themselves, but all other functions, including
[`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md),
[`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md)
and the KDA and segmentation functions, do not. Recode the missing codes
before the analysis.

## 3. Converting unlabelled data: `dp_convert_to_labelled()`

If the data comes as a `.csv` or `.xlsx` file, it has no labels.
`bkw_unlabelled.xlsx`, for example, contains only the variable names and
the numeric codes:

``` r

file_path <- system.file("extdata", "bkw_unlabelled.xlsx", package = "YouAnalyser")

myData_unlabelled <- openxlsx::read.xlsx(file_path) |>
  tibble::as_tibble()
dp_inspect_codebook(myData_unlabelled[c("F600", "F800_1")])
#> data (1104 rows and 2 variables, 2 shown)
#> 
#> ID | Name   | Type    | Missings | Values |    N
#> ---+--------+---------+----------+--------+-----
#> 1  | F600   | numeric | 0 (0.0%) | [1, 7] | 1104
#> ---+--------+---------+----------+--------+-----
#> 2  | F800_1 | numeric | 0 (0.0%) | [1, 7] | 1104
#> ------------------------------------------------
```

To add the labels, you need a **codebook**: a table in *long* format
with one row per value and the columns `variable`, `variable_label`,
`value` and `value_label`. Copy the codebook template, which is the
codebook of `bkw_unlabelled`, and replace its rows with those of your
data in Excel. Keep the first row with the column names unchanged:

``` r

file_path <- ya_choose_file_path("my_codebook.xlsx")
dp_copy_codebook_template(file_path)
```

Then read the codebook back into R:

``` r

# In your project: file_path <- ya_choose_file()
file_path <- system.file("extdata", "bkw_labels.xlsx", package = "YouAnalyser")

myCodebook <- openxlsx::read.xlsx(file_path) |>
  tibble::as_tibble()
head(myCodebook, 9)
#> # A tibble: 9 × 4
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
#> 9 F800_1   Sicherheit und langfristige Stabilität des Arbeitg…     2 2
```

[`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md)
adds the variable labels and value labels of the codebook to the data:

``` r

myData_labelled <- dp_convert_to_labelled(
  data = myData_unlabelled,
  codebook = myCodebook
)
dp_inspect_codebook(myData_labelled[c("F600", "F800_1")])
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
```

Variables that are not in the codebook are left unchanged, and values
that are not in the codebook remain valid values without a label, so
check the result with
[`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md).
Finally, save the labelled data as an SPSS file, so that the labels are
kept for the next steps:

``` r

haven::write_sav(myData_labelled, ya_choose_file_path("my_labelled_data.sav"))
```

## 4. Labelling automatically: `dp_label_automatically()`

Some functions, such as
[`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md),
require that every variable has a variable label and value labels. If
some labels are missing and no codebook is available,
[`dp_label_automatically()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_label_automatically.md)
fills them in: variables without a variable label get their name as
label, and variables without value labels get labels for the minimum and
maximum of their values. The labels are placeholders, not a description
of the data, so use the function only as a last resort.

As an example, we take 20 respondents and remove the variable labels of
`F800_1` to `F800_5` and the value labels of `F800_4` and `F800_5`:

``` r

bkw_partly_labelled <- bkw_processed |>
  slice_head(n = 20) |>
  select(F600, F800_1:F800_5) |>
  mutate(
    across(F800_1:F800_5, haven::zap_label),
    across(F800_4:F800_5, haven::zap_labels)
  )
```

By default, the endpoints of the scale are the *observed* minimum and
maximum. The function warns which variables it labelled:

``` r

out <- dp_label_automatically(bkw_partly_labelled)
#> Warning: Missing variable label detected.
#> ! Replaced with variable name for: "F800_1", "F800_2", "F800_3", "F800_4", and
#>   "F800_5".
#> Warning: Missing value labels detected.
#> ! Replaced with observed min/max values for: "F800_4" and "F800_5".
sjlabelled::get_labels(out$F800_4, values = "as.name")
#>   3   7 
#> "3" "7"
```

The observed values can be wrong, especially in small samples: none of
these 20 respondents chose 1 or 2 for `F800_4`, so the 1-7 scale is
labelled as 3-7. Supply the theoretical endpoints of the scale with
`theoretical_min_max_values` instead:

``` r

theoretical_min_max <- data.frame(
  variable = c("F800_4", "F800_5"),
  min = 1,
  max = 7
)

out <- dp_label_automatically(bkw_partly_labelled, theoretical_min_max)
#> Warning: Missing variable label detected.
#> ! Replaced with variable name for: "F800_1", "F800_2", "F800_3", "F800_4", and
#>   "F800_5".
#> Warning: Missing value labels detected.
#> ! Replaced with user-supplied min/max values for: "F800_4" and "F800_5".
sjlabelled::get_labels(out$F800_4, values = "as.name")
#>   1   7 
#> "1" "7"
```

## 5. Summary: the complete workflow

``` r

# Labelled data (.sav) -----------------------------------------------------
myData <- haven::read_sav(ya_choose_file(), user_na = TRUE)

# Unlabelled data (.csv, .xlsx): add the labels from a codebook --------------
myData_unlabelled <- openxlsx::read.xlsx(ya_choose_file()) |>
  tibble::as_tibble()

dp_copy_codebook_template(ya_choose_file_path("my_codebook.xlsx"))
#### FILL IN THE CODEBOOK IN EXCEL ####
myCodebook <- openxlsx::read.xlsx(ya_choose_file()) |>
  tibble::as_tibble()

myData <- dp_convert_to_labelled(myData_unlabelled, myCodebook)
haven::write_sav(myData, ya_choose_file_path("my_labelled_data.sav"))

# Inspect the codebook and find the missing codes ----------------------------
dp_inspect_codebook(myData)

# Recode user-defined missing values -----------------------------------------
# codes that are missing in all variables
myData <- dp_recode_missing(myData, missing_values = c(777, 977))
# codes that are missing in some variables only: recode them in a subset
myData[c("q118")] <- dp_recode_missing(myData[c("q118")], missing_values = 14)

# Check the result
dp_inspect_codebook(myData)
```

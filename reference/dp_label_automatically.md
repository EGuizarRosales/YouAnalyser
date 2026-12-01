# Automatically label a data frame

Fills in missing variable labels and value labels, so that a data frame
can be used with functions that expect fully labelled data (e.g.
[`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md)).
Variables without a variable label get their name as label. Variables
without value labels get labels for their minimum and maximum value,
taken from the data or from `theoretical_min_max_values`.

## Usage

``` r
dp_label_automatically(data, theoretical_min_max_values = NULL)
```

## Arguments

- data:

  A data frame, labelled or unlabelled, with numeric or character
  variables.

- theoretical_min_max_values:

  An optional data frame with the columns `variable`, `min` and `max`,
  giving the theoretical endpoints of the scale of some or all variables
  (e.g. `1` and `7` for a 7-point scale). For the variables listed,
  these values are used instead of the observed minimum and maximum.

## Value

`data`, in which every variable has a variable label (attribute `label`)
and value labels (attribute `labels`). Variables that were labelled
automatically are `haven_labelled` vectors. Warnings list the variables
that were labelled automatically.

## Details

Use this function only if no codebook is available: the labels it
creates are placeholders, not a description of the data. Prefer
[`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md)
with a codebook whenever possible.

Value labels are created for the endpoints of the scale only (e.g. `1`
and `7`), with the values themselves as labels. By default, the
endpoints are the observed minimum and maximum, which can be wrong: if
nobody chose the lowest category of a 1-7 scale, the scale is labelled
as 2-7. Supply the theoretical endpoints with
`theoretical_min_max_values` to avoid this.

Variables that already have a variable label or value labels keep them.
The function warns which variables were labelled automatically, so that
the result can be checked with
[`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md).

## See also

[`vignette("dp")`](https://eguizarrosales.github.io/YouAnalyser/articles/dp.md)
for the complete data processing workflow.

Other data processing:
[`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md),
[`dp_copy_codebook_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_copy_codebook_template.md),
[`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md),
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md)

## Examples

``` r
# Example data: 20 respondents; remove the variable labels of F800_1 to
# F800_5 and the value labels of F800_4 and F800_5
bkw_partly_labelled <- bkw_processed |>
  dplyr::slice_head(n = 20) |>
  dplyr::select(F600, F800_1:F800_5) |>
  dplyr::mutate(
    dplyr::across(F800_1:F800_5, haven::zap_label),
    dplyr::across(F800_4:F800_5, haven::zap_labels)
  )
dp_inspect_codebook(bkw_partly_labelled)
#> data (20 rows and 6 variables, 6 shown)
#> 
#> ID | Name   | Label          | Type    | Missings | Values | Value Labels |          N
#> ---+--------+----------------+---------+----------+--------+--------------+-----------
#> 1  | F600   | Wie attraktiv  | numeric | 0 (0.0%) |      2 | 2            |  1 ( 5.0%)
#>    |        | finden Sie die |         |          |      3 | 3            |  3 (15.0%)
#>    |        | BKW als        |         |          |      4 | 4            |  8 (40.0%)
#>    |        | Arbeitgeberin? |         |          |      5 | 5            |  7 (35.0%)
#>    |        |                |         |          |      6 | 6            |  1 ( 5.0%)
#> ---+--------+----------------+---------+----------+--------+--------------+-----------
#> 2  | F800_1 |                | numeric | 0 (0.0%) |      3 | 3            |  1 ( 5.0%)
#>    |        |                |         |          |      4 | 4            |  6 (30.0%)
#>    |        |                |         |          |      5 | 5            |  4 (20.0%)
#>    |        |                |         |          |      6 | 6            |  4 (20.0%)
#>    |        |                |         |          |      7 | Sehr gut  7  |  5 (25.0%)
#> ---+--------+----------------+---------+----------+--------+--------------+-----------
#> 3  | F800_2 |                | numeric | 0 (0.0%) |      3 | 3            |  1 ( 5.0%)
#>    |        |                |         |          |      4 | 4            | 10 (50.0%)
#>    |        |                |         |          |      5 | 5            |  5 (25.0%)
#>    |        |                |         |          |      6 | 6            |  3 (15.0%)
#>    |        |                |         |          |      7 | Sehr gut  7  |  1 ( 5.0%)
#> ---+--------+----------------+---------+----------+--------+--------------+-----------
#> 4  | F800_3 |                | numeric | 0 (0.0%) |      3 | 3            |  2 (10.0%)
#>    |        |                |         |          |      4 | 4            |  5 (25.0%)
#>    |        |                |         |          |      5 | 5            |  5 (25.0%)
#>    |        |                |         |          |      6 | 6            |  5 (25.0%)
#>    |        |                |         |          |      7 | Sehr gut  7  |  3 (15.0%)
#> ---+--------+----------------+---------+----------+--------+--------------+-----------
#> 5  | F800_4 |                | numeric | 0 (0.0%) |      3 |              |  2 (10.0%)
#>    |        |                |         |          |      4 |              |  7 (35.0%)
#>    |        |                |         |          |      5 |              |  8 (40.0%)
#>    |        |                |         |          |      6 |              |  2 (10.0%)
#>    |        |                |         |          |      7 |              |  1 ( 5.0%)
#> ---+--------+----------------+---------+----------+--------+--------------+-----------
#> 6  | F800_5 |                | numeric | 0 (0.0%) |      3 |              |  2 (10.0%)
#>    |        |                |         |          |      4 |              | 10 (50.0%)
#>    |        |                |         |          |      5 |              |  5 (25.0%)
#>    |        |                |         |          |      6 |              |  2 (10.0%)
#>    |        |                |         |          |      7 |              |  1 ( 5.0%)
#> --------------------------------------------------------------------------------------

# Fill in the missing labels with the observed min/max values:
# nobody chose 1 or 2, so F800_4 is labelled as a 3-7 scale
out <- dp_label_automatically(bkw_partly_labelled)
#> Warning: Missing variable label detected.
#> ! Replaced with variable name for: "F800_1", "F800_2", "F800_3", "F800_4", and
#>   "F800_5".
#> Warning: Missing value labels detected.
#> ! Replaced with observed min/max values for: "F800_4" and "F800_5".
sjlabelled::get_labels(out$F800_4, values = "as.name")
#>   3   7 
#> "3" "7" 

# Better: supply the theoretical min/max of the 1-7 scale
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

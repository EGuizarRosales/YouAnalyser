# Copy the codebook template

Copies an Excel codebook template to `file_path`. Fill in the template
with the variable labels and value labels of an unlabelled dataset (e.g.
read from a `.csv` or `.xlsx` file), read it back into R and pass it to
[`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md)
to turn the data into a labelled data frame.

## Usage

``` r
dp_copy_codebook_template(file_path)
```

## Arguments

- file_path:

  A single string: the path of the Excel file (`.xlsx`) to create, e.g.
  chosen with
  [`ya_choose_file_path()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_choose_file_path.md).
  The directory is created if it does not exist.

## Value

The path of the copied template (`file_path`), invisibly. Called for its
side effect of copying the template.

## Details

The template is the codebook of the example data
[bkw_unlabelled](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_unlabelled.md)
(the same as
[bkw_labels](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_labels.md),
shipped as
`system.file("extdata", "bkw_labels.xlsx", package = "YouAnalyser")`),
so it shows how a filled-in codebook looks. It is in *long* format with
one row per value and the four columns

- `variable`: the name of the variable, exactly as in the data,

- `variable_label`: the variable label (e.g. the question text),
  repeated in every row of the variable,

- `value`: a value (code) of the variable, e.g. `1`,

- `value_label`: the label of this value, e.g.
  `"1 - Überhaupt nicht attraktiv"`.

Keep the first row (the column names) unchanged and replace the example
rows with those of your data. An existing file at `file_path` is
overwritten.

## See also

[`vignette("dp")`](https://eguizarrosales.github.io/YouAnalyser/articles/dp.md)
for the complete data processing workflow.

Other data processing:
[`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md),
[`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md),
[`dp_label_automatically()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_label_automatically.md),
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md)

## Examples

``` r
file_xlsx <- file.path(tempdir(), "dp_example", "my_codebook.xlsx")
dp_copy_codebook_template(file_xlsx)
#> ✔ Codebook template copied to /tmp/RtmpVC8Lek/dp_example/my_codebook.xlsx

# The template is the codebook of `bkw_unlabelled`
codebook <- openxlsx::read.xlsx(file_xlsx)
head(codebook, 8)
#>   variable                                          variable_label value
#> 1     F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     1
#> 2     F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     2
#> 3     F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     3
#> 4     F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     4
#> 5     F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     5
#> 6     F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     6
#> 7     F600     Wie attraktiv finden Sie die BKW als Arbeitgeberin?     7
#> 8   F800_1 Sicherheit und langfristige Stabilität des Arbeitgebers     1
#>                     value_label
#> 1 1 - Überhaupt nicht attraktiv
#> 2                             2
#> 3                             3
#> 4                             4
#> 5                             5
#> 6                             6
#> 7            7 - Sehr attraktiv
#> 8        Überhaupt nicht gut  1

unlink(file.path(tempdir(), "dp_example"), recursive = TRUE)
```

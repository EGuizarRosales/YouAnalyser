# Save the PSM data into the PSM Excel chart template

Writes the curves of a price sensitivity meter analysis into a copy of
the Excel template that belongs to the PSM PowerPoint template (see
[`psm_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_copy_pptx_template.md)).
The data can then be copied from the Excel file into the charts of the
PowerPoint template ("Edit Data" \> "Edit Data in Excel"), so that the
plots are charted natively in PowerPoint.

## Usage

``` r
psm_save_data_for_chart(output_psm, file_path)
```

## Arguments

- output_psm:

  A list as returned by
  [`pricesensitivitymeter::psm_analysis()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis.html)
  or
  [`pricesensitivitymeter::psm_analysis_weighted()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis_weighted.html).

- file_path:

  A single string: the path of the Excel file (`.xlsx`) to create. The
  directory is created if it does not exist.

## Value

`NULL`, invisibly. Called for its side effect of writing the Excel file.

## Details

The data is written without column names, starting in row 2, into three
sheets of the template:

- `PSM`: `price` and the four curves `not cheap`, `not expensive`,
  `too cheap` and `too expensive` (from
  `output_psm$data_vanwestendorp`).

- `Reach`: `price` and `reach` (from `output_psm$data_nms`).

- `Revenue`: `price` and `revenue` (from `output_psm$data_nms`).

Without the NMS extension, the sheets `Reach` and `Revenue` are left
empty. Rows 2 to 1000 of each sheet are cleared before writing, so no
sample data of the template remains. Prices are written as plain numbers
(labels of haven-labelled price variables are removed).

The template is shipped with the package
(`system.file("extdata", "psm_template.xlsx", package = "YouAnalyser")`).
An existing file at `file_path` is overwritten.

## See also

Other price sensitivity meter:
[`psm_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_copy_pptx_template.md),
[`psm_design_for_weighted()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_design_for_weighted.md),
[`psm_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_plot.md)

## Examples

``` r
psm_nms <- psm_analysis(
  data = as.data.frame(chm_synthetic),
  toocheap = "tooCheap",
  cheap = "cheap",
  expensive = "expensive",
  tooexpensive = "tooExpensive",
  pi_cheap = "purchaseIntentionCheap",
  pi_expensive = "purchaseIntentionExpensive",
  validate = TRUE
)

file_xlsx <- file.path(tempdir(), "psm_report", "psm_data.xlsx")
psm_save_data_for_chart(psm_nms, file_xlsx)
#> ✔ Data saved to /tmp/RtmpVC8Lek/psm_report/psm_data.xlsx
file.exists(file_xlsx)
#> [1] TRUE

unlink(file.path(tempdir(), "psm_report"), recursive = TRUE)
```

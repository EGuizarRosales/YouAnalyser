# Save the IPMA data into the KDA Excel chart template

Writes the data of the IPMA scatter plot into a copy of the Excel
template that belongs to the KDA PowerPoint template (see
[`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md)).
The data can then be copied from the Excel file into the chart of the
PowerPoint template ("Edit Data" \> "Edit Data in Excel"), so that the
IPMA plot is charted natively in PowerPoint.

## Usage

``` r
kda_save_data_for_chart(ipma_scatterPlot_data, file_path)
```

## Arguments

- ipma_scatterPlot_data:

  A data frame with the data of the IPMA scatter plot, i.e. the element
  `d` of the output of
  [`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md)
  (`kda_regression(...)$plots$ipma_scatterPlot$d`). It must contain the
  columns `predictor_nr`, `label`, `Importance_Ratio` and
  `Performance_Ratio`.

- file_path:

  A single string: the path of the Excel file (`.xlsx`) to create. The
  directory is created if it does not exist.

## Value

`NULL`, invisibly. Called for its side effect of writing the Excel file.

## Details

The columns `predictor_nr`, `label`, `Importance_Ratio` and
`Performance_Ratio` are written into `Sheet1` of the template, starting
in row 5 (without column names). The template is shipped with the
package (`ya_example("kda_template.xlsx")`). An existing file at
`file_path` is overwritten.

## See also

Other key driver analysis:
[`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md),
[`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md),
[`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md),
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md),
[`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md),
[`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md),
[`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md),
[`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md),
[`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md),
[`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md),
[`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md),
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)

## Examples

``` r
kda <- kda_regression(
  bkw_processed,
  outcome = "F600",
  predictors = c("F800_1", "F800_2", "F800_3", "F800_4", "F800_5")
)

file_xlsx <- file.path(tempdir(), "kda_report", "ipma_data.xlsx")
kda_save_data_for_chart(kda$plots$ipma_scatterPlot$d, file_xlsx)
#> ✔ Data saved to /tmp/RtmpVC8Lek/kda_report/ipma_data.xlsx

unlink(file.path(tempdir(), "kda_report"), recursive = TRUE)
```

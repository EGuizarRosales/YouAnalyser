# Copy the KDA PowerPoint template

Copies the KDA PowerPoint template, which contains a native PowerPoint
chart of the IPMA plot, to `file_path`. Fill the chart with the data
written by
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)
("Edit Data" \> "Edit Data in Excel").

## Usage

``` r
kda_copy_pptx_template(file_path)
```

## Arguments

- file_path:

  A single string: the path of the PowerPoint file (`.pptx`) to create.
  The directory is created if it does not exist.

## Value

`NULL`, invisibly. Called for its side effect of copying the template.

## Details

The template is shipped with the package
(`ya_example("kda_template.pptx")`). An existing file at `file_path` is
overwritten.

## See also

Other key driver analysis:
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
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md),
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)

## Examples

``` r
file_pptx <- file.path(tempdir(), "kda_report", "kda_report.pptx")
kda_copy_pptx_template(file_pptx)
#> ✔ KDA PowerPoint template copied to /tmp/RtmpVC8Lek/kda_report/kda_report.pptx
file.exists(file_pptx)
#> [1] TRUE

unlink(file.path(tempdir(), "kda_report"), recursive = TRUE)
```

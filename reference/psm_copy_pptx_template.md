# Copy the PSM PowerPoint template

Copies the PSM PowerPoint template, which contains native PowerPoint
charts of the price sensitivity meter, reach and revenue plots, to
`file_path`. Fill the charts with the data written by
[`psm_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_save_data_for_chart.md)
("Edit Data" \> "Edit Data in Excel").

## Usage

``` r
psm_copy_pptx_template(file_path)
```

## Arguments

- file_path:

  A single string: the path of the PowerPoint file (`.pptx`) to create.
  The directory is created if it does not exist.

## Value

`NULL`, invisibly. Called for its side effect of copying the template.

## Details

The template is shipped with the package
(`system.file("extdata", "psm_template.pptx", package = "YouAnalyser")`).
An existing file at `file_path` is overwritten. After filling in the
data, add the price points (IDP, OPP, range of acceptable prices) to the
charts as needed, using the plots of
[`psm_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_plot.md)
as a guide; see
[`vignette("psm", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/psm.md)
for the complete workflow.

## See also

Other price sensitivity meter:
[`psm_design_for_weighted()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_design_for_weighted.md),
[`psm_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_plot.md),
[`psm_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_save_data_for_chart.md)

## Examples

``` r
file_pptx <- file.path(tempdir(), "psm_report", "psm_chart.pptx")
psm_copy_pptx_template(file_pptx)
#> ✔ PSM PowerPoint template copied to /tmp/RtmpVC8Lek/psm_report/psm_chart.pptx
file.exists(file_pptx)
#> [1] TRUE

unlink(file.path(tempdir(), "psm_report"), recursive = TRUE)
```

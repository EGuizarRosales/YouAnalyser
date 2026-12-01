# Save a plot (or a list of plots) to JPEG

Saves a plot object as a JPEG file to the specified file path, or a
named list of plots (e.g. the `plots` element returned by
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md))
as one JPEG file per plot to the specified folder. The function ensures
that the directory exists (creating it if necessary) and provides
options for customizing the plot dimensions, resolution, and whether to
use the showtext package for rendering unicode characters. Informative
messages about the saved plot(s) are printed if `verbose` is `TRUE`.

## Usage

``` r
ya_save_plot(
  plot,
  file_path,
  width = 30,
  height = 15,
  resolution = 300,
  use_showtext = FALSE,
  verbose = TRUE
)
```

## Arguments

- plot:

  A plot object, or a named list of plots (see Details).

- file_path:

  A single string. For a single plot, the file path, ending with
  `.jpeg`. For a list of plots, the path to the folder where the plots
  are saved.

- width:

  Optional. A numeric value for plot width in centimeters. Defaults to
  30 cm.

- height:

  Optional. A numeric value for plot height in centimeters. Defaults to
  15 cm.

- resolution:

  Optional. A numeric value for resolution in DPI. Defaults to 300 dpi.

- use_showtext:

  Optional. A logical indicating whether to use showtext for unicode
  rendering. Defaults to FALSE.

- verbose:

  Optional. A logical indicating whether to print informative messages
  about the saved plot(s). Defaults to TRUE.

## Value

For a single plot, `NULL`, invisibly. For a list of plots, the paths of
the saved files, invisibly (a named character vector, named by the plot
names). The plot(s) are saved as JPEG files. If the directory does not
exist, it is created.

## Details

**A single plot** (e.g. a ggplot2 or patchwork object, or any object
with a [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method)
is saved to `file_path`, which must end with `.jpeg`.

**A list of plots** is any plain (unclassed) list. It must be named,
with unique, non-empty names. Each element is either

- a plot, as in the `plots` element of the segmentation functions (e.g.
  [`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md)),
  or

- a list with the plot in its element `p`, as in the `plots` element of
  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
  and
  [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
  (each plot is stored as `list(d = <plot data>, p = <plot>)`).

`file_path` is then the path to the folder where the plots are saved
(created if it does not exist), and each plot is saved as
`<file_path>/<name>.jpeg`, with `<name>` being its name in the list.
Existing files with the same name are overwritten. `width`, `height`,
`resolution` and `use_showtext` apply to all plots. Elements that are
`NULL` or lists without an element `p` are skipped with a warning. To
use other file names, rename the list first, e.g. with
[`purrr::set_names()`](https://rlang.r-lib.org/reference/set_names.html).

## See also

Other utilities:
[`ya_choose_file()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_choose_file.md),
[`ya_choose_file_path()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_choose_file_path.md),
[`ya_setup_folder_structure()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_setup_folder_structure.md)

## Examples

``` r
p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
  ggplot2::geom_point()

# A single plot
ya_save_plot(p, file.path(tempdir(), "scatter.jpeg"), width = 15, height = 10)
#> ✔ Plot saved to /tmp/RtmpVC8Lek/scatter.jpeg
#> ℹ Dimensions: 15 cm × 10 cm at 300 dpi

# A named list of plots: one file per plot in the folder
h <- ggplot2::ggplot(mtcars, ggplot2::aes(mpg)) +
  ggplot2::geom_histogram(bins = 10)
plots <- list(scatter = p, histogram = h)
ya_save_plot(plots, file.path(tempdir(), "my_plots"), width = 15, height = 10)
#> ✔ 2 plots saved to /tmp/RtmpVC8Lek/my_plots
#> ℹ Files: scatter.jpeg and histogram.jpeg
#> ℹ Dimensions: 15 cm × 10 cm at 300 dpi

# \donttest{
# All plots of a key driver analysis
kda <- kda_regression(
  data = bkw_processed,
  outcome = "F600",
  predictors = paste0("F800_", 1:5),
  importance_method = "jrw"
)
ya_save_plot(kda$plots, file.path(tempdir(), "kda_plots"), width = 30, height = 20)
#> Warning: Skipped 2 elements without a plot: "diagnostics_correlation" and
#> "diagnostics_model".
#> ℹ Each element must be a plot or a list with the plot in element `p`.
#> ✔ 4 plots saved to /tmp/RtmpVC8Lek/kda_plots
#> ℹ Files: model_forestPlot.jpeg, importance_barPlot.jpeg,
#>   performance_barPlot.jpeg, and ipma_scatterPlot.jpeg
#> ℹ Dimensions: 30 cm × 20 cm at 300 dpi
# }
```

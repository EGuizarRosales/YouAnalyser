# YouGov Colors

A named character vector containing the official YouGov colors with
their corresponding hex codes. Colors were sourced from the YouGov
Marketing Portal. The plots of the package use these colors; use them in
your own plots to match the YouGov corporate design.

## Usage

``` r
yougov_colors
```

## Format

### `yougov_colors`

A named character vector with 24 elements. Access each element using
e.g. `yougov_colors[["Red 1"]]` to get the hex code for "Red 1".

## Details

The names consist of the color and a number (e.g. "Red 1", "Red 2", "Red
3"), the variants of a color. For plots that color several groups, use
[yougov_palette](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_palette.md),
an unnamed selection of these colors in a fixed order.

Select single colors with double brackets (`yougov_colors[["Red 1"]]`),
which drop the name. When passing several colors to the manual scales of
ggplot2, remove the names with
[`unname()`](https://rdrr.io/r/base/unname.html): ggplot2 matches named
values against the levels of the grouping variable.

## See also

Other datasets:
[`bkw_bin`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin.md),
[`bkw_bin_outcome`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md),
[`bkw_bin_predictors`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_predictors.md),
[`bkw_labels`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_labels.md),
[`bkw_missings`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md),
[`bkw_processed`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md),
[`bkw_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_synthetic.md),
[`bkw_unlabelled`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_unlabelled.md),
[`chm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/chm_synthetic.md),
[`deka_sample`](https://eguizarrosales.github.io/YouAnalyser/reference/deka_sample.md),
[`sim_segments`](https://eguizarrosales.github.io/YouAnalyser/reference/sim_segments.md),
[`sm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/sm_synthetic.md),
[`yougov_palette`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_palette.md)

## Examples

``` r
yougov_colors[["Red 1"]]
#> [1] "#ff412c"
names(yougov_colors)
#>  [1] "Red 1"      "Purple 1"   "Teal 1"     "Pink 1"     "Blue 1"    
#>  [6] "Yellow 1"   "Purple 2"   "Pink 2"     "Navy 1"     "Teal 2"    
#> [11] "Red 2"      "Lavender 1" "Salmon 1"   "Blue 2"     "Green 1"   
#> [16] "Salmon 2"   "Purple 3"   "Pink 3"     "Blue 3"     "Teal 3"    
#> [21] "Red 3"      "Lavender 2" "Green 2"    "Yellow 2"  

# Show all colors
scales::show_col(yougov_colors)


# Use selected colors in a plot
ggplot2::ggplot(mtcars, ggplot2::aes(factor(cyl), fill = factor(cyl))) +
  ggplot2::geom_bar() +
  ggplot2::scale_fill_manual(
    values = unname(yougov_colors[c("Red 1", "Blue 1", "Teal 1")])
  )
```

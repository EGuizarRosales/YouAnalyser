# Plot Price Sensitivity Meter (van Westendorp) results

Creates the classic van Westendorp price sensitivity meter plot (with
the four cumulative distribution curves, the indifference price point,
the optimal price point, and the acceptable price range), plus, when the
Newton-Miller-Smith (NMS) extension was used, the reach and revenue
optimization plots.

## Usage

``` r
psm_plot(output_psm, xlim = NULL, currency_prefix = "CHF ")
```

## Arguments

- output_psm:

  A list as returned by
  [`pricesensitivitymeter::psm_analysis()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis.html)
  or
  [`pricesensitivitymeter::psm_analysis_weighted()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis_weighted.html).

- xlim:

  Numeric vector of length 2 giving the x-axis (price) limits passed to
  [`ggplot2::coord_cartesian()`](https://ggplot2.tidyverse.org/reference/coord_cartesian.html).
  Defaults to `NULL`, i.e. the full price range of the data. Useful if a
  few respondents gave very high prices, which compress the interesting
  part of the plot.

- currency_prefix:

  String prefixed to the price axis labels via
  [`scales::label_currency()`](https://scales.r-lib.org/reference/label_currency.html).
  Defaults to `"CHF "`.

## Value

A named list of `ggplot` objects:

- `psm`: the price sensitivity meter plot.

- `nms_reach`: the reach per price, or `NULL` if the NMS extension was
  not used (`output_psm$nms` is `FALSE`).

- `nms_revenue`: the revenue per price, or `NULL` if the NMS extension
  was not used.

## Details

**Price sensitivity meter plot** (`psm`). For each price, the curves
show the share of respondents who consider the product

- *too cheap* (dotted blue) and *not cheap* (solid blue, i.e. 1 minus
  the share who find it cheap),

- *too expensive* (dotted red) and *not expensive* (solid red, i.e. 1
  minus the share who find it expensive).

The intersections of the curves are labelled:

- **IDP** (indifference price point): *not cheap* = *not expensive*,
  i.e. as many respondents find the price cheap as expensive.

- **OPP** (optimal price point): *too cheap* = *too expensive*, i.e. the
  price with the fewest respondents rejecting the product because of its
  price.

- **LPR** / **UPR** (lower / upper bound of the range of acceptable
  prices, shaded in grey): *too cheap* = *not cheap* and *too expensive*
  = *not expensive*. The definition of the range follows the
  `acceptable_range_definition` of the analysis.

**NMS plots** (`nms_reach`, `nms_revenue`). With the NMS extension
(arguments `pi_cheap` and `pi_expensive` of
[`pricesensitivitymeter::psm_analysis()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis.html)),
the purchase probabilities of the respondents are interpolated across
all prices. The reach plot shows the expected share of buyers per price,
the revenue plot reach times price. The dotted line marks the price that
maximizes reach or revenue.

The plots use the YouGov colors
([yougov_colors](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_colors.md))
and
[`ggplot2::theme_bw()`](https://ggplot2.tidyverse.org/reference/ggtheme.html)
and can be modified with the usual ggplot2 functions. For reporting with
a native PowerPoint chart, see
[`psm_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_save_data_for_chart.md)
and
[`psm_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_copy_pptx_template.md).

## References

Van Westendorp, P. (1976). NSS-Price Sensitivity Meter (PSM) - A new
approach to study consumer perception of price. *Proceedings of the 29th
ESOMAR Congress*, 139-167.

Newton, D., Miller, J. and Smith, P. (1993). A market acceptance
extension to traditional price sensitivity measurement. *Proceedings of
the American Marketing Association Advanced Research Techniques Forum*.

## See also

Other price sensitivity meter:
[`psm_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_copy_pptx_template.md),
[`psm_design_for_weighted()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_design_for_weighted.md),
[`psm_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_save_data_for_chart.md)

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
plots <- psm_plot(psm_nms, xlim = c(0, 50))
plots$psm

plots$nms_reach

plots$nms_revenue
```

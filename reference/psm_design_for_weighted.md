# Build a survey design object for weighted PSM analysis

Wraps
[`survey::svydesign()`](https://rdrr.io/pkg/survey/man/svydesign.html)
with an unclustered design (`ids = ~1`) and weights taken from a column
of `data`, for use with
[`pricesensitivitymeter::psm_analysis_weighted()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis_weighted.html)
(re-exported by YouAnalyser as
[`psm_analysis_weighted()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis_weighted.html)),
which expects a survey design instead of a data frame.

## Usage

``` r
psm_design_for_weighted(data, weight_var)
```

## Arguments

- data:

  A data frame containing the price sensitivity meter data and the
  weight column.

- weight_var:

  String giving the name of the column in `data` that holds the survey
  weights.

## Value

A `survey.design` object, as returned by
[`survey::svydesign()`](https://rdrr.io/pkg/survey/man/svydesign.html),
containing all columns of `data`.

## Details

The design treats the respondents as a simple random sample with unequal
weights: no clusters (primary sampling units), strata or finite
population correction. This is appropriate for typical online panel
surveys weighted to population targets. For complex samples (e.g. with
strata or clusters), build the design with
[`survey::svydesign()`](https://rdrr.io/pkg/survey/man/svydesign.html)
directly and pass it to the `design` argument of
[`psm_analysis_weighted()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis_weighted.html).

The weights must be positive and must not contain missing values. They
are used as given (not rescaled).

## See also

Other price sensitivity meter:
[`psm_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_copy_pptx_template.md),
[`psm_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_plot.md),
[`psm_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_save_data_for_chart.md)

## Examples

``` r
design <- psm_design_for_weighted(chm_synthetic, weight_var = "weight")
design
#> Independent Sampling design (with replacement)
#> survey::svydesign(ids = ~1, weights = data[[weight_var]], data = data)

psm_weighted <- psm_analysis_weighted(
  design = design,
  toocheap = "tooCheap",
  cheap = "cheap",
  expensive = "expensive",
  tooexpensive = "tooExpensive",
  validate = TRUE
)
summary(psm_weighted)
#> Van Westendorp Price Sensitivity Meter Analysis
#> 
#> Accepted Price Range: 5.89 - 19.42 
#> Indifference Price Point: 14.12797 
#> Optimal Price Point: 9.544475 
#> 
#> ---
#> 619 cases with individual price preferences were analyzed (weighted data).
#> Total data set consists of 815 cases. Analysis was limited to cases with transitive price preferences.
#> (Removed: n = 196 / 24% of data)
```

# Exploratory data analysis: correlation

Compute and visualize correlations between variables. Use it to see
which variables are related, to find redundant items (very high
correlations) and, before a regression such as
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
to check the predictors for multicollinearity.

## Usage

``` r
eda_correlation(
  data,
  variables = NULL,
  correlation_type = "pearson",
  correlation_args = list(),
  ggcorr_args = list(label = TRUE, label_size = 2, low = yougov_colors[["Blue 1"]], mid =
    "white", high = yougov_colors[["Red 1"]])
)
```

## Arguments

- data:

  A data frame.

- variables:

  Optional. A character vector of variable names to include in the
  correlation analysis. If `NULL`, all variables are used.

- correlation_type:

  Optional. Can be `"pearson"`, `"spearman"`, or `"tetrachoric"` (useful
  if variables are binary) among others. Check `method` argument in
  [`correlation::correlation()`](https://easystats.github.io/correlation/reference/correlation.html)
  to see all options. Defaults to `"pearson"`.

- correlation_args:

  Optional. A list of additional arguments passed to
  [`correlation::correlation()`](https://easystats.github.io/correlation/reference/correlation.html).

- ggcorr_args:

  Optional. A list of arguments passed to
  [`GGally::ggcorr()`](https://ggobi.github.io/ggally/reference/ggcorr.html).

## Value

A list with the elements:

- `d`: the correlations (class `easycorrelation`, a data frame) as
  returned by
  [`correlation::correlation()`](https://easystats.github.io/correlation/reference/correlation.html),
  with one row per pair of variables (`Parameter1`, `Parameter2`), the
  coefficient (e.g. `r` or `rho`), its 95% confidence interval
  (`CI_low`, `CI_high`), the test statistic, the p-value `p` (adjusted
  for multiple testing with the Holm method by default, see
  `correlation_args`) and the number of observations `n_Obs`. Use
  `summary(d)` for a correlation matrix with significance stars, or
  `as.matrix(d)` for the full matrix of coefficients.

- `p`: a ggplot object visualizing the correlation matrix.

## Details

The correlations are computed with
[`correlation::correlation()`](https://easystats.github.io/correlation/reference/correlation.html)
for all pairs of numeric variables (other variables are ignored), each
pair on the respondents with valid values in both variables (pairwise
deletion). Value labels are ignored, so haven-labelled variables are
treated as numeric. Recode user-defined missing values (e.g. 99 = "don't
know") to `NA` first, e.g. with
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md),
as they would otherwise be treated as valid values.

Choosing the correlation type:

- `"pearson"` (default): linear relationship between (quasi-)metric
  variables, e.g. rating scales with 5 or more points.

- `"spearman"`: monotonic relationship, based on ranks. More robust to
  outliers and skewed distributions. Can take several seconds per pair
  of variables in large samples with many tied values (e.g. rating
  scales).

- `"tetrachoric"` / `"polychoric"`: binary / ordinal variables, assuming
  an underlying continuous variable.

The plot
([`GGally::ggcorr()`](https://ggobi.github.io/ggally/reference/ggcorr.html))
shows the correlation matrix with the coefficients as labels, positive
correlations in red and negative ones in blue. As a rule of thumb,
correlations above about 0.8 between predictors of a regression indicate
problematic multicollinearity.

## See also

Other eda:
[`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md),
[`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md),
[`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md),
[`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md),
[`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md),
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md)

## Examples

``` r
# Compute and visualize correlations for a subset of variables
corrs <- eda_correlation(
  bkw_processed,
  variables = c("F600", "F800_1", "F800_2", "F800_3", "F800_4", "F800_5")
)
corrs$d
#> # Correlation Matrix (pearson-method)
#> 
#> Parameter1 | Parameter2 |    r |       95% CI | t(1102) |         p
#> -------------------------------------------------------------------
#> F600       |     F800_1 | 0.33 | [0.27, 0.38] |   11.45 | < .001***
#> F600       |     F800_2 | 0.43 | [0.38, 0.48] |   15.78 | < .001***
#> F600       |     F800_3 | 0.40 | [0.35, 0.45] |   14.52 | < .001***
#> F600       |     F800_4 | 0.46 | [0.41, 0.50] |   17.13 | < .001***
#> F600       |     F800_5 | 0.42 | [0.37, 0.47] |   15.56 | < .001***
#> F800_1     |     F800_2 | 0.56 | [0.51, 0.59] |   22.17 | < .001***
#> F800_1     |     F800_3 | 0.60 | [0.56, 0.64] |   25.09 | < .001***
#> F800_1     |     F800_4 | 0.53 | [0.49, 0.57] |   20.80 | < .001***
#> F800_1     |     F800_5 | 0.51 | [0.47, 0.55] |   19.76 | < .001***
#> F800_2     |     F800_3 | 0.54 | [0.49, 0.58] |   21.18 | < .001***
#> F800_2     |     F800_4 | 0.60 | [0.56, 0.64] |   24.98 | < .001***
#> F800_2     |     F800_5 | 0.54 | [0.50, 0.58] |   21.27 | < .001***
#> F800_3     |     F800_4 | 0.59 | [0.55, 0.62] |   24.03 | < .001***
#> F800_3     |     F800_5 | 0.50 | [0.45, 0.54] |   19.07 | < .001***
#> F800_4     |     F800_5 | 0.57 | [0.53, 0.61] |   23.30 | < .001***
#> 
#> p-value adjustment method: Holm (1979)
#> Observations: 1104
corrs$p


# Correlation matrix
summary(corrs$d)
#> # Correlation Matrix (pearson-method)
#> 
#> Parameter |  F800_5 |  F800_4 |  F800_3 |  F800_2 |  F800_1
#> -----------------------------------------------------------
#> F600      | 0.42*** | 0.46*** | 0.40*** | 0.43*** | 0.33***
#> F800_1    | 0.51*** | 0.53*** | 0.60*** | 0.56*** |        
#> F800_2    | 0.54*** | 0.60*** | 0.54*** |         |        
#> F800_3    | 0.50*** | 0.59*** |         |         |        
#> F800_4    | 0.57*** |         |         |         |        
#> 
#> p-value adjustment method: Holm (1979)

# Without adjusting the p-values for multiple testing
eda_correlation(
  bkw_processed,
  variables = c("F600", "F800_1", "F800_2"),
  correlation_args = list(p_adjust = "none")
)$d
#> # Correlation Matrix (pearson-method)
#> 
#> Parameter1 | Parameter2 |    r |       95% CI | t(1102) |         p
#> -------------------------------------------------------------------
#> F600       |     F800_1 | 0.33 | [0.27, 0.38] |   11.45 | < .001***
#> F600       |     F800_2 | 0.43 | [0.38, 0.48] |   15.78 | < .001***
#> F800_1     |     F800_2 | 0.56 | [0.51, 0.59] |   22.17 | < .001***
#> 
#> p-value adjustment method: none
#> Observations: 1104

# Use e.g. `correlation_type = "tetrachoric"` if variables are binary
eda_correlation(bkw_bin, correlation_type = "tetrachoric")$p
```

# Interactive KDA workflow in the console

Guides the user through a complete Key Driver Analysis in the console:
data import, exploratory data analysis (EDA) with checks of the data,
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
(or
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
if the data has missing values), checks of the results, export of all
plots and, optionally, the preparation of the PowerPoint report. The
function is meant to be run from the template script of a KDA project
created with `ya_setup_folder_structure(template = "kda")`, with the
working directory set to the project folder.

## Usage

``` r
kda_interactive_workflow(
  path_to_data,
  outcome,
  predictors,
  preparePPTX = FALSE,
  importance_method = "auto"
)
```

## Arguments

- path_to_data:

  A single string: the path to the SPSS data file (`.sav`). The file is
  copied into the project folder and read from there.

- outcome:

  A single string: the name of the outcome variable.

- predictors:

  A character vector with the names of the predictors.

- preparePPTX:

  Logical. Whether to prepare the PowerPoint report (step 5). Defaults
  to `FALSE`.

- importance_method:

  The importance measure: one of `"auto"` (default), `"domir"`, `"jrw"`
  or `"sumOfCoefficients"` (see "Details").

## Value

`NULL`, invisibly. Called for its side effects: the messages and checks
in the console and the files saved to the project folder.

## Details

The workflow consists of the following steps:

1.  **Import.** The SPSS file is copied to `./01_input/data/raw/` and
    read with
    [`haven::read_sav()`](https://haven.tidyverse.org/reference/read_spss.html)
    (user-defined missing values become `NA`). Only `outcome` and
    `predictors` are kept.

2.  **EDA.**
    [`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md)
    opens a summary of the data in the browser and
    [`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md)
    shows the correlation matrix as an image. The workflow stops with an
    error if a predictor correlates negatively with the outcome. If the
    data has missing values, the number of missing values per variable
    and of affected respondents is reported, together with a warning
    that the workflow relies on a thorough inspection of the data and
    that the missing values (also in the outcome) will be imputed;
    variables with more than 20% missing values are flagged in red. You
    are then asked to confirm that the data is fine (no unexpected
    values such as `99`, only genuine missing values, all predictors
    positively correlated with the outcome).

3.  **KDA.** Without missing values,
    [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
    is run with `diagnostics = TRUE`. With missing values,
    [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
    is run with 100 imputations (predictive mean matching, seed 123) and
    the results are aggregated with the median; this takes several
    minutes. The \\R^2\\ of the model (with imputation: the median
    across the imputed datasets) is reported with a rating (low \< 0.2,
    moderate \< 0.4, high), and significant negative coefficients (with
    imputation: pooled with Rubin's rules) are flagged.

4.  **Export.** All plots are saved as JPEG files (30 x 20 cm, named by
    their names in `plots`, see
    [`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md))
    to `./03_output/plots/` (with imputation also the missing data
    pattern, `missings_pattern.jpeg`), and the IPMA plot is printed.

5.  **PowerPoint** (optional, `preparePPTX = TRUE`). You are asked for a
    file name; the IPMA data is written to
    `./03_output/data/<name>.xlsx`
    ([`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md))
    and the PowerPoint template is copied to
    `./03_output/reports/<name>.pptx`
    ([`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md)).

The function requires an interactive session
([`utils::menu()`](https://rdrr.io/r/utils/menu.html) and
[`readline()`](https://rdrr.io/r/base/readline.html)). The console
output of a complete run, with and without missing values, is shown in
[`vignette("kda", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/kda.md).

## See also

Other key driver analysis:
[`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md),
[`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md),
[`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md),
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md),
[`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md),
[`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md),
[`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md),
[`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md),
[`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md),
[`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md),
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md),
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)

## Examples

``` r
if (FALSE) { # interactive()
# Set up a KDA project in a temporary folder
ya_setup_folder_structure("my_kda", base_path = tempdir(), template = "kda")
project <- file.path(tempdir(), "my_kda")

# Write example data as SPSS file
path_sav <- file.path(tempdir(), "bkw.sav")
haven::write_sav(bkw_processed, path_sav)

# Run the workflow from the project folder
old_wd <- setwd(project)
kda_interactive_workflow(
  path_to_data = path_sav,
  outcome = "F600",
  predictors = c("F800_1", "F800_2", "F800_3", "F800_4", "F800_5"),
  preparePPTX = TRUE
)
setwd(old_wd)
}
```

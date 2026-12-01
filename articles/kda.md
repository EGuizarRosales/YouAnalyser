# 3. Key Driver Analysis

``` r

library(YouAnalyser)
library(dplyr)
```

## Introduction

A **Key Driver Analysis (KDA)** answers the question: *which aspects
(drivers) matter most for an outcome, and where should a brand improve?*
A typical example: how attractive do respondents find a company as an
employer (the *outcome*), and how well does the company fit a number of
aspects that are important for an employer, such as job security, salary
or flexible working hours (the *drivers* or *predictors*)?

A KDA combines two pieces of information for each driver:

- **Importance:** How strongly is the driver related to the outcome? The
  outcome is regressed on all drivers (linear regression, or logistic
  regression for a binary outcome). The explained variance of this model
  (R^2) is then divided among the drivers, taking into account that the
  drivers are correlated with each other. The importance of a driver is
  its share of the explained variance, e.g. “salary accounts for 15% of
  the explained variance”.
- **Performance:** How well does the brand perform on the driver? This
  is the mean rating of the driver, rescaled to the range of its scale:
  0% means that all respondents chose the lowest, 100% that all
  respondents chose the highest scale point.

The **Importance-Performance Matrix Analysis (IPMA)** (Martilla & James,
1977; Ringle & Sarstedt, 2016) plots importance against performance. The
mean importance and the mean performance across all drivers divide the
plot into four quadrants, each with a recommendation for action:

| Importance | Performance | Recommendation |
|----|----|----|
| above average | below average | **Concentrate here**: important, but the brand performs poorly. The largest potential for improvement. |
| above average | above average | **Keep up the good work**: important, and the brand performs well. |
| below average | above average | **Possible overkill**: the brand performs well on a less important driver. |
| below average | below average | **Low priority**: less important, and the brand performs poorly. |

The IPMA plot is the main output of a KDA. Note that the quadrants are
defined relative to the analysed drivers: adding or removing drivers can
change the recommendations.

The KDA functions of YouAnalyser all start with `kda_` and are covered
in the following sections, from the most general to the most specific:

| Section | Question | Functions |
|----|----|----|
| 1\. The interactive workflow | How do I get from an SPSS file to an IPMA plot, with all checks? | [`ya_setup_folder_structure()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_setup_folder_structure.md), [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md) |
| 2\. KDA in one function call | How do I run a KDA with full control over the settings? | [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md) |
| 3\. Missing data | What if respondents did not answer all questions? | [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md) |
| 4\. Reporting | How do I export the plots and chart the IPMA in PowerPoint? | [`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md), [`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md), [`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md) |
| 5\. Further topics | Binary outcomes, importance methods, model diagnostics, the individual steps of a KDA and KDAs for several groups | [`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md), [`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md), [`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md), [`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md), [`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md), [`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md), [`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md), [`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md), [`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md) |

The methods behind the importance measures are explained in more detail
in the appendix. The documentation of each function
(e.g. [`?kda_regression`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md))
contains further details, formulas and references.

**A note on the data:** all KDA functions expect *haven-labelled* data,
i.e. data with variable labels and value labels as read from an SPSS
file with
[`haven::read_sav()`](https://haven.tidyverse.org/reference/read_spss.html).
The variable labels are used in the plots, and the value labels define
the range of the scales (needed for the performance). If your data is
not in this format, see
[`vignette("dp", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/dp.md)
on data processing. Make sure that codes such as 99 = “don’t know” are
set as missing values and that their value labels are removed. Otherwise
they are taken as the maximum of the scale.

### Example data

We use the following datasets throughout this vignette. All of them are
synthetic data based on a real employer branding study (see
[`?bkw_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_synthetic.md)):

- **`bkw_processed`**: 1,104 respondents without missing values. The
  outcome `F600` is the attractiveness of the company as an employer (1
  = “Überhaupt nicht attraktiv” to 7 = “Sehr attraktiv”), the 14
  predictors `F800_1` to `F800_14` measure how well the company fits
  various aspects of an employer (1 = “Überhaupt nicht gut” to 7 = “Sehr
  gut”).
- **`bkw_missings`**: the same variables for 1,216 respondents, with
  missing values in all variables, and the additional variables
  `country` and `cluster`.
- **`bkw_bin_outcome`**: like `bkw_processed`, but with a binary outcome
  (0 = “Nicht attraktiv”, 1 = “Attraktiv”).
- **`bkw_synthetic`**: like `bkw_missings`, but without missing values.
  Used to run a KDA for each segment (`cluster`).

## 1. The interactive workflow

The quickest way to a complete KDA is the interactive workflow
[`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md).
It guides you through all steps in the console, checks the data and the
results, and saves all outputs in a project folder. We recommend it for
most standard KDAs.

### Setting up a project

First, create a project folder with the KDA template:

``` r

ya_setup_folder_structure(
  folder_name = "myKDAProject", # No spaces or special characters
  base_path = tcltk::tk_choose.dir(), # Or a path, e.g. "C:/Users/abc/Documents"
  template = "kda",
  make_rproj = FALSE # As we are working in Positron, we set this to FALSE (default)
)
```

This creates the folder `myKDAProject` with the subfolders `01_input`
(the data), `02_scripts` (the KDA template script `kda.R`) and
`03_output` (data, plots and reports). With `make_rproj = TRUE`, the
folder is also set up as an R project and opened, so that the working
directory is the project folder. This is required, because the workflow
saves all files relative to it.

Open the template script `02_scripts/kda.R`:

![The template script 02_scripts/kda.R](fig/kda_workflow.png)

The template script `02_scripts/kda.R`

Then:

1.  Run the first two lines to load the packages.
2.  In the section “PLEASE EDIT”, enter the name of the outcome
    (`myOutcome`) and the names of the predictors (`myPredictors`), and
    choose whether to prepare a PowerPoint report (`myPreparePPTX`).
3.  Run the section “PLEASE EDIT”. A file dialog opens
    ([`ya_choose_file()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_choose_file.md)):
    select your SPSS data file (`.sav`).
4.  Run the section “INTERACTIVE KDA”, i.e. the call to
    [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md),
    and follow the instructions in the console.

### What the workflow does

[`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md)
runs the following steps:

1.  **Import:** The SPSS file is copied to `01_input/data/raw/` and
    read. Only the outcome and the predictors are kept.
2.  **Exploratory data analysis (EDA):** A summary of the data opens in
    the browser
    ([`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md))
    and the correlation matrix opens as an image
    ([`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md)).
    The workflow stops if a predictor correlates negatively with the
    outcome. If the data has missing values, they are reported (see
    below). You are then asked to confirm that the data is fine.
3.  **KDA:** Without missing values,
    [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
    is run (section 2). With missing values,
    [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
    is run instead, with 100 imputations (section 3). The R^2 of the
    model is rated (low \< 0.2, moderate \< 0.4, high), and significant
    negative coefficients are flagged.
4.  **Export:** All plots are saved to `03_output/plots/` and the IPMA
    plot is shown.
5.  **PowerPoint** (optional, `preparePPTX = TRUE`): You are asked for a
    file name. The data of the IPMA plot is saved as an Excel file in
    `03_output/data/` and the PowerPoint template is copied to
    `03_output/reports/` (section 4).

Always check the data summary and the correlation matrix carefully
before you confirm. The workflow checks some things automatically, but
it cannot tell whether e.g. a value of 99 is a valid answer or an
undeclared “don’t know”.

### Example without missing values

We run the workflow on `bkw_processed` with the outcome `F600` and the
first eight predictors, as in the template script. Below is the complete
console output, including the question asked in the console (answered
with `1`) and the file name entered for the PowerPoint report
(`kda_report`):

``` r

kda_interactive_workflow(
  path_to_data = my_path_to_data,
  outcome = "F600",
  predictors = paste0("F800_", 1:8),
  preparePPTX = TRUE
)
#> 
#> ── Exploratory Data Analysis (EDA) ─────────────────────────────────────────────
#> 
#> ── Data Frame Summary
#> ℹ Summary table is displayed in the browser. Please check your browser windows or tabs.
#> 
#> ℹ Check the data summary (browser) and correlation matrix (picture) and confirm the following:
#> 1. Are there no unexpected values (e.g., values like "99") and no missing
#> values in the data?
#> 2. Are all predictors positively correlated with the outcome variable? (bottom
#> row in correlation matrix)
#> 
#> Could you confirm the above points? Are you ready to run the KDA?
#> 
#> 1: Yes!
#> 2: No, I need to work on my data again.
#> 
#> Selection: 1
#> 
#> ── Key Driver Analysis (KDA) ───────────────────────────────────────────────────
#> ℹ Running `kda_regression()` with default settings...
#> ✔ KDA completed successfully!
#> # R2 for Linear Regression
#>        R2: 0.286
#>   adj. R2: 0.280
#> → Moderate R² detected (0.2 ≤ R² < 0.4): 28.56% of variance explained.
#> ℹ While this is not necessarily a problem, consider whether additional
#>   predictors or model adjustments could improve the explanatory power.
#> ℹ Saving all created plots ...
#> ✔ All plots saved successfully to the folder './03_output/plots'!
#> 
#> ── Your Main Output: The IPMA Plot ──
#> 
```

![plot of chunk workflow-run](fig/kda-workflow-run-1.png)

plot of chunk workflow-run

    #> → Have a look at the IPMA plot in your plots pane, also saved here: './03_output/plots/ipma_scatterPlot.jpeg'
    #> ── Charting in PowerPoint ──────────────────────────────────────────────────────
    #> 
    #> How would you like to name your PowerPoint Reporting file?
    #> 
    #> Enter the file name (without extension, no special characters, no spaces): kda_report
    #> ✔ Data saved to '03_output/data/kda_report.xlsx'
    #> ✔ KDA PowerPoint template copied to '03_output/reports/kda_report.pptx'
    #> ✔ Setup for PowerPoint reporting has been created successfully!
    #> 
    #> ℹ Open './03_output/data/kda_report.xlsx' to copy the data for the IPMA scatter
    #>   plot into the PowerPoint template.
    #> 
    #> ℹ Open the PowerPoint template './03_output/reports/kda_report.pptx' and paste
    #>   the data using 'Edit Data' > 'Edit Data in Excel'.
    #> 
    #> 
    #> 
    #> ✔ Workflow completed successfully!
    #> 
    #> 
    #> 
    #> → You can now find all outputs in the './03_output' folder.
    #> 
    #> 
    #> 
    #> ────────────────────────────────────────────────────────────────────────────────

The folder `03_output` now contains all plots, the Excel file with the
data for the PowerPoint chart and the PowerPoint template:

``` r

fs::dir_tree("03_output")
#> 03_output
#> ├── data
#> │   └── kda_report.xlsx
#> ├── plots
#> │   ├── diagnostics_correlation.jpeg
#> │   ├── diagnostics_model.jpeg
#> │   ├── importance_barPlot.jpeg
#> │   ├── ipma_scatterPlot.jpeg
#> │   ├── model_forestPlot.jpeg
#> │   └── performance_barPlot.jpeg
#> └── reports
#>     └── kda_report.pptx
```

Section 2 explains these plots in detail, and section 4 shows how to
fill the PowerPoint template.

### Example with missing values

Survey data often has missing values, e.g. because respondents answered
“don’t know”. The workflow handles them automatically: instead of
excluding all respondents with a missing value, it imputes the missing
values with multiple imputation (see section 3).

We run the same workflow on `bkw_missings`. The only difference in the
output is the report of the missing values after the EDA and the KDA
with multiple imputation, which takes a few minutes:

``` r

kda_interactive_workflow(
  path_to_data = my_path_to_data,
  outcome = "F600",
  predictors = paste0("F800_", 1:8),
  preparePPTX = TRUE
)
#> 
#> ── Exploratory Data Analysis (EDA) ─────────────────────────────────────────────
#> 
#> ── Data Frame Summary
#> ℹ Summary table is displayed in the browser. Please check your browser windows or tabs.
#> 
#> ── Missing data detected ──
#> 
#> Missing values per variable (N = 1216):
#> • F600: 5 (0.41%)
#> • F800_1: 6 (0.49%)
#> • F800_2: 12 (0.99%)
#> • F800_3: 9 (0.74%)
#> • F800_4: 7 (0.58%)
#> • F800_5: 8 (0.66%)
#> • F800_6: 7 (0.58%)
#> • F800_7: 10 (0.82%)
#> • F800_8: 9 (0.74%)
#> Respondents with at least one missing value: 73 of 1216 (6.00%)
#> 
#> ℹ The KDA will therefore be run with `kda_regression_with_imputation()` instead
#>   of `kda_regression()`:
#>   the missing values are imputed 100 times (multiple imputation with mice,
#>   predictive mean matching, seed 123),
#>   the KDA is run on each imputed dataset, and the results are aggregated with
#>   the median.
#>   This may take several minutes.
#> 
#> ! IMPORTANT: This workflow assumes that you inspected your data very well
#>   during the EDA.
#> ! Every missing value must be a genuine missing value that may be imputed:
#>   answer codes such as "99" or 'don't know' must be set as (user-defined)
#>   missing values, and there must be no structural missing values (e.g.,
#>   questions not asked due to filters).
#> ! Multiple imputation assumes that the values are missing at random (i.e., the
#>   missingness can be explained by the observed data).
#> ! The outcome F600 has missing values, which are imputed as well.
#> 
#> ℹ Check the data summary (browser) and correlation matrix (picture) and confirm the following:
#> 1. Are there no unexpected values (e.g., values like "99"), and are all missing
#> values genuine missing values that may be imputed?
#> 2. Are all predictors positively correlated with the outcome variable? (bottom
#> row in correlation matrix)
#> 
#> Could you confirm the above points? Are you ready to run the KDA?
#> 
#> 1: Yes!
#> 2: No, I need to work on my data again.
#> 
#> Selection: 1
#> 
#> ── Key Driver Analysis (KDA) with multiple imputation ──────────────────────────
#> ℹ Your data has missing values, so `kda_regression_with_imputation()` is run
#>   instead of `kda_regression()`.
#>   Imputation: m = 100 imputed datasets, predictive mean matching ("pmm"), seed
#>   123.
#>   Aggregation of importance, performance and R² across the imputed datasets:
#>   median.
#>   Coefficients: pooled across the imputed datasets with Rubin's rules.
#> ! This may take several minutes. Please be patient...
#> ✔ KDA with multiple imputation (m = 100) completed successfully!
#> → Moderate R² (median across the 100 imputed datasets) detected (0.2 ≤ R² <
#>   0.4): 30.36% of variance explained.
#> ℹ While this is not necessarily a problem, consider whether additional
#>   predictors or model adjustments could improve the explanatory power.
#> ℹ Saving all created plots ...
#> ✔ All plots saved successfully to the folder './03_output/plots'!
#> 
#> ── Your Main Output: The IPMA Plot ──
#> 
```

![plot of chunk
workflow-run-missings](fig/kda-workflow-run-missings-1.png)

plot of chunk workflow-run-missings

    #> → Have a look at the IPMA plot in your plots pane, also saved here: './03_output/plots/ipma_scatterPlot.jpeg'
    #> ── Charting in PowerPoint ──────────────────────────────────────────────────────
    #> 
    #> How would you like to name your PowerPoint Reporting file?
    #> 
    #> Enter the file name (without extension, no special characters, no spaces): kda_report
    #> ✔ Data saved to '03_output/data/kda_report.xlsx'
    #> ✔ KDA PowerPoint template copied to '03_output/reports/kda_report.pptx'
    #> ✔ Setup for PowerPoint reporting has been created successfully!
    #> 
    #> ℹ Open './03_output/data/kda_report.xlsx' to copy the data for the IPMA scatter
    #>   plot into the PowerPoint template.
    #> 
    #> ℹ Open the PowerPoint template './03_output/reports/kda_report.pptx' and paste
    #>   the data using 'Edit Data' > 'Edit Data in Excel'.
    #> 
    #> 
    #> 
    #> ✔ Workflow completed successfully!
    #> 
    #> 
    #> 
    #> → You can now find all outputs in the './03_output' folder.
    #> 
    #> 
    #> 
    #> ────────────────────────────────────────────────────────────────────────────────

The report lists the missing values per variable and the number of
respondents with at least one missing value. Variables with more than
20% missing values would additionally be flagged in red. Take the orange
warnings seriously: the imputation is only valid if all missing values
are genuine missing values. Codes such as 99 = “don’t know” must be set
as missing values, and there must be no *structural* missing values,
i.e. questions that were not asked due to a filter. Such values must not
be imputed.

The output folder additionally contains the missing data pattern
(`missings_pattern.jpeg`, see section 3) and the two diagnostic plots of
the imputation:

``` r

fs::dir_tree("03_output")
#> 03_output
#> ├── data
#> │   └── kda_report.xlsx
#> ├── plots
#> │   ├── diagnostics_correlation.jpeg
#> │   ├── diagnostics_importance.jpeg
#> │   ├── diagnostics_performance.jpeg
#> │   ├── importance_barPlot.jpeg
#> │   ├── ipma_scatterPlot.jpeg
#> │   ├── missings_pattern.jpeg
#> │   ├── model_forestPlot.jpeg
#> │   └── performance_barPlot.jpeg
#> └── reports
#>     └── kda_report.pptx
```

The interactive workflow uses fixed, recommended settings. For more
control, e.g. another importance method, customized plots, other
imputation settings or several KDAs at once, use the functions of the
workflow directly, as shown in the following sections.

## 2. KDA in one function call: `kda_regression()`

[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
is the main function of the KDA module. It runs all steps of a KDA in
one call:

1.  **Model:** It fits a linear regression model of the outcome on the
    predictors, or a logistic regression model if the outcome is binary
    (section 5).
2.  **Diagnostics** (optional): It shows the correlation matrix of all
    variables and checks the assumptions of the model.
3.  **Importance:** It computes the importance of each predictor.
4.  **Performance:** It computes the performance of each predictor.
5.  **IPMA:** It assigns each predictor to a quadrant.
6.  **Plots:** It creates a plot for each step.

Each of these steps is also available as a separate function (see
section 5).

### Arguments

[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
needs either

- `data`, `outcome` and `predictors`: a data frame with haven-labelled
  variables, the name of the outcome (a single string) and the names of
  the predictors (a character vector, e.g. `paste0("F800_", 1:14)`).
  *All* columns of `data` must be haven-labelled, so select the outcome
  and the predictors first; or
- `model`: a fitted linear
  ([`stats::lm()`](https://rdrr.io/r/stats/lm.html)) or logistic
  (`stats::glm(family = binomial())`) regression model, fitted on
  haven-labelled data (see section 5).

The other arguments have recommended defaults:

- `importance_method = "auto"`: The importance measure. `"auto"` uses
  dominance analysis (`"domir"`) for models with up to 15 predictors and
  Johnson’s relative weights (`"jrw"`) for more predictors. See section
  5 and the appendix for the methods.
- `diagnostics = FALSE`: Whether to compute the model diagnostics
  (correlation matrix and model assumptions).
- `importance_barPlot_args`, `performance_barPlot_args`,
  `ipma_scatterPlot_args`: Lists of further arguments for the plots,
  passed to
  [`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md),
  [`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md)
  and
  [`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md).
  For example,
  `performance_barPlot_args = list(color = yougov_colors[["Teal 1"]])`
  colors the bars of the performance plot in YouGov teal, and
  `ipma_scatterPlot_args = list(show_labels = FALSE)` removes the labels
  from the IPMA plot.

Missing values are excluded *listwise*: respondents with a missing value
in any of the variables are dropped. Use
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
to impute them instead (section 3).

### Example

We run a KDA of `F600` on all 14 predictors of `bkw_processed`, with
diagnostics. With 14 predictors, the dominance analysis has to fit
2^{14} - 1 = 16{,}383 submodels. We therefore use Johnson’s relative
weights, which give very similar results in a fraction of the time (see
section 5):

``` r

kda <- kda_regression(
  data = bkw_processed,
  outcome = "F600",
  predictors = paste0("F800_", 1:14),
  importance_method = "jrw",
  diagnostics = TRUE
)
```

The result is a list with the following elements:

- `model`: the fitted model (`kda$model$model`) and its coefficients
  (`kda$model$parameters`).
- `importance`, `performance`, `ipma`: the results of the individual
  steps. Each of them contains a table `out` with one row per predictor.
- `plots`: all plots. Each plot is a list with the plot data `d` and the
  ggplot2 object `p`.

``` r

names(kda$plots)
#> [1] "diagnostics_correlation" "diagnostics_model"      
#> [3] "model_forestPlot"        "importance_barPlot"     
#> [5] "performance_barPlot"     "ipma_scatterPlot"
```

The table of the IPMA summarizes the KDA: the importance and performance
of each predictor (as ratio, percent and rank) and its quadrant:

``` r

kda$ipma$out |>
  select(predictor, Importance_Percent, Performance_Percent, recommendation)
#> # A tibble: 14 × 4
#>    predictor Importance_Percent Performance_Percent recommendation   
#>    <chr>                  <dbl>               <dbl> <fct>            
#>  1 F800_12                12.8                 59.8 Concentrate here 
#>  2 F800_9                 12.5                 58.8 Concentrate here 
#>  3 F800_4                  9.11                60.4 Concentrate here 
#>  4 F800_14                 8.48                56.9 Concentrate here 
#>  5 F800_8                  7.55                59.1 Concentrate here 
#>  6 F800_5                  7.12                59.8 Low priority     
#>  7 F800_13                 6.97                60.1 Low priority     
#>  8 F800_2                  6.77                61.8 Possible overkill
#>  9 F800_3                  6.45                63.5 Possible overkill
#> 10 F800_11                 6.17                56.6 Low priority     
#> 11 F800_7                  5.93                62.2 Possible overkill
#> 12 F800_10                 3.98                65.0 Possible overkill
#> 13 F800_6                  3.19                65.3 Possible overkill
#> 14 F800_1                  2.98                67.9 Possible overkill
```

Tip: type `kda$` in the console and use the tab completion to explore
all elements of the result.

### Reading the results

We go through the plots in the order of the analysis.

**Model diagnostics** (only with `diagnostics = TRUE`). The correlation
matrix shows the correlations between all variables of the model
([`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md)).
Check that all predictors correlate positively with the outcome (bottom
row), and look for very high correlations between predictors, which make
their individual contributions hard to separate (multicollinearity):

``` r

kda$plots$diagnostics_correlation$p
```

![plot of chunk
kda-diagnostics-correlation](fig/kda-kda-diagnostics-correlation-1.png)

plot of chunk kda-diagnostics-correlation

The second diagnostic checks the assumptions of the regression model
with
[`performance::check_model()`](https://easystats.github.io/performance/reference/check_model.html)
(see section 5 for details):

``` r

plot(kda$plots$diagnostics_model$p)
```

![plot of chunk
kda-diagnostics-model](fig/kda-kda-diagnostics-model-1.png)

plot of chunk kda-diagnostics-model

**Forest plot.** The regression coefficients with their 95% confidence
intervals. A coefficient shows by how much the outcome changes if the
predictor increases by one scale point, with all other predictors held
constant. Transparent points are not significant. The subtitle reports
the R^2, i.e. the share of the variance of the outcome explained by all
predictors together. With correlated predictors, the coefficients can be
unstable or even negative, although the simple correlation with the
outcome is positive. This is why the importance is not based on the
coefficients, but on a decomposition of R^2:

``` r

kda$plots$model_forestPlot$p
```

![plot of chunk kda-forest](fig/kda-kda-forest-1.png)

plot of chunk kda-forest

**Importance.** The share of the explained variance attributable to each
predictor. The bars sum to 100%. The label shows the share in percent
and, in brackets, the contribution to R^2. The contributions sum to the
total R^2 in the subtitle:

``` r

kda$plots$importance_barPlot$p
```

![plot of chunk kda-importance](fig/kda-kda-importance-1.png)

plot of chunk kda-importance

**Performance.** The mean of each predictor, rescaled to the range of
its scale (0% = all respondents chose the lowest, 100% = all respondents
chose the highest scale point). The label shows the performance in
percent and, in brackets, the mean on the original scale:

``` r

kda$plots$performance_barPlot$p
```

![plot of chunk kda-performance](fig/kda-kda-performance-1.png)

plot of chunk kda-performance

**IPMA.** Importance (x-axis) against performance (y-axis). The grey
lines mark the mean importance and the mean performance, which define
the four quadrants (see the introduction). The points are numbered in
the order of the predictors in the model:

``` r

kda$plots$ipma_scatterPlot$p
```

![plot of chunk kda-ipma](fig/kda-kda-ipma-1.png)

plot of chunk kda-ipma

The drivers in the quadrant “Concentrate here” are the most relevant for
the client: they matter for the attractiveness of the employer, but the
company performs below average on them.

## 3. Missing data: `kda_regression_with_imputation()`

[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
excludes all respondents with a missing value in any of the variables
(listwise deletion). With many predictors, this quickly removes a large
part of the sample, and the remaining respondents may no longer be
representative.
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
instead *imputes* the missing values with multiple imputation, runs the
KDA on each imputed dataset and aggregates the results.

The best way to deal with missing values is to avoid them: **if the
outcome and the predictors are planned for a KDA, do not offer a “don’t
know” option in the questionnaire unless it is really necessary.**

### Preparing the data

Before the imputation, make sure that

- all missing values are coded as `NA`, and the value labels of codes
  such as 99 = “don’t know” are removed, e.g. with
  [`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md)
  (see the section “User-defined missing values” in
  [`vignette("dp", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/dp.md)).
  **This is especially important for data collected with Survalyzer.**
- all missing values are genuine missing values that may be imputed:
  questions that were not asked due to a filter must not be imputed.
- `data` only contains the outcome, the predictors and optionally a few
  further variables that help to predict the missing values. *All*
  columns of `data` are imputed and used to predict the missing values.

[`mice::md.pattern()`](https://amices.org/mice/reference/md.pattern.html)
gives an overview of the missing values:

``` r

missings <- bkw_missings |>
  select(country, cluster, F600, F800_1:F800_14)

pattern <- mice::md.pattern(missings, rotate.names = TRUE)
```

![plot of chunk missings-pattern](fig/kda-missings-pattern-1.png)

plot of chunk missings-pattern

The plot shows each *pattern* of missing values as a row (blue =
observed, red = missing):

- **Left:** the number of respondents with this pattern. The first row
  is the respondents without any missing value.
- **Right:** the number of missing values in this pattern.
- **Bottom:** the number of missing values per variable, and in the
  bottom right corner the total number of missing values.

``` r

# Number of respondents with at least one missing value
sum(!stats::complete.cases(missings))
#> [1] 112
```

### Running the KDA with multiple imputation

[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
has the same arguments as
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
(except for `diagnostics`), plus the arguments for the imputation:

- `imputation_args`: arguments for
  [`mice::mice()`](https://amices.org/mice/reference/mice.html). The
  default `list(m = 100, method = "pmm", seed = 123, printFlag = FALSE)`
  creates 100 imputed datasets with predictive mean matching (which only
  imputes values that occur in the data) and a fixed seed for
  reproducible results. A supplied list replaces the whole default list,
  so always include `m` and `seed`.
- `imputation_aggregation_function`: how the importance, performance and
  R^2 are aggregated across the imputed datasets, `"median"` (default)
  or `"mean"`.
- `show_progress`: whether to show progress bars.

We use the defaults with Johnson’s relative weights. With 100
imputations, this takes a few minutes. If it takes too long, lower the
number of imputations, e.g. to `m = 20`.

``` r

kda_imp <- kda_regression_with_imputation(
  data = missings,
  outcome = "F600",
  predictors = paste0("F800_", 1:14),
  importance_method = "jrw",
  show_progress = FALSE
)
```

The result has the same structure as the result of
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
and the plots look the same. The subtitles additionally report the
number of respondents with missing values, the number of imputations and
the aggregation function:

``` r

kda_imp$plots$ipma_scatterPlot$p
```

![plot of chunk kda-imputation-ipma](fig/kda-kda-imputation-ipma-1.png)

plot of chunk kda-imputation-ipma

A few things differ from
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md):

- **Coefficients:** The coefficients of the models of all imputed
  datasets are pooled with Rubin’s rules
  ([`parameters::pool_parameters()`](https://easystats.github.io/parameters/reference/pool_parameters.html)).
  The pooled confidence intervals and p-values account for the
  additional uncertainty due to the imputation. The pooled coefficients
  are in `kda_imp$model$parameters` and in the forest plot. The R^2 in
  its subtitle is aggregated across the imputed datasets (by default the
  median, `kda_imp$model$r2_aggregated`).
- **Diagnostics:** `plots$diagnostics_correlation` shows the
  correlations of the original (not imputed) data, with pairwise
  deletion of missing values. There is no `plots$diagnostics_model`, as
  checking the assumptions of 100 models is not meaningful.
- **Further outputs:** `kda_imp$imputation_objects` contains the
  imputation (`imp`, the result of
  [`mice::mice()`](https://amices.org/mice/reference/mice.html)), all
  completed datasets (`cpl`) and the results per imputed dataset
  (`res_grid`).

``` r

kda_imp$plots$model_forestPlot$p
```

![plot of chunk
kda-imputation-forest](fig/kda-kda-imputation-forest-1.png)

plot of chunk kda-imputation-forest

### Checking the imputation

Two plots are specific to
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md).
They show the distribution of the importance and the performance of each
predictor across the imputed datasets: a histogram in the background,
and the median (point) with the range of the middle 66% (thick line) and
95% (thin line) of the values at the bottom.

The imputation worked well if these distributions are narrow, i.e. if
the results hardly depend on the imputation. Wide distributions indicate
that the results of a predictor are not stable across the imputed
datasets and should be interpreted with caution. In our example, the
distributions are very narrow:

``` r

kda_imp$plots$diagnostics_importance$p
```

![plot of chunk
kda-imputation-diagnostics-importance](fig/kda-kda-imputation-diagnostics-importance-1.png)

plot of chunk kda-imputation-diagnostics-importance

``` r

kda_imp$plots$diagnostics_performance$p
```

![plot of chunk
kda-imputation-diagnostics-performance](fig/kda-kda-imputation-diagnostics-performance-1.png)

plot of chunk kda-imputation-diagnostics-performance

## 4. Reporting

### Saving plots

All plots are ggplot2 objects.
[`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md)
saves them as JPEG files, with the width and height in centimetres.
[`ya_choose_file_path()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_choose_file_path.md)
opens a dialog to choose the folder, and you only provide the file name:

``` r

ya_save_plot(
  plot = kda$plots$ipma_scatterPlot$p,
  file_path = ya_choose_file_path("ipma_plot.jpeg"),
  width = 30,
  height = 20
)
```

To save all plots of a KDA at once, pass the whole list `kda$plots` and
the path to a folder instead of a file. Each plot is saved as a separate
file, named by its name in the list (e.g. `ipma_scatterPlot.jpeg`). The
folder is created if it does not exist. This is what the interactive
workflow does:

``` r

ya_save_plot(
  plot = kda$plots,
  file_path = ya_choose_file_path("kda_plots"),
  width = 30,
  height = 20
)
```

As the plots are ggplot2 objects, they can be customized with ggplot2
functions before saving. For example, a minimal version of the IPMA plot
without axis labels and grid lines:

``` r

my_ipma_plot <- kda$plots$ipma_scatterPlot$p +
  ggplot2::theme_bw() +
  ggplot2::theme(
    legend.position = "bottom",
    panel.grid.major = ggplot2::element_blank(),
    panel.grid.minor = ggplot2::element_blank(),
    axis.ticks = ggplot2::element_blank(),
    axis.text = ggplot2::element_blank(),
    axis.title = ggplot2::element_blank()
  )
my_ipma_plot
```

![plot of chunk ipma-custom](fig/kda-ipma-custom-1.png)

plot of chunk ipma-custom

### IPMA chart in PowerPoint

For client reports, the IPMA plot is charted natively in PowerPoint, so
that it matches the design of the report and can be edited there.
YouAnalyser provides a PowerPoint template with a pre-formatted IPMA
chart and an Excel file with the data in the right structure.

First, save the data of the IPMA plot (`kda$plots$ipma_scatterPlot$d`)
in the Excel template with
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md):

``` r

kda_save_data_for_chart(
  ipma_scatterPlot_data = kda$plots$ipma_scatterPlot$d,
  file_path = ya_choose_file_path("ipma_data.xlsx")
)
```

The Excel file looks like this:

![Screenshot of ipma_data.xlsx (right-click \> “Open image in new tab”
to zoom in)](fig/kda_ipma_data_screenshot.png)

Screenshot of `ipma_data.xlsx` (right-click \> “Open image in new tab”
to zoom in)

Then, copy the PowerPoint template to the desired location with
[`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md):

``` r

kda_copy_pptx_template(file_path = ya_choose_file_path("ipma_chart.pptx"))
```

The interactive workflow runs both steps with `preparePPTX = TRUE` and
saves the files in `03_output/data/` and `03_output/reports/`. To fill
the chart:

1.  Open the Excel file (`ipma_data.xlsx`).
2.  Select the data in the grey box (**A5:D18** in this example, one row
    per predictor) and copy it (Ctrl + C).
3.  Open the PowerPoint file (`ipma_chart.pptx`).
4.  Right-click on the IPMA chart and select “Edit Data” \> “Edit Data
    in Excel”. This opens the window “Chart in Microsoft PowerPoint”,
    which looks like Excel.
5.  In this window, select cell **A5**, right-click and paste the values
    only (Ctrl + Shift + V). The chart is updated automatically. Close
    the window.
6.  Update the visible range of the chart and the cross that defines the
    quadrants. Arrange the PowerPoint and the Excel window side by side:
    - Double-click on the horizontal axis of the chart. The pane “Format
      Axis” opens on the right (see screenshot below). Copy the value of
      cell **L10** in Excel (X-Achsenminimum) to “Bounds: Minimum”,
      **L9** (X-Achsenmaximum) to “Bounds: Maximum” and **L8**
      (X-Achsenwert) to “Vertical axis crosses: Axis value”.
    - Double-click on the vertical axis of the chart. Copy the value of
      cell **M10** (Y-Achsenminimum) to “Bounds: Minimum”, **M9**
      (Y-Achsenmaximum) to “Bounds: Maximum” and **M8** (Y-Achsenwert)
      to “Horizontal axis crosses: Axis value”.
7.  Update the legend on the right of the chart with the numbers and
    labels of the predictors, summarized in the Excel file in
    **O5:V35**.

![The pane “Format Axis” in PowerPoint, opened by double-clicking on the
horizontal axis of the chart.](fig/kda_format_axis_pane_screenshot.png)

The pane “Format Axis” in PowerPoint, opened by double-clicking on the
horizontal axis of the chart.

## 5. Further topics

### Binary outcomes

If the outcome has exactly two values (coded 0 and 1),
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
automatically fits a logistic regression model instead of a linear one.
`bkw_bin_outcome` contains a binary version of the outcome:

``` r

datawizard::data_tabulate(bkw_bin_outcome, "F600")
#> Wie attraktiv finden Sie die BKW als Arbeitgeberin? (F600) <numeric>
#> # total N=1104 valid N=1104
#> 
#> Value |   N | Raw % | Valid % | Cumulative %
#> ------+-----+-------+---------+-------------
#> 0     | 218 | 19.75 |   19.75 |        19.75
#> 1     | 886 | 80.25 |   80.25 |       100.00
#> <NA>  |   0 |  0.00 |    <NA> |         <NA>
```

The KDA is run exactly as before:

``` r

kda_bin <- kda_regression(
  data = bkw_bin_outcome,
  outcome = "F600",
  predictors = paste0("F800_", 1:14),
  importance_method = "jrw",
  diagnostics = TRUE
)
```

The results are interpreted in the same way, with a few differences:

- **R^2:** Logistic regression models have no R^2 in the usual sense.
  All plots and importance measures use **Tjur’s R^2** (Tjur, 2009)
  instead: the difference between the mean predicted probabilities of
  the respondents with outcome 1 and those with outcome 0. It ranges
  from 0 to 1 and is interpreted like the usual R^2. The importances of
  both dominance analysis and Johnson’s relative weights sum to Tjur’s
  R^2.
- **Forest plot:** The coefficients are *log-odds*. A positive value
  means that higher values of the predictor go along with a higher
  probability of the outcome 1, a negative value with a lower
  probability. The further away from 0, the stronger the relationship.
- **Model diagnostics:**
  [`performance::check_model()`](https://easystats.github.io/performance/reference/check_model.html)
  shows the checks that are relevant for logistic regression models
  (e.g. binned residuals instead of the normality of the residuals).
- **Runtime:** Logistic regression models take longer to fit, which
  matters especially for the dominance analysis.

``` r

kda_bin$plots$ipma_scatterPlot$p
```

![plot of chunk kda-binary-ipma](fig/kda-kda-binary-ipma-1.png)

plot of chunk kda-binary-ipma

Log-odds are hard to interpret.
[`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md)
(see “The building blocks of a KDA” below) can show *odds ratios*
instead:

``` r

kda_forestPlot(
  model = kda_bin$model$model,
  model_parameters_args = list(exponentiate = TRUE)
)$p
```

![plot of chunk
kda-binary-odds-ratios](fig/kda-kda-binary-odds-ratios-1.png)

plot of chunk kda-binary-odds-ratios

An odds ratio above 1 means that higher values of the predictor go along
with higher odds of the outcome 1, an odds ratio below 1 with lower
odds, and an odds ratio of exactly 1 means no relationship. For example,
an odds ratio of 1.5 means that the odds of the outcome 1 increase by
50% per scale point of the predictor, an odds ratio of 0.7 that they
decrease by 30%.

### Choosing the importance method

[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
and
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
offer three importance methods (`importance_method`):

| Method | Function | Description |
|----|----|----|
| `"domir"` | [`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md) | **Dominance analysis**, also known as *relative importance*, *LMG* or *Shapley value decomposition*. Decomposes R^2 exactly by fitting the model for every subset of the predictors. The reference method, but slow for many predictors: the number of submodels doubles with each additional predictor. |
| `"jrw"` | [`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md) | **Johnson’s relative weights**. Approximates the dominance analysis in a single step and is therefore fast, also for many predictors. The results are usually very close to the dominance analysis. |
| `"sumOfCoefficients"` | [`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md) | **Absolute standardized coefficients**, as a share of their sum. Simple and fast, but does not account for the correlations between the predictors, and an importance of a negative coefficient counts as much as a positive one. Only included for legacy reasons; not recommended. |

The default `"auto"` uses the dominance analysis for up to 15 predictors
(32,767 submodels) and Johnson’s relative weights for more. Set
`importance_method = "jrw"` to save time with many predictors, binary
outcomes or multiple imputation (where the importance is computed for
every imputed dataset). The appendix explains both methods in more
detail.

### Model diagnostics

The model diagnostics of `kda_regression(diagnostics = TRUE)` are
computed with
[`performance::check_model()`](https://easystats.github.io/performance/reference/check_model.html).
You can also run it on the fitted model directly, which gives access to
the results of the individual checks, e.g. the outliers:

``` r

diagnostics <- performance::check_model(kda$model$model)
diagnostics$OUTLIERS
#> OK: No outliers detected.
#> - Based on the following method and threshold: cook (1).
#> - For variable: (Whole model)
```

See
[`?performance::check_model`](https://easystats.github.io/performance/reference/check_model.html)
and the documentation of the performance package for the interpretation
of the plots and what to do if assumptions are violated: [Checking model
assumptions - linear
models](https://easystats.github.io/performance/articles/check_model.html#linear-models-are-all-assumptions-for-linear-models-met).

### The building blocks of a KDA

[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
combines several functions, which can also be used individually. This is
useful if you need only one step, want to compare methods, or want to
analyse a model that you fitted yourself. All functions take a fitted
model on haven-labelled data:

| Step | Function | Output |
|----|----|----|
| Importance | [`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md), [`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md), [`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md) | importance object |
| Performance | [`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md) | performance object |
| IPMA | [`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md) | IPMA object (combines an importance and a performance object) |
| Plots | [`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md), [`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md), [`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md), [`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md) | list with the plot data `d` and the ggplot2 object `p` |

We fit a linear model of `F600` on the first eight predictors ourselves:

``` r

m <- stats::lm(F600 ~ ., data = bkw_processed |> select(F600, F800_1:F800_8))
```

**Importance.** Each importance function returns a table `out` with the
columns `Importance_Raw` (the contribution to R^2, or the absolute
coefficient for
[`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md)),
`Importance_Ratio` (the share, summing to 1), `Importance_Percent` and
`Importance_Rank`. With eight predictors (255 submodels), the dominance
analysis is fast, so we can compare the three methods:

``` r

imp_domir <- kda_importance_domir(m)
imp_jrw <- kda_importance_jrw(m)
imp_coef <- kda_importance_sumOfCoefficients(m)

imp_domir$out |>
  select(predictor, domir = Importance_Percent) |>
  left_join(
    imp_jrw$out |> select(predictor, jrw = Importance_Percent),
    by = "predictor"
  ) |>
  left_join(
    imp_coef$out |> select(predictor, sumOfCoefficients = Importance_Percent),
    by = "predictor"
  )
#> # A tibble: 8 × 4
#>   predictor domir   jrw sumOfCoefficients
#>   <chr>     <dbl> <dbl>             <dbl>
#> 1 F800_1     5.61  5.30              6.16
#> 2 F800_2    14.6  14.5              17.4 
#> 3 F800_3    12.6  13.3              15.5 
#> 4 F800_4    18.0  17.4              19.0 
#> 5 F800_5    14.7  15.1              16.3 
#> 6 F800_6     7.40  7.18              3.12
#> 7 F800_7    12.0  12.2               8.68
#> 8 F800_8    15.2  15.0              13.8
```

Dominance analysis and Johnson’s relative weights agree closely, while
the coefficients give a different picture. Both `Importance_Raw` of the
dominance analysis and of the relative weights sum to the R^2 of the
model:

``` r

sum(imp_domir$out$Importance_Raw)
#> [1] 0.2856222
sum(imp_jrw$out$Importance_Raw)
#> [1] 0.2856222
performance::r2(m)
#> # R2 for Linear Regression
#>        R2: 0.286
#>   adj. R2: 0.280
```

The objects also contain the full output of the underlying packages,
e.g. the conditional dominance statistics of the dominance analysis
(`imp_domir$da$Conditional_Dominance`) or the result of
[`rwa::rwa()`](https://martinctc.github.io/rwa/reference/rwa.html)
(`imp_jrw$jrw`).

**Performance.**
[`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md)
returns the performance (`Performance_Raw` on the original scale,
`Performance_Ratio` rescaled to 0 to 1) in `out`, and descriptive
statistics with confidence intervals in `perf`:

``` r

perf <- kda_performance(m)
perf$out
#> # A tibble: 8 × 5
#>   predictor Performance_Raw Performance_Ratio Performance_Percent
#>   <chr>               <dbl>             <dbl>               <dbl>
#> 1 F800_1               5.07             0.679                67.9
#> 2 F800_2               4.71             0.618                61.8
#> 3 F800_3               4.81             0.635                63.5
#> 4 F800_4               4.62             0.604                60.4
#> 5 F800_5               4.59             0.598                59.8
#> 6 F800_6               4.92             0.653                65.3
#> 7 F800_7               4.73             0.622                62.2
#> 8 F800_8               4.54             0.591                59.1
#> # ℹ 1 more variable: Performance_Rank <int>
```

**IPMA.**
[`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md)
combines an importance and a performance object and assigns the
quadrants. `means` contains the mean importance and performance ratios
that define the quadrants:

``` r

ipma <- kda_ipma(imp_domir, perf)
ipma$means
#> # A tibble: 1 × 2
#>   Importance_Ratio_Mean Performance_Ratio_Mean
#>                   <dbl>                  <dbl>
#> 1                 0.125                  0.625
```

**Plots.** Each plot function takes the model and the corresponding
object. The plot functions have further arguments, e.g. the color of the
bars:

``` r

kda_importance_barPlot(m, imp_domir, color = yougov_colors[["Teal 1"]])$p
```

![plot of chunk
building-blocks-importance-plot](fig/kda-building-blocks-importance-plot-1.png)

plot of chunk building-blocks-importance-plot

``` r

kda_performance_barPlot(m, perf)$p
```

![plot of chunk
building-blocks-performance-plot](fig/kda-building-blocks-performance-plot-1.png)

plot of chunk building-blocks-performance-plot

[`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md)
can e.g. hide the labels (`show_labels = FALSE`), change the size of the
points (`geom_point_size`) or the colors of the quadrants
(`quadrant_colors`):

``` r

kda_ipma_scatterPlot(m, ipma, show_labels = FALSE, geom_point_size = 8)$p
```

![plot of chunk
building-blocks-ipma-plot](fig/kda-building-blocks-ipma-plot-1.png)

plot of chunk building-blocks-ipma-plot

[`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md)
passes `model_parameters_args` to
[`parameters::model_parameters()`](https://easystats.github.io/parameters/reference/model_parameters.html),
e.g. to show standardized coefficients, which are comparable between
predictors on different scales:

``` r

kda_forestPlot(m, model_parameters_args = list(standardize = "refit"))$p
```

![plot of chunk
building-blocks-forest](fig/kda-building-blocks-forest-1.png)

plot of chunk building-blocks-forest

A self-fitted model can also be passed to
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
with the argument `model`, which then runs all steps on it:

``` r

kda_m <- kda_regression(model = m)
kda_m$ipma$out |>
  select(predictor, Importance_Percent, Performance_Percent, recommendation)
#> # A tibble: 8 × 4
#>   predictor Importance_Percent Performance_Percent recommendation       
#>   <chr>                  <dbl>               <dbl> <fct>                
#> 1 F800_1                  5.61                67.9 Possible overkill    
#> 2 F800_2                 14.6                 61.8 Concentrate here     
#> 3 F800_3                 12.6                 63.5 Keep up the good work
#> 4 F800_4                 18.0                 60.4 Concentrate here     
#> 5 F800_5                 14.7                 59.8 Concentrate here     
#> 6 F800_6                  7.40                65.3 Possible overkill    
#> 7 F800_7                 12.0                 62.2 Low priority         
#> 8 F800_8                 15.2                 59.1 Concentrate here
```

### KDA for several groups

Often, the same KDA is needed for several groups, e.g. for each country
or each segment. Instead of copying the code for each group, split the
data by group and apply
[`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
to each part with
[`purrr::map()`](https://purrr.tidyverse.org/reference/map.html).

`bkw_synthetic` contains the segment of each respondent in `cluster`:

``` r

datawizard::data_tabulate(bkw_synthetic, "cluster", remove_na = TRUE)
#> Cluster (cluster) <numeric>
#> # total N=1216 valid N=1216
#> 
#> Value |   N | Raw % | Valid % | Cumulative %
#> ------+-----+-------+---------+-------------
#> 1     | 146 | 12.01 |   12.01 |        12.01
#> 2     | 202 | 16.61 |   16.61 |        28.62
#> 3     |  98 |  8.06 |    8.06 |        36.68
#> 4     | 270 | 22.20 |   22.20 |        58.88
#> 5     | 229 | 18.83 |   18.83 |        77.71
#> 6     | 271 | 22.29 |   22.29 |       100.00
```

[`tidyr::nest()`](https://tidyr.tidyverse.org/reference/nest.html)
splits the data into one row per segment. The column `data` contains the
data of the respective segment as a data frame:

``` r

bkw_by_segment <- bkw_synthetic |>
  select(cluster, F600, F800_1:F800_14) |>
  tidyr::nest(.by = cluster) |>
  arrange(cluster)

bkw_by_segment
#> # A tibble: 6 × 2
#>   cluster                                                               data    
#>   <dbl+lbl>                                                             <list>  
#> 1 1 [Cluster 1: Betrieb, Installation & Instandhaltung von Anlagen und… <tibble>
#> 2 2 [Cluster 2: Planung, Projektierung, Engineering, Architektur & Bau… <tibble>
#> 3 3 [Cluster 3: Energie-, Finanz- & Commodity-Handel / Trading & Markt… <tibble>
#> 4 4 [Cluster 4: IT, Software, Daten & digitale Lösungen]                <tibble>
#> 5 5 [Cluster 5: Support- & Querschnittsfunktionen]                      <tibble>
#> 6 6 [Cluster 6: Early Careers]                                          <tibble>
```

We then define a function that runs the KDA with the desired settings on
one data frame, and apply it to each segment with
[`purrr::map()`](https://purrr.tidyverse.org/reference/map.html). The
results are stored in the new column `kda_result`:

``` r

run_kda <- function(df) {
  kda_regression(
    data = df,
    outcome = "F600",
    predictors = paste0("F800_", 1:14),
    importance_method = "jrw"
  )
}

bkw_kda_by_segment <- bkw_by_segment |>
  mutate(kda_result = purrr::map(data, run_kda))

bkw_kda_by_segment
#> # A tibble: 6 × 3
#>   cluster                                                  data     kda_result  
#>   <dbl+lbl>                                                <list>   <list>      
#> 1 1 [Cluster 1: Betrieb, Installation & Instandhaltung vo… <tibble> <named list>
#> 2 2 [Cluster 2: Planung, Projektierung, Engineering, Arch… <tibble> <named list>
#> 3 3 [Cluster 3: Energie-, Finanz- & Commodity-Handel / Tr… <tibble> <named list>
#> 4 4 [Cluster 4: IT, Software, Daten & digitale Lösungen]   <tibble> <named list>
#> 5 5 [Cluster 5: Support- & Querschnittsfunktionen]         <tibble> <named list>
#> 6 6 [Cluster 6: Early Careers]                             <tibble> <named list>
```

The results of a single segment can be extracted with
[`filter()`](https://dplyr.tidyverse.org/reference/filter.html) and
[`purrr::pluck()`](https://purrr.tidyverse.org/reference/pluck.html),
e.g. the IPMA plot of segment 6:

``` r

bkw_kda_by_segment |>
  filter(cluster == 6) |>
  purrr::pluck("kda_result", 1, "plots", "ipma_scatterPlot", "p")
```

![plot of chunk groups-extract](fig/kda-groups-extract-1.png)

plot of chunk groups-extract

To save the IPMA plots of all segments, there are two options.

**Option 1: a named list of plots.** Extract the IPMA plot of each
segment with
[`purrr::map()`](https://purrr.tidyverse.org/reference/map.html), name
the list with
[`purrr::set_names()`](https://rlang.r-lib.org/reference/set_names.html)
and save it with a single call to
[`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md).
Each plot is saved as a separate file, named by its name in the list
(e.g. `segment_6_ipma_scatterPlot.jpeg`):

``` r

my_output_folder <- tcltk::tk_choose.dir() # Or a path, e.g. "C:/Users/abc/Documents"

ipma_plots <- bkw_kda_by_segment$kda_result |>
  purrr::map(\(kda_result) kda_result$plots$ipma_scatterPlot$p) |>
  purrr::set_names(
    paste0("segment_", as.integer(bkw_kda_by_segment$cluster), "_ipma_scatterPlot")
  )

ya_save_plot(
  plot = ipma_plots,
  file_path = my_output_folder,
  width = 30,
  height = 20
)
```

**Option 2: a loop with
[`purrr::walk2()`](https://purrr.tidyverse.org/reference/map2.html).**
For more control, e.g. different file names or sizes per plot, iterate
over the segments and save each plot with a separate call to
[`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md):

``` r

purrr::walk2(
  .x = bkw_kda_by_segment$kda_result,
  .y = bkw_kda_by_segment$cluster,
  .f = \(kda_result, cluster) {
    ya_save_plot(
      plot = kda_result$plots$ipma_scatterPlot$p,
      file_path = file.path(
        my_output_folder,
        paste0("segment_", as.integer(cluster), "_ipma_scatterPlot.jpeg")
      ),
      width = 30,
      height = 20,
      verbose = FALSE
    )
  }
)
```

The same approach works for the PowerPoint export
([`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md))
and for
[`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md).

**Sample size.** Only interpret the results of a group if it is large
enough. With too few respondents, the results are unstable and do not
generalize. There is no fixed rule, as the required sample size depends
e.g. on the number of predictors and the strength of the relationships.
A common rule of thumb is at least 10 to 15 respondents per predictor,
i.e. 140 to 210 respondents per group for 14 predictors. In our example,
segment 3 has only 98 respondents: its results should be interpreted
with great caution, or the KDA should be run with fewer predictors for
this segment.

## Appendix: Importance methods in detail

This appendix is intended for interested readers and as a reference if
clients ask about the methods. Further resources:

- The vignette of the domir package:
  [`vignette("domir_basics", package = "domir")`](https://jluchman.github.io/domir/articles/domir_basics.html)
- Grömping (2007) for dominance analysis and related methods,
  Johnson (2000) for relative weights and Tonidandel & LeBreton (2010)
  for their extension to logistic regression.

### Dominance analysis

#### Practical relevance

In many applied regression settings, particularly with observational
data, the predictors are **correlated**, which makes it unclear how much
each predictor truly contributes to the model. Standard regression
outputs (e.g. standardized coefficients, partial R^2 or t-statistics)
depend on the specific set of predictors included and can change
dramatically under multicollinearity. As a result, they often provide
**unstable or misleading assessments of predictor importance**.

Dominance analysis (Budescu, 1993; Azen & Budescu, 2003) addresses this
problem by evaluating predictor importance **across all possible
regression models**, rather than conditioning on a single model
specification. By averaging each predictor’s contribution to the
explained variance across all relevant contexts, dominance analysis
provides an importance measure that reflects **both unique and shared
effects** among correlated predictors. This makes it especially useful
when the goal is to **interpret relative contributions** rather than to
select a parsimonious prediction model.

In practice, dominance analysis is often viewed as the **reference
method** for relative importance, against which more computationally
efficient approaches are compared.

#### Methodology

Dominance analysis defines the importance of a predictor as its
**average marginal contribution to R^2** across all subset models in
which it appears.

Formally, for each predictor X_j:

1.  All possible subsets of the remaining predictors are considered.
2.  For each subset S, the increase in explained variance, \Delta R^2 =
    R^2(S \cup \\X_j\\) - R^2(S) is computed.
3.  These incremental contributions are **averaged**, first within each
    subset size and then across subset sizes, yielding a non-negative
    importance value for X_j (the *general dominance*).

The resulting general dominance statistics **sum exactly to the R^2 of
the full model** and can be expressed as percentages of the explained
variance. Dominance analysis is closely related to the **LMG / Shapley
value decomposition** of R^2 (Grömping, 2007), which allocates the
shared variance in a fair and order-independent way. Its main drawback
is the computational effort, as the number of subset models grows
exponentially with the number of predictors (2^p - 1 for p predictors).
For logistic regression models,
[`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md)
decomposes Tjur’s R^2.

### Johnson’s relative weights

#### Practical relevance

Relative weights analysis (Johnson, 2000) was developed to solve the
**same problem as dominance analysis**, i.e. how to allocate the
explained variance among **correlated predictors**, but in a way that is
**computationally feasible for larger models**. In real data, predictors
frequently measure overlapping constructs, and treating them as if they
compete for variance (as regression coefficients do) can exaggerate
differences or produce suppressor effects that are difficult to
interpret.

Johnson’s relative weights redistribute the explained variance so that
predictors which are conceptually similar and similarly related to the
outcome receive **similar importance estimates**, even when they are
strongly correlated. This aligns well with how researchers and clients
typically think about importance (“Which aspects matter most overall?”).

Relative weights are therefore particularly useful when

- the predictors are moderately to highly correlated,
- the focus is on **explaining variance**, not on selecting variables,
  and
- clear, stable importance estimates are needed for communication or
  reporting.

#### Methodology

Johnson’s relative weights estimate each predictor’s contribution to R^2
by combining orthogonalization with a reallocation of variance, in four
steps:

1.  **Orthogonalization of the predictors:** The correlated predictors
    are transformed into a set of **uncorrelated variables**, based on
    the eigenvalue decomposition of the correlation matrix of the
    predictors. The uncorrelated variables are as similar as possible to
    the original predictors.
2.  **Regression on the uncorrelated variables:** The outcome is
    regressed on the uncorrelated variables. As they are uncorrelated,
    each squared standardized coefficient is the part of R^2
    attributable to the respective variable.
3.  **Mapping the variance back to the original predictors:** Each
    uncorrelated variable is a linear combination of the original
    predictors. The variance it explains is **divided among the original
    predictors** according to their squared relationship with it.
4.  **Relative weights:** The relative weight of a predictor is the sum
    of its contributions across all uncorrelated variables. The relative
    weights are **non-negative and sum exactly to R^2**, and are
    typically reported as percentages of the explained variance.

Johnson (2000) showed that the relative weights closely approximate the
results of dominance analysis, while requiring far less computation.

For logistic regression models, the extension of Tonidandel & LeBreton
(2010) is used. It decomposes a pseudo-R^2 (the squared correlation
between the predicted probabilities and the outcome). To report the same
R^2 as everywhere else in the KDA,
[`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md)
rescales the weights so that they sum to Tjur’s R^2. The shares of the
predictors (`Importance_Ratio`) are not affected by this.

### Summary

Both dominance analysis and Johnson’s relative weights solve the problem
of interpreting correlated predictors: dominance analysis exactly, by
averaging the contributions across all subset models, Johnson’s relative
weights approximately, but much faster, and with very similar results in
practice.

## References

Azen, R., & Budescu, D. V. (2003). The dominance analysis approach for
comparing predictors in multiple regression. *Psychological Methods,
8*(2), 129-148. <https://doi.org/10.1037/1082-989X.8.2.129>

Budescu, D. V. (1993). Dominance analysis: A new approach to the problem
of relative importance of predictors in multiple regression.
*Psychological Bulletin, 114*(3), 542-551.
<https://doi.org/10.1037/0033-2909.114.3.542>

Grömping, U. (2007). Estimators of relative importance in linear
regression based on variance decomposition. *The American Statistician,
61*(2), 139-147. <https://doi.org/10.1198/000313007X188252>

Johnson, J. W. (2000). A heuristic method for estimating the relative
weight of predictor variables in multiple regression. *Multivariate
Behavioral Research, 35*(1), 1-19.
<https://doi.org/10.1207/S15327906MBR3501_1>

Martilla, J. A., & James, J. C. (1977). Importance-performance analysis.
*Journal of Marketing, 41*(1), 77-79.
<https://doi.org/10.1177/002224297704100112>

Ringle, C. M., & Sarstedt, M. (2016). Gain more insight from your
PLS-SEM results: The importance-performance map analysis. *Industrial
Management & Data Systems, 116*(9), 1865-1886.
<https://doi.org/10.1108/IMDS-10-2015-0449>

Rubin, D. B. (1987). *Multiple imputation for nonresponse in surveys*.
Wiley. <https://doi.org/10.1002/9780470316696>

Tjur, T. (2009). Coefficients of determination in logistic regression
models - A new proposal: The coefficient of discrimination. *The
American Statistician, 63*(4), 366-372.
<https://doi.org/10.1198/tast.2009.08210>

Tonidandel, S., & LeBreton, J. M. (2010). Determining the relative
importance of predictors in logistic regression: An extension of
relative weight analysis. *Organizational Research Methods, 13*(4),
767-781. <https://doi.org/10.1177/1094428109341993>

van Buuren, S., & Groothuis-Oudshoorn, K. (2011). mice: Multivariate
imputation by chained equations in R. *Journal of Statistical Software,
45*(3), 1-67. <https://doi.org/10.18637/jss.v045.i03>

# YouAnalyser

The goal of YouAnalyser is to provide Analytics Partners of YouGov DACH
with a convenient and standardized way to perform core analyses on
survey data. The package includes functions for data processing,
exploratory data analysis (EDA), Key Driver Analysis (KDA), Price
Sensitivity Meter analysis (PSM), and segmentation (cluster analysis,
SEG), all designed to work seamlessly with survey data in the
[`haven::labelled()`](https://haven.tidyverse.org/reference/labelled.html)
format. By using YouAnalyser, you can save time and ensure consistency
in your analyses across different projects.

## Installation and Setup

You can install the development version of YouAnalyser from
[GitHub](https://github.com/EGuizarRosales/YouAnalyser) with:

``` r

# install.packages("remotes")
remotes::install_github(
  "EGuizarRosales/YouAnalyser",
  dependencies = TRUE,
  build_vignettes = TRUE
)
```

`dependencies = TRUE` also installs the suggested packages that the
vignettes need, and `build_vignettes = TRUE` makes the vignettes
available offline. Building the vignettes takes a few minutes; if you do
not need them locally, set `build_vignettes = FALSE` and read them on
the [website](https://eguizarrosales.github.io/YouAnalyser/) instead.

Then, in your scripts, use:

``` r

library(YouAnalyser)
library(haven)
```

## Documentation

- **Website:** <https://eguizarrosales.github.io/YouAnalyser/>, with all
  vignettes (“Articles”) and the documentation of all functions.
- **Function reference:**
  <https://eguizarrosales.github.io/YouAnalyser/reference/index.html>,
  or `?function_name` in the R console
  (e.g. [`?eda_summary`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md)).
- **Vignettes:** step-by-step guides for each topic below (linked in
  each section). If you installed the package with
  `build_vignettes = TRUE`, browse them with
  `browseVignettes("YouAnalyser")`.

## 1. Data Processing and Utilities (DP, YA)

All data processing functions start with the prefix `dp_`. They inspect
labelled data and bring data that is not yet in the
[`haven::labelled()`](https://haven.tidyverse.org/reference/labelled.html)
format into it. The convenience functions start with the prefix `ya_`.
For a detailed walkthrough, please refer to the [data processing
vignette](https://eguizarrosales.github.io/YouAnalyser/articles/dp.html)
([`vignette("dp", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/dp.md)).

- [`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md):
  Inspect the variable and value labels of a labelled data frame.
- [`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md):
  Recode user-defined missing values (e.g. 977 = “keine Angabe”) to `NA`
  and remove their value labels.
- [`dp_copy_codebook_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_copy_codebook_template.md)
  and
  [`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md):
  Convert an unlabelled data frame to a labelled one using a codebook.
- [`dp_label_automatically()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_label_automatically.md):
  Label a data frame automatically based on its values (use with
  caution).
- [`ya_setup_folder_structure()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_setup_folder_structure.md):
  Create a standardized project folder, optionally with a template
  script for a KDA (`template = "kda"`) or a segmentation
  (`template = "seg"`).
- [`ya_choose_file()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_choose_file.md)
  and
  [`ya_choose_file_path()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_choose_file_path.md):
  Choose a file, or define a new file path, interactively.
- [`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md):
  Save a plot, or a named list of plots, to JPEG.

## 2. Exploratory Data Analysis (EDA)

All EDA functions start with the prefix `eda_`. They describe, test and
visualize survey variables, overall or by group (e.g. by cluster). For a
detailed walkthrough, please refer to the [EDA
vignette](https://eguizarrosales.github.io/YouAnalyser/articles/eda.html)
([`vignette("eda", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/eda.md)).

- [`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md):
  Summarize variables with descriptive statistics and missing values, in
  the console or the browser.
- [`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md):
  Calculate and visualize the correlations between variables.
- [`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md)
  and
  [`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md):
  Describe several variables, overall or by group, and test the group
  differences.
- [`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md)
  and
  [`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md):
  Plot several variables in one plot, or one variable by group in
  detail.
- [`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md):
  Explore the data interactively in a Shiny gadget.

## 3. Key Driver Analysis (KDA)

All KDA functions start with the prefix `kda_`. They identify the
drivers of an outcome (e.g. overall satisfaction) and combine their
importance and performance in an Importance-Performance Matrix Analysis
(IPMA). For a detailed walkthrough, please refer to the [KDA
vignette](https://eguizarrosales.github.io/YouAnalyser/articles/kda.html)
([`vignette("kda", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/kda.md)).
A template script for a KDA project is created by
[`ya_setup_folder_structure()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_setup_folder_structure.md)
with `template = "kda"`.

- [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md):
  Run the complete KDA (diagnostics, regression model, importance,
  performance, IPMA) with standardized results and plots.
- [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md):
  Run the KDA with multiple imputation of missing values.
- [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md):
  Run the KDA interactively in the console.
- [`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md),
  [`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md)
  and
  [`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md):
  Compute the importance of the drivers (standardized coefficients,
  dominance analysis, Johnson’s relative weights).
- [`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md)
  and
  [`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md):
  Compute the performance of the drivers and the IPMA.
- [`kda_forestPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_forestPlot.md),
  [`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md),
  [`kda_performance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance_barPlot.md)
  and
  [`kda_ipma_scatterPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma_scatterPlot.md):
  Plot the results.
- [`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)
  and
  [`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md):
  Export the results to the Excel and PowerPoint templates.

## 4. Price Sensitivity Meter (PSM)

All PSM functions start with the prefix `psm_`. They perform a Van
Westendorp Price Sensitivity Meter analysis, including the
Newton-Miller-Smith (NMS) extension, and export the results into
standardized reporting templates. For a detailed walkthrough, please
refer to the [PSM
vignette](https://eguizarrosales.github.io/YouAnalyser/articles/psm.html)
([`vignette("psm", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/psm.md)).

- [`psm_analysis()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis.html)
  and
  [`psm_analysis_weighted()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis_weighted.html):
  Run the (unweighted or weighted) Van Westendorp analysis (re-exported
  from the `pricesensitivitymeter` package).
- [`psm_design_for_weighted()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_design_for_weighted.md):
  Build the survey design for
  [`psm_analysis_weighted()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis_weighted.html)
  from a weight variable.
- [`psm_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_plot.md):
  Plot the price sensitivity curves with the price points and the
  acceptable price range, plus reach and revenue plots for the NMS
  extension.
- [`psm_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_save_data_for_chart.md)
  and
  [`psm_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_copy_pptx_template.md):
  Export the results to the Excel and PowerPoint templates.

## 5. Segmentation (SEG)

All segmentation functions start with the prefix `seg_`. They cover a
complete segmentation (cluster analysis) of survey data. For a detailed
walkthrough, including the interpretation of all metrics, please refer
to the [segmentation
vignette](https://eguizarrosales.github.io/YouAnalyser/articles/seg.html)
([`vignette("seg", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/seg.md)).
A template script for a segmentation project is created by
[`ya_setup_folder_structure()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_setup_folder_structure.md)
with `template = "seg"`.

- [`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md):
  Prepare the clustering variables (missing values, rescaling) and
  compute the distance matrix.
- [`seg_clustering_tendency()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_clustering_tendency.md):
  Check whether the data contains meaningful clusters at all.
- [`seg_optimal_clusters()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_optimal_clusters.md):
  Suggest the number of clusters (elbow method, silhouette, gap
  statistic, NbClust).
- [`seg_compare_algorithms()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_compare_algorithms.md):
  Compare clustering algorithms and numbers of clusters.
- [`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md):
  Run the cluster analysis (hierarchical k-means by default, and many
  other algorithms) with standardized results and plots.
- [`seg_validation()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_validation.md)
  and
  [`seg_agreement()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_agreement.md):
  Validate the solutions with internal and external measures, and
  compare the solutions of different algorithms.
- [`seg_plot_centers()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_centers.md):
  Plot the profiles of the clusters.
- [`predict()`](https://rdrr.io/r/stats/predict.html): Assign new
  respondents (e.g. of a new wave) to the clusters.

The clusters can then be described in detail with the `eda_` functions,
most conveniently with the interactive app
[`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md).

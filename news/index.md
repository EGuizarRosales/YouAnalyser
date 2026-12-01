# Changelog

## YouAnalyser 0.9.4

### Data processing (DP)

- Completed the documentation of all `dp_` functions: every function now
  has a description, details, a full description of the returned object,
  links to the related functions and runnable examples on the bundled
  data. The functions are linked as one family (“data processing”).
- The documentation and the examples of
  [`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md)
  show how to handle a code that means “missing” in one variable but is
  a valid answer in another: in `deka_sample`, 14 = “habe kein
  persönliches Einkommen” in `q118`, but 14 = “500.000 bis unter 1 Mio.
  Euro” in `q120`. Recode such a code in a subset of the data frame
  only,
  e.g. `data["q118"] <- dp_recode_missing(data["q118"], missing_values = 14)`.
- Fixed
  [`dp_inspect_codebook()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_inspect_codebook.md):
  passing `variable_label_width` or `value_label_width` failed with
  “formal argument matched by multiple actual arguments”. They are now
  arguments of the function (together with `max_values`), with unchanged
  defaults.
- Fixed
  [`dp_copy_codebook_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_copy_codebook_template.md):
  it now creates the target directory if it does not exist (as
  documented), instead of failing. It now returns `file_path` invisibly.
- [`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md)
  now checks that `codebook` has the required columns and that all its
  variables exist in `data`, and always returns a tibble.
- [`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md):
  - now checks that `data` is a data frame.
  - now also removes the recoded values from the SPSS user-defined
    missing values (attribute `na_values`) of variables read with
    `haven::read_sav(user_na = TRUE)`.
  - The message after recoding no longer suggests code with the name of
    the input data (e.g. `dp_inspect_codebook(dplyr::pick(q118))` when
    called inside
    [`dplyr::mutate()`](https://dplyr.tidyverse.org/reference/mutate.html),
    or the name of the unrecoded input instead of the result).
- New tests of the `dp_` functions.
- Rewrote the data processing vignette
  ([`vignette("dp")`](https://eguizarrosales.github.io/YouAnalyser/articles/dp.md))
  in the style of the EDA, KDA and segmentation vignettes: an
  introduction (labelled data, user-defined missing values, overview of
  the `dp_` functions, example data) and sections on inspecting labelled
  data, user-defined missing values (including codes that are missing in
  only some variables and what to do after recoding), converting
  unlabelled data with a codebook, labelling automatically and a summary
  of the complete workflow. Labels are accessed with sjlabelled, and the
  example of
  [`dp_label_automatically()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_label_automatically.md)
  now uses the correct 1-7 scale.
- The README listed the non-existent function `dp_zap_missings()`
  instead of
  [`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md).

### Key Driver Analysis (KDA)

- Completed the documentation of all `kda_` functions: every function
  now has a description, details on the method (sum of standardized
  coefficients, dominance analysis, Johnson’s relative weights, rescaled
  performance, the IPMA quadrants), a full description of the returned
  objects, references, and runnable examples on the bundled `bkw_` data.
  The functions are linked as one family (“key driver analysis”).
- [`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)
  and
  [`kda_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_copy_pptx_template.md)
  now create the target directory if it does not exist.
- Fixed
  [`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md)
  (and thus
  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
  with `importance_method = "auto"` or `"domir"`) for binary outcomes:
  the dominance analysis of logistic regression models failed, because
  [`performance::r2()`](https://easystats.github.io/performance/reference/r2.html)
  returns Tjur’s R² under another name. Logistic models are now
  decomposed on Tjur’s R².
- Fixed
  [`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md):
  `standardize = TRUE` was not recognized by
  [`parameters::model_parameters()`](https://easystats.github.io/parameters/reference/model_parameters.html),
  so the importance was based on unstandardized coefficients. `TRUE` now
  refits the model on standardized data (`standardize = "refit"`); a
  string is passed on as is.
- Fixed
  [`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md)
  for
  [`kda_importance_sumOfCoefficients()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_sumOfCoefficients.md):
  the subtitle reported the sum of the coefficients as “Total R²”. It
  now reports the R² of the model.
- Fixed
  [`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md)
  for predictors without an underscore in their name (e.g. `age`), which
  failed.
- Fixed
  [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md):
  - Supplying `model` failed, as the formula of the model was not
    extracted correctly.
  - Dominance analysis passed the unused argument `.prg` to
    [`lm()`](https://rdrr.io/r/stats/lm.html)/[`glm()`](https://rdrr.io/r/stats/glm.html),
    which produced a warning for every submodel and imputed dataset.
- Renamed the element `plots$diagnostics_corelation` of
  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
  to `plots$diagnostics_correlation` (as already used in the KDA
  vignette).
  [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md)
  accordingly saves the plot as `diagnostics_correlation.jpeg`. The
  corresponding figures of the KDA vignette and the README were renamed
  accordingly.
- Fixed the typo “Perdictor” in the titles of the imputation diagnostic
  plots of
  [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md).
- [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md)
  now handles missing data. Instead of stopping with an error, it
  reports the missing values per variable and the number of affected
  respondents, and warns (orange) that the workflow assumes that the
  data was inspected thoroughly during the EDA and that missing values,
  also in the outcome, are imputed. Variables with more than 20% missing
  values are flagged in red. The KDA is then run with
  [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
  (100 imputations, predictive mean matching, seed 123, median
  aggregation); the R² check uses the median R² across the imputed
  datasets, the check for significant negative coefficients the pooled
  coefficients. The missing data pattern is additionally saved as
  `missings_pattern.jpeg`.
- [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md)
  no longer fails on logistic regression models (binary outcomes) when
  checking the R²:
  [`performance::r2()`](https://easystats.github.io/performance/reference/r2.html)
  returns Tjur’s R² under another name.
- [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
  now returns the same structure as
  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md):
  - New element `model` with the fitted `models` of all imputed
    datasets, the `parameters` pooled with Rubin’s rules
    ([`parameters::pool_parameters()`](https://easystats.github.io/parameters/reference/pool_parameters.html)),
    the R² per imputed dataset (`r2`) and the aggregated R²
    (`r2_aggregated`, aggregated with
    `imputation_aggregation_function`).
  - New plots `plots$model_forestPlot` (forest plot of the pooled
    coefficients) and `plots$diagnostics_correlation` (Pearson
    correlation matrix of the original data).
  - **Breaking change:** `plots$diagnostics_importance` and
    `plots$diagnostics_performance` are now lists with the plot data `d`
    and the ggplot2 object `p`, like all other plots. Use
    e.g. `plots$diagnostics_importance$p` to print the plot.
- [`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md)
  (and thus
  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
  with `importance_method = "jrw"` or `"auto"` with more than 15
  predictors) no longer prints the messages of
  [`rwa::rwa()`](https://martinctc.github.io/rwa/reference/rwa.html)
  (“Parsing `F600` as a non-binary variable.”, “Applying multiple
  regression to calculate relative weights…”).
- [`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md)
  (and thus
  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
  and
  [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)
  with `importance_method = "jrw"` or `"auto"` with more than 15
  predictors) now reports the same R² for logistic regression models
  (binary outcomes) as the rest of the KDA.
  [`rwa::rwa()`](https://martinctc.github.io/rwa/reference/rwa.html)
  decomposes the squared correlation between the predicted probabilities
  and the outcome, whereas the forest plot, the IPMA plot,
  [`kda_importance_domir()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_domir.md)
  and
  [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md)
  report Tjur’s R². `Importance_Raw` is now rescaled to sum to Tjur’s
  R², so the “Total R²” and the bar labels of
  [`kda_importance_barPlot()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_barPlot.md)
  match the other plots. The shares of the predictors
  (`Importance_Ratio`, `Importance_Percent`) and thus the bar lengths
  and the IPMA are unchanged; the original weights of
  [`rwa::rwa()`](https://martinctc.github.io/rwa/reference/rwa.html) are
  still available in `Raw.RelWeight` and `Rescaled.RelWeight`. Linear
  models are not affected.
- [`kda_importance_jrw()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_importance_jrw.md)
  now chooses linear or logistic relative weights based on the model
  ([`lm()`](https://rdrr.io/r/stats/lm.html) or
  `glm(family = binomial())`) instead of letting
  [`rwa::rwa()`](https://martinctc.github.io/rwa/reference/rwa.html)
  guess from the outcome. Previously, a linear model of a binary outcome
  was silently analysed with logistic relative weights.
- [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md)
  now saves all plots with a single call to
  [`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md)
  (see below). The file names are unchanged.
- The KDA template (`inst/templates/kda.R`) and the KDA vignette now
  show how to save all plots of
  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
  at once. The vignette shows two ways to save the IPMA plots of all
  segments: a named list of plots saved with one call to
  [`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md),
  and iterating with
  [`purrr::walk2()`](https://purrr.tidyverse.org/reference/map2.html).
- Restructured and updated the KDA vignette
  ([`vignette("kda")`](https://eguizarrosales.github.io/YouAnalyser/articles/kda.md)),
  from the general to the specific, in the style of the segmentation
  vignette:
  - New introduction to the concepts of a KDA (importance, performance,
    the IPMA quadrants), an overview of the `kda_` functions and of the
    example data.
  - 1.  The interactive workflow: project setup and the complete console
        output of
        [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md)
        for data without and with missing values, and the resulting
        output folder.
  - 2.  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md):
        arguments, the structure of the result and how to read each
        plot.
  - 3.  Missing data with
        [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md).
  - 4.  Reporting: saving plots and charting the IPMA in PowerPoint.
  - 5.  Further topics: binary outcomes, choosing the importance method,
        model diagnostics, the individual functions of a KDA
        (`kda_importance_*()`,
        [`kda_performance()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_performance.md),
        [`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md)
        and the plot functions, including a comparison of the importance
        methods) and KDAs for several groups.
  - The appendix on the importance methods now also covers Johnson’s
    relative weights for logistic regression models (rescaled to Tjur’s
    R²), and all references are collected at the end.
  - All plots are now created when the vignette is pre-computed; the
    manually saved figures (`vignettes/fig/*.jpeg`) were removed. The
    vignette refers to the correct template path (`02_scripts/kda.R`)
    and argument name (`importance_barPlot_args`).
- Fixed
  [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md):
  if the model had statistically significant negative coefficients, the
  workflow stopped with the error “Multiple quantities for
  pluralization” instead of reporting them.
- [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md)
  now asks for confirmation, asks for the file name and opens the
  correlation matrix through small internal helper functions, so that
  the workflow can be run non-interactively in the tests and in the KDA
  vignette. The behaviour is unchanged. New tests of the workflow
  (`withr` was added to the suggested packages).

### Exploratory data analysis (EDA)

- Rewrote the EDA vignette
  ([`vignette("eda")`](https://eguizarrosales.github.io/YouAnalyser/articles/eda.md))
  in the style of the KDA and segmentation vignettes. It starts with an
  introduction (purpose of EDA, overview of the `eda_` functions with
  the questions they answer and when they are most useful, notes on
  labelled data and user-defined missing values, example data) and now
  covers all `eda_` functions in detail with examples on `sm_synthetic`
  and the `bkw_` data:
  [`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md)
  (reading the summary, customizing the statistics),
  [`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md)
  (checking for multicollinearity and redundant items, choosing the
  correlation type),
  [`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md)
  (numeric vs. categorical variables, weights and effective sample size,
  groups),
  [`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md)
  (omnibus tests, effect sizes, the four references of the comparisons,
  parametric vs. nonparametric tests, limitations),
  [`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md)
  (bar charts, significance triangles and letters, boxplots, stacked
  bars, saving),
  [`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md)
  (test types, display options) and
  [`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md)
  (with a screenshot of the app). The section “Going Further” (GGally,
  Positron) was removed.
- [`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md)
  no longer triggers datawizard’s deprecation warnings for the arguments
  `iqr` and `quartiles`. The default of `describe_distribution_args` now
  selects the statistics with the new argument `indices` of
  [`datawizard::describe_distribution()`](https://easystats.github.io/datawizard/reference/describe_distribution.html)
  (same output as before), and datawizard (\>= 1.5.0) is required.
- [`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md)
  no longer triggers dplyr’s deprecation warning “Calling
  [`case_when()`](https://dplyr.tidyverse.org/reference/case-and-replace-when.html)
  with size 1 LHS inputs and size \>1 RHS inputs was deprecated in dplyr
  1.2.0” for bar charts of several variables or groups. The plots are
  unchanged.
- Fixed
  [`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md):
  with `weight`, the caption “Unweighted (ggstatsplot does not support
  weights).” was not shown, as ggstatsplot replaced it with the Bayes
  factor (the default with `results_subtitle = TRUE`). The note is now
  always shown if `weight` is given, instead of the Bayes factor. The
  test results in the subtitle are unchanged.

### Other changes

- Completed the documentation of the `psm_` and `ya_` functions,
  [`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md),
  [`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md),
  the remaining `seg_` functions and the datasets (details, return
  values, runnable examples, links to related functions), and corrected
  the descriptions of `bkw_labels`, `bkw_missings` and `chm_synthetic`.
  [`psm_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_copy_pptx_template.md)
  and
  [`psm_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_save_data_for_chart.md)
  now create the target directory as documented, and
  [`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md)
  invisibly returns its summaries.

- Shortened the README to the package information, the installation and
  setup, and an overview of the topics and functions of the package,
  with links to the vignettes and the function reference on the website.
  The sections on data processing, EDA and KDA now follow the concise
  style of the PSM and segmentation sections; the code examples and
  plots moved out of the README (they are covered in the vignettes). The
  README no longer runs any code, and the figures only used by it were
  removed from `man/figures/`.

- YouAnalyser now loads the namespace of haven when it is loaded.
  Previously, once vctrs was loaded (e.g. by a dplyr-based function) but
  haven was not, arithmetic on haven-labelled data failed,
  e.g. [`lm()`](https://rdrr.io/r/stats/lm.html) or
  [`performance::r2()`](https://easystats.github.io/performance/reference/r2.html)
  on the bundled `bkw_` data stopped with “ - is not permitted”.

- [`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md)
  now also saves a named list of plots,
  e.g. `ya_save_plot(kda$plots, file_path = "my/folder")`. `file_path`
  is then the path to the folder where the plots are saved (created if
  it does not exist), and each plot is saved as `<name>.jpeg`, named by
  its name in the list. The elements of the list can be plots (e.g. the
  `plots` of the segmentation functions) or lists with the plot in
  element `p` (e.g. the `plots` of
  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
  and
  [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md)).
  Elements without a plot are skipped with a warning. The paths of the
  saved files are returned invisibly. Saving a single plot works as
  before. The documentation now has examples.

- Links in the documentation and the vignettes now point to help pages
  and vignettes instead of websites where possible: functions of other
  packages mentioned in the help pages
  (e.g. [`stats::lm()`](https://rdrr.io/r/stats/lm.html),
  [`stats::glm()`](https://rdrr.io/r/stats/glm.html),
  [`performance::check_model()`](https://easystats.github.io/performance/reference/check_model.html),
  [`scales::label_currency()`](https://scales.r-lib.org/reference/label_currency.html))
  and
  [`psm_analysis_weighted()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis_weighted.html)
  are now linked, and the KDA vignette refers to
  [`vignette("domir_basics", package = "domir")`](https://jluchman.github.io/domir/articles/domir_basics.html)
  instead of its CRAN URL. On the website, these links lead to the
  corresponding pages of the package websites.

- The PSM vignette showed the screenshot of the sheet *Reach* instead of
  *Revenue* of `psm_data.xlsx`.

- Removed the figures of the former KDA section of the README from
  `man/figures/` (2.8 MB), which were no longer used.

- Fixed the NOTEs of `R CMD check`:

  - `psych`, which is required by `correlation` for tetrachoric and
    polychoric correlations
    (e.g. `eda_correlation(correlation_type = "tetrachoric")`), is now
    explicitly imported.
  - Functions from `stats`, `utils`, `grDevices` and `tidyselect` are
    now called with their namespace
    (e.g. [`stats::lm()`](https://rdrr.io/r/stats/lm.html)), and the
    column names used with data masking are declared as global
    variables. Models fitted by
    [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md)
    therefore show `stats::lm(...)` / `stats::glm(...)` as call.
  - Wrapped example lines wider than 100 characters in the documentation
    of
    [`dp_convert_to_labelled()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_convert_to_labelled.md),
    [`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md)
    and
    [`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md).

- The vignettes “4. Key Driver Analysis” (`kda`) and “5. Segmentation”
  (`seg`) are now pre-computed, which makes `R CMD check` and the
  installation with `build_vignettes = TRUE` several minutes faster.
  Their content is unchanged for users. The KDA vignette no longer needs
  the cached results of the imputation example
  (`vignettes/kda_res_imp.rds`, 33 MB), and the unused
  `vignettes/kda_dominanceAnalysis.rds` was removed, which makes the
  package about 35 MB smaller.

### For package developers: pre-computed vignettes

These instructions are also in the new `.claude/CLAUDE.md` (excluded
from the package build and the website), so that Claude Code follows
them when it changes the package.

The R code of the `kda` and `seg` vignettes is no longer run when the
package is checked or built. Instead:

- The source of these vignettes is `vignettes/kda.Rmd.orig` and
  `vignettes/seg.Rmd.orig`. **Edit these files, never
  `vignettes/kda.Rmd` or `vignettes/seg.Rmd`**: the latter are generated
  (plain Markdown with the printed output) and are overwritten.

- After editing a `.Rmd.orig` file, **or after changing a function whose
  output is shown in one of these vignettes**, regenerate them from the
  package root (e.g. the YouAnalyser R project):

  ``` r

  source("vignettes/precompile.R")   # both vignettes, takes about 3 minutes
  precompile_vignettes("seg")        # once sourced: a single vignette
  ```

  From the terminal, the environment variable `PRECOMPILE_VIGNETTES`
  selects the vignettes,
  e.g. `PRECOMPILE_VIGNETTES=kda Rscript -e 'source("vignettes/precompile.R")'`.

  The script knits each `.Rmd.orig` into the `.Rmd` in a fresh
  background R session
  ([`callr::r()`](https://callr.r-lib.org/reference/r.html), so the
  package callr must be installed), loads the current development
  version of the package there with
  [`pkgload::load_all()`](https://pkgload.r-lib.org/reference/load_all.html),
  and writes the figures to `vignettes/fig/<vignette>-*.png` (old
  figures of that vignette are deleted first). The printed output is
  always plain text wrapped at 80 characters, without colours and
  hyperlinks. The result therefore does not depend on where the script
  is run from (terminal, RStudio or Positron): previously, running it in
  Positron added hyperlinks with temporary paths to the output, wrapped
  it at the width of the console, and lost plots printed inside
  functions.

- Check the result (e.g. `devtools::build_rmd("vignettes/seg.Rmd")` or
  `devtools::build_vignettes()`), then commit the `.Rmd.orig`, the
  generated `.Rmd` and the changed files in `vignettes/fig/` together.

- `R CMD check` no longer detects errors in the code of these vignettes,
  so run `vignettes/precompile.R` before every release.

- The other vignettes (`dp`, `eda`, `psm`) are fast and still run
  normally. To pre-compute a new long-running vignette, save it as
  `vignettes/<name>.Rmd.orig`, add `fig.path = "fig/<name>-"` to its
  `knitr::opts_chunk$set()`, and add `"<name>"` to the default of
  `precompile_vignettes()`. The `.Rmd.orig` files and `precompile.R` are
  excluded from the package build in `.Rbuildignore`.

### For package developers: tests

- New tests of
  - the KDA functions
    ([`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
    [`kda_regression_with_imputation()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression_with_imputation.md),
    the importance and performance functions,
    [`kda_ipma()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_ipma.md),
    the plots, the export to Excel and PowerPoint and the checks of
    [`kda_interactive_workflow()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_interactive_workflow.md)),
  - the PSM functions,
  - the EDA functions
    ([`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md),
    [`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md),
    [`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md),
    [`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md),
    [`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md),
    [`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md)
    and the helpers of
    [`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md)),
  - the segmentation functions not tested so far
    ([`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md)
    options,
    [`seg_distance()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_distance.md),
    [`seg_clustering_tendency()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_clustering_tendency.md),
    all methods of
    [`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md),
    [`seg_as_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_as_cluster.md),
    the plots,
    [`seg_validation()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_validation.md),
    [`seg_optimal_clusters()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_optimal_clusters.md)
    and the `seg_nbclust_*()` functions,
    [`seg_compare_algorithms()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_compare_algorithms.md)
    and the print methods),
  - [`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md),
    the file choosers and the bundled datasets (structure as
    documented).

  The results are checked against independent calculations,
  e.g. weighted means with
  [`stats::weighted.mean()`](https://rdrr.io/r/stats/weighted.mean.html),
  ANOVA and Kruskal-Wallis tests with `stats`, robust standard errors
  with `sandwich`, general dominance by hand, k-means and PAM with
  `stats` and `cluster`, and the validation measures with
  [`cluster::silhouette()`](https://rdrr.io/pkg/cluster/man/silhouette.html)
  and
  [`fpc::cluster.stats()`](https://rdrr.io/pkg/fpc/man/cluster.stats.html).
  The fast tier covers 86% of the package code (measured with
  `covr::package_coverage()`); the main part not covered is the Shiny
  app of
  [`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md).
- The tests now come in two tiers, described in `tests/README.md`:
  - The **fast tier** runs by default with `devtools::test()` and
    `devtools::check()` and takes about 2 minutes.
  - The **slow tier** (dominance analysis of 14 predictors, imputation
    with the default 100 imputations,
    [`seg_optimal_clusters()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_optimal_clusters.md)
    and
    [`seg_compare_algorithms()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_compare_algorithms.md)
    with their default settings) runs only if the environment variable
    `YA_SLOW_TESTS` is `"true"`,
    e.g. `withr::with_envvar(c(YA_SLOW_TESTS = "true"), devtools::test())`.
    Run it before every release. Slow tests start with
    `skip_if_not_slow()` (`tests/testthat/helper-tiers.R`).
- Objects used by several test files are built once per test run
  (`tests/testthat/helper-fixtures.R`).

## YouAnalyser 0.9.3

- Started a Segmentation (cluster analysis) module:
  - [`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md)
    prepares survey data for cluster analysis: selects the clustering
    variables, handles missing values (listwise deletion, mean/median
    imputation, single `mice` imputation, or keeping them for Gower
    distance), optionally removes respondents above a missing-value
    threshold, rescales the variables (z-standardization or min-max),
    and computes a distance matrix.
  - [`seg_distance()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_distance.md)
    computes distance matrices with a common interface to
    [`factoextra::get_dist()`](https://rpkgs.datanovia.com/factoextra/reference/dist.html)
    and [`cluster::daisy()`](https://rdrr.io/pkg/cluster/man/daisy.html)
    (incl. Gower distance).
  - [`seg_clustering_tendency()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_clustering_tendency.md)
    assesses whether the data contains meaningful clusters by comparing
    the actual data with a uniformly distributed random dataset, using
    the (corrected) Hopkins statistic and VAT plots
    ([`factoextra::get_clust_tendency()`](https://rpkgs.datanovia.com/factoextra/reference/get_clust_tendency.html),
    [`factoextra::fviz_dist()`](https://rpkgs.datanovia.com/factoextra/reference/dist.html)).
  - [`seg_optimal_clusters()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_optimal_clusters.md)
    determines the optimal number of clusters with the elbow method
    (WSS), the average silhouette method, the gap statistic and the
    majority vote of 26 NbClust indices, and summarizes their
    suggestions. The individual methods are also available as
    [`seg_nbclust_wss()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_nbclust_wss.md),
    [`seg_nbclust_silhouette()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_nbclust_silhouette.md),
    [`seg_nbclust_gap()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_nbclust_gap.md)
    and
    [`seg_nbclust_indices()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_nbclust_indices.md).
  - [`seg_compare_algorithms()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_compare_algorithms.md)
    compares clustering algorithms (hierarchical, k-means, PAM, DIANA,
    CLARA) and numbers of clusters with the internal and stability
    validation measures of the `clValid` package, reports the size of
    the smallest cluster of each solution, and plots all measures with
    ggplot2.
  - [`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md)
    runs a cluster analysis with hierarchical k-means (default),
    k-means, PAM, AGNES, DIANA, fuzzy clustering, model-based
    clustering, DBSCAN or HDBSCAN, for one or several numbers of
    clusters. All methods return a standardized solution (cluster
    assignment renumbered by size, membership degrees/probabilities,
    cluster sizes and centers, the prepared and original data) with a
    cluster plot in the space of the principal components, a dendrogram
    (hierarchical methods) and a heatmap. The method families are also
    available as
    [`seg_cluster_partitioning()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_partitioning.md),
    [`seg_cluster_hkmeans()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_hkmeans.md),
    [`seg_cluster_hierarchical()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_hierarchical.md),
    [`seg_cluster_fuzzy()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_fuzzy.md),
    [`seg_cluster_model()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_model.md)
    and
    [`seg_cluster_density()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_density.md).
  - [`seg_dbscan_eps()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_dbscan_eps.md)
    suggests `eps` for DBSCAN from the k-nearest-neighbor distances.
  - [`seg_as_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_as_cluster.md)
    converts an existing segmentation (e.g. from a previous wave) into
    the same format, so that it can be visualized, profiled and
    validated like new solutions.
  - [`seg_plot_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_cluster.md),
    [`seg_plot_dend()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_dend.md)
    and
    [`seg_plot_heatmap()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_heatmap.md)
    (re)create the plots of a solution, passing further arguments to
    [`factoextra::fviz_cluster()`](https://rpkgs.datanovia.com/factoextra/reference/fviz_cluster.html)
    and
    [`factoextra::fviz_dend()`](https://rpkgs.datanovia.com/factoextra/reference/fviz_dend.html).
    The heatmap is built with ggplot2 for a random sample of
    respondents, with dendrograms of the variables and the respondents
    and a cluster color bar; respondents can be grouped by cluster or
    ordered by a hierarchical clustering.
  - [`seg_plot_centers()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_centers.md)
    plots the profiles of the clusters, i.e. the mean of each clustering
    variable per cluster, as profile lines (default), bars per cluster
    or a heatmap, on the prepared (e.g. z-standardized) or the original
    scale, with the total mean as reference, the variables labelled by
    their variable labels and optionally sorted by how much the clusters
    differ. Every solution of
    [`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md),
    its family functions and
    [`seg_as_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_as_cluster.md)
    now includes it as `plots$centers`, customizable with the new
    argument `centers_args`.
  - [`seg_validation()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_validation.md)
    validates one or several cluster solutions (several numbers of
    clusters and/or algorithms) with internal measures (average
    silhouette width, share of negative silhouette widths, Dunn index
    and further statistics of
    [`fpc::cluster.stats()`](https://rdrr.io/pkg/fpc/man/cluster.stats.html))
    and, if a reference grouping is supplied (a vector, a column of the
    original data or an existing segmentation), external measures
    (corrected Rand index, Meila’s variation of information) with cross
    tabulations. It returns silhouette plots
    ([`factoextra::fviz_silhouette()`](https://rpkgs.datanovia.com/factoextra/reference/fviz_silhouette.html))
    and ggplot2 plots of all measures over the number of clusters, and
    reports the best solution per measure.
  - [`seg_plot_silhouette()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_silhouette.md)
    (re)creates the silhouette plot of a solution.
  - [`seg_agreement()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_agreement.md)
    compares the assignments of several cluster solutions computed on
    the same respondents, e.g. different algorithms with the same number
    of clusters. The clusters of each solution are matched to those of a
    reference solution with the Hungarian algorithm
    ([`clue::solve_LSAP()`](https://rdrr.io/pkg/clue/man/solve_LSAP.html)),
    so that cluster numbers are comparable across solutions. It reports
    the pairwise agreement (share of respondents in matched clusters),
    corrected Rand index and variation of information, a heatmap of the
    pairwise agreement, cross tables with the reference, and the matched
    cluster of each respondent in each solution, together with how many
    solutions agree on it. The solutions are also returned with their
    clusters renumbered to match the reference (sizes, centers,
    assignment, memberships and plots), so that their cluster profiles
    can be compared directly. `clue` is suggested.
  - [`predict()`](https://rdrr.io/r/stats/predict.html) assigns new
    respondents (e.g. a new wave) to the clusters of a `seg_cluster`
    solution. The new data is prepared exactly like the original sample:
    missing values are handled with the same strategy (`mice` imputes
    them with a model estimated on the original sample only), and the
    variables are rescaled with the parameters of the original sample.
    Each method uses its own assignment rule: nearest center (k-means,
    hierarchical k-means), nearest medoid (PAM), the linkage of the
    solution (AGNES, DIANA), membership degrees from the `fanny`
    objective (fuzzy), posterior probabilities (`mclust`), and the
    nearest clustered respondent within `eps` or the core distance
    (DBSCAN, HDBSCAN). Alternatives are `rule = "centroid"` and
    `rule = "knn"` (k nearest neighbors). `type = "prob"` returns
    membership probabilities. Distances to the original sample are
    available for all distance measures of
    [`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md),
    with the Gower ranges of the original sample.
  - [`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md)
    now stores the rescaling parameters (`settings$scaling`), the
    imputation values of mean / median imputation and the `mice`
    arguments.
    [`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md)
    solutions keep them (`prep`), together with the renumbering of the
    clusters (`cluster_map`).
  - Added a segmentation template script (`inst/templates/seg.R`),
    available with `ya_setup_folder_structure(template = "seg")`. It
    follows the segmentation vignette in short with the recommended
    settings (mice imputation, hierarchical k-means): data preparation,
    clustering tendency, number of clusters, validation and robustness
    across algorithms, interpretation with cluster profiles and `eda_`
    functions, export of the data with a labelled segment variable, and
    assignment of new respondents.
- The README now installs the package with
  `remotes::install_github(..., dependencies = TRUE, build_vignettes = TRUE)`,
  so that the vignettes are available offline (`pak` does not build
  vignettes), and gives an overview of the PSM and segmentation modules.
- Updated the package description in `DESCRIPTION`: it now lists the PSM
  and segmentation modules.
- Fixed warnings of `R CMD check`:
  - `scales` and `survey`, which were already used, are now declared in
    Imports. `usethis` and `rstudioapi` (used by
    `ya_setup_folder_structure(make_rproj = TRUE)`) are now suggested;
    [`ya_setup_folder_structure()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_setup_folder_structure.md)
    asks to install them if they are missing.
  - Non-ASCII characters in the R code (e.g. “R²” in the KDA plots and
    messages) are now written as Unicode escapes. The output is
    unchanged.
  - Removed the documentation of the argument `dfSummary_args` from
    [`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md),
    which does not have this argument.
- [`ya_setup_folder_structure()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_setup_folder_structure.md)
  no longer creates an R project by default (`make_rproj = FALSE`),
  checks `template` against the available templates before creating any
  folder, and supports the new `"seg"` template.
- The `eda_` functions no longer trigger tidyselect’s deprecation
  warning when `vars` is given as `all_of(...)`.
- Set up unit tests with testthat (edition 3), starting with the
  assignment of new respondents (`tests/testthat/test-seg_predict.R`).
- `fpc` is now imported (for
  [`fpc::cluster.stats()`](https://rdrr.io/pkg/fpc/man/cluster.stats.html)).
- `tidyr`, which was already used, is now declared in Imports.
- YouAnalyser now requires R \>= 4.1.0, as the package code uses the
  native pipe `|>` and the function shorthand `\(x)`.
- `mclust` and `dbscan` are suggested for model-based and density-based
  clustering.
- Added `yougov_palette`, an unnamed vector of YouGov colors for plots
  with groups (e.g. clusters), to be used e.g. instead of the `"jco"`
  palette in factoextra.
- `factoextra`, `cluster`, `NbClust` and `clValid` are now imported.
  `ggplot2`, which was already used, is now declared in Imports.
- Added the vignette “5. Segmentation (Cluster Analysis)”, which walks
  through a complete segmentation (data preparation, clustering
  tendency, number of clusters, hierarchical k-means, internal and
  external validation, interpretation with
  [`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md))
  on `sm_synthetic` and `sim_segments`, and explains all metrics with
  common guidelines and their sources.
- Added `sim_segments`, simulated survey data with three well separated
  segments on 20 rating items (and the true segment membership), to
  illustrate the segmentation functions on data with a clear cluster
  structure.
- Added interactive and scriptable descriptive statistics for several
  variables at once (`R/eda_interactive.R`):
  - [`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md)
    opens a Shiny gadget (viewer pane, browser or dialog) to select a
    dataset of the session, variables (searchable by name and variable
    label, or by a pattern such as a whole item battery), a grouping
    variable and an optional weight, and returns plots, descriptive
    statistics, tests of group differences, a detailed, customizable
    `ggstatsplot` plot of a single variable (in the YouGov colors), a
    codebook and the code to reproduce them. Plots are downloaded as
    JPEG with
    [`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md).
    If the output of
    [`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md)
    is supplied, each cluster solution is available as grouping variable
    (e.g. `cluster_k4`).
  - [`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md)
    computes (optionally weighted) descriptive statistics by group:
    means, standard deviations, standard errors, confidence intervals
    (using Kish’s effective sample size if weighted) and quantiles for
    numeric variables, frequency distributions for categorical
    variables. Variables are treated as numeric if they have at least
    five value labels or distinct values. User-defined missing values
    are set to `NA` first.
  - [`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md)
    tests group differences of numeric variables with (weighted) ANOVA
    or Kruskal-Wallis tests (effect sizes from `effectsize`) and
    compares the groups with linear contrasts of a linear model with
    robust (HC3) standard errors via
    [`modelbased::estimate_contrasts()`](https://easystats.github.io/modelbased/reference/estimate_contrasts.html)
    (on the ranks if nonparametric, Holm-adjusted): each group vs. the
    total including the group (default), vs. the rest of the sample,
    vs. the mean of the group means, or all pairs of groups. Categorical
    variables are tested with chi-square tests (Cramer’s V). The tests
    are explained in detail in
    [`?eda_test`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md).
  - [`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md)
    plots a single variable by group with the results of statistical
    tests
    ([`ggstatsplot::ggbetweenstats()`](https://www.indrapatil.com/ggstatsplot/reference/ggbetweenstats.html)
    / `ggbarstats()`) in the YouAnalyser style, with options to hide the
    violin plot, the data points or the boxplot.
  - [`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md)
    plots several variables in one plot, labelled with their variable
    labels: horizontal or vertical bar charts of the means with or
    without error bars (CI, SE, SD), boxplots, or stacked bar charts of
    the distributions. Significant differences (tests of
    [`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md))
    can be marked: triangles for groups higher / lower than the
    reference (default: the total) or letters of the groups that a group
    significantly exceeds.
- `modelbased`, `effectsize`, `marginaleffects` and `sandwich` are now
  imported (tests of group differences). `shiny`, `bslib`, `DT` (for
  [`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md))
  and `ggstatsplot` (for
  [`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md))
  are suggested.
- Added `sm_synthetic`, a synthetic dataset (based on the 2024 Swissmilk
  “Milch & Umwelt” study) with the 20 nutrition attitude items used for
  the segmentation, the original segment membership
  (`cluster_benchmark`), profiling variables and sociodemographics, for
  use in upcoming segmentation (cluster analysis) functions.

## YouAnalyser 0.9.2

- Added a Price Sensitivity Meter (PSM) module, wrapping the
  `pricesensitivitymeter` package and adding YouGov-specific reporting
  helpers:
  - Re-exported
    [`psm_analysis()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis.html)
    and
    [`psm_analysis_weighted()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis_weighted.html)
    from `pricesensitivitymeter` for the (unweighted and weighted) van
    Westendorp analysis, including the Newton-Miller-Smith (NMS)
    extension.
  - [`psm_design_for_weighted()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_design_for_weighted.md)
    builds an unclustered `survey.design` object from a weight column,
    for use with
    [`psm_analysis_weighted()`](https://max-alletsee.github.io/pricesensitivitymeter/reference/psm_analysis_weighted.html).
  - [`psm_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_plot.md)
    creates the classic van Westendorp price sensitivity plot (with the
    four cumulative distribution curves, indifference and optimal price
    points, and acceptable price range), plus reach and revenue
    optimization plots when the NMS extension was used.
  - [`psm_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_save_data_for_chart.md)
    and
    [`psm_copy_pptx_template()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_copy_pptx_template.md)
    export PSM results into standardized Excel and PowerPoint templates,
    mirroring the existing KDA reporting workflow.
- Added a new vignette,
  [`vignette("psm")`](https://eguizarrosales.github.io/YouAnalyser/articles/psm.md),
  demonstrating the PSM workflow end to end.
- Added `chm_synthetic`, a synthetic dataset (based on the 2025 CH Media
  Oneplus Streaming Markenstudie) with the four basic van Westendorp
  questions and the two NMS purchase-intention questions, for use in
  examples and the PSM vignette.

## YouAnalyser 0.9.1

- Initial submission.
- First version of the package, introducing:
  - Data processing (`dp_*`) functions for preparing and cleaning survey
    data (e.g., labelling, recoding missing values).
  - Exploratory data analysis (`eda_*`) functions for summarizing and
    visualizing survey data.
  - Key Driver Analysis (`kda_*`) functions, including regression-based
    importance metrics, handling of missing data via imputation, and
    standardized Excel/PowerPoint reporting templates.

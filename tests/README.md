# Tests of YouAnalyser

The tests use [testthat](https://testthat.r-lib.org) (3rd edition) and come in
two tiers.

| Tier | Runs | Contains | Duration |
|------|------|----------|----------|
| **Fast** | always (default) | all tests without `skip_if_not_slow()` | about 2 minutes |
| **Slow** | only on request | tests that call `skip_if_not_slow()` | a few extra minutes |

## Fast tier: the default

The fast tier runs whenever the tests run, without any setup:

```r
devtools::test()                                # all tests of the fast tier
devtools::test(filter = "kda")                  # only the files test-kda*.R
devtools::check(vignettes = FALSE, cran = FALSE) # routine check, runs the fast tier
```

The slow tests are reported as skipped:

```
- Slow test (set YA_SLOW_TESTS=true to run it)
```

## Slow tier: on request

The slow tier runs only if the environment variable `YA_SLOW_TESTS` is
`"true"`. Run it before a release, or after changing code that only the slow
tests cover (e.g. dominance analysis with many predictors, multiple imputation
with the default number of imputations).

From R (the variable is set only for this call):

```r
withr::with_envvar(c(YA_SLOW_TESTS = "true"), devtools::test())
withr::with_envvar(c(YA_SLOW_TESTS = "true"), devtools::test(filter = "kda"))
```

From the terminal:

```sh
YA_SLOW_TESTS=true Rscript -e 'devtools::test()'
```

To run the slow tier for the whole session (e.g. in RStudio or Positron),
`Sys.setenv(YA_SLOW_TESTS = "true")`; `Sys.unsetenv("YA_SLOW_TESTS")` switches
it off again.

The slow tier currently contains:

| Test | File | Duration |
|------|------|----------|
| Dominance analysis of all 14 predictors | `test-kda_importance.R` | ~1 min |
| `kda_regression_with_imputation()` with 100 imputations | `test-kda_regression_with_imputation.R` | ~1.5 min |
| `seg_optimal_clusters()` with the default settings | `test-seg_validation.R` | ~10 s |
| `seg_compare_algorithms()` with the default settings | `test-seg_validation.R` | ~5 s |

## Coverage

Which lines of the package the tests run (fast tier; requires the covr
package, not a dependency of YouAnalyser):

```r
cov <- covr::package_coverage()
cov                       # coverage per file
covr::report(cov)         # interactive report in the browser
```

Not covered on purpose: the Shiny app of `eda_explore()`.

## Writing tests

* **Fast by default.** Use small data (a few hundred respondents, 3 to 5
  variables, k = 3 clusters). A test that takes more than a few seconds belongs
  to the slow tier: call `skip_if_not_slow()` in its first line.

  ```r
  test_that("dominance analysis of all 14 predictors (slow)", {
    skip_if_not_slow()
    ...
  })
  ```

* **Shared fixtures.** Objects needed by several files (models, prepared
  segmentation data) are defined in `helper-fixtures.R` and built once per
  test run, e.g. `fixture_kda_lm()` or `fixture_seg_prep_mean()`.
* **Explicit assertions.** Check results against an independent calculation
  (e.g. `stats::weighted.mean()`, `stats::kruskal.test()`, a hand calculation)
  rather than against stored output. No snapshot tests.
* **Plots:** check the class, the data (`p$data`, `ggplot2::layer_data()`) and
  the labels, not the image.
* **No side effects:** write files only to `withr::local_tempdir()`, mock
  interactive functions and the browser (see `test-kda_interactive_workflow.R`
  and `test-eda_summary.R`), and capture or suppress console output.
* **ASCII only**, as in the package code: write non-ASCII characters as
  Unicode escapes; `r2_symbol` holds `"R²"`.

## Files

* `helper-tiers.R`: `skip_if_not_slow()`.
* `helper-fixtures.R`: shared fixtures and constants.
* `setup.R`: opens a null graphics device for the whole run, so that building
  plots does not create `Rplots.pdf`.
* `test-<prefix>_<topic>.R`: tests of the functions with this prefix (`dp`,
  `eda`, `kda`, `psm`, `seg`, `ya`).

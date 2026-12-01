# Exploratory data analysis: Summary of data

Generate a summary table of the data, including variable types, missing
values, and basic statistics. The summary is displayed in the browser
for easy inspection. Use it as a first look at new data: to check the
value ranges, the value labels, unexpected codes (e.g. 99 = "don't
know") and the number of missing values per variable.

## Usage

``` r
eda_summary(
  data,
  variables = NULL,
  console_output = TRUE,
  browser_output = TRUE,
  describe_distribution_args = list(indices = c("dispersion", "range", "quartiles",
    "skewness", "kurtosis"))
)
```

## Arguments

- data:

  A data frame to be inspected.

- variables:

  An optional vector of variable names to include in the inspection. If
  NULL, all variables are included.

- console_output:

  A logical value indicating whether to print descriptive statistics in
  the console. Defaults to TRUE.

- browser_output:

  A logical value indicating whether to display the summary table in the
  browser. Defaults to TRUE.

- describe_distribution_args:

  A list of additional arguments passed to
  [`datawizard::describe_distribution()`](https://easystats.github.io/datawizard/reference/describe_distribution.html).
  The default reports the mean, standard deviation, range, quartiles,
  skewness and kurtosis. Use e.g.
  `list(centrality = "median", indices = c("iqr", "range"))` for the
  median and the interquartile range.

## Value

Called mainly for its side effects (browser and console output).
Invisibly returns a list with the elements:

- `summary`: the data frame summary (class `summarytools`, a data
  frame), which can be shown again with
  [`print()`](https://rdrr.io/r/base/print.html) or
  [`summarytools::view()`](https://rdrr.io/pkg/summarytools/man/view.html).

- `descriptives`: the descriptive statistics (class
  `parameters_distribution`, a data frame), or `NULL` if
  `console_output = FALSE`.

## Details

Two summaries are created:

- **Data frame summary**
  ([`summarytools::dfSummary()`](https://rdrr.io/pkg/summarytools/man/dfSummary.html)):
  one row per variable with its name and variable label, statistics or
  the frequencies of its values (with value labels), a small histogram
  or bar chart, and the number and share of valid and missing values. It
  is shown in the browser (`browser_output = TRUE`) or, if
  `browser_output = FALSE` and `console_output = TRUE`, printed in the
  console.

- **Descriptive statistics**
  ([`datawizard::describe_distribution()`](https://easystats.github.io/datawizard/reference/describe_distribution.html)),
  printed in the console if `console_output = TRUE`: by default the
  mean, standard deviation, range, quartiles, skewness, kurtosis and the
  number of valid and missing values of each numeric variable. Value
  labels are removed first, so labelled variables are treated as
  numeric.

User-defined missing values (e.g. read with
`haven::read_sav(path, user_na = TRUE)`) are shown as values in the data
frame summary and are included in the descriptive statistics. Recode
them to `NA` first (e.g. with
[`dp_recode_missing()`](https://eguizarrosales.github.io/YouAnalyser/reference/dp_recode_missing.md))
to exclude them.

## See also

Other eda:
[`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md),
[`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md),
[`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md),
[`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md),
[`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md),
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md)

## Examples

``` r
# Inspect a subset of variables in the console
eda_summary(
  data = bkw_missings,
  variables = c("F600", "F800_1", "F800_2"),
  console_output = TRUE,
  browser_output = FALSE
)
#> Warning: no DISPLAY variable so Tk is not available
#> Warning: unable to open connection to X11 display ''
#> Warning: unable to open connection to X11 display ''
#> Warning: unable to open connection to X11 display ''
#> 
#> ── Data Frame Summary 
#> Data Frame Summary  
#> data  
#> Dimensions: 1216 x 3  
#> Duplicates: 1038  
#> 
#> ------------------------------------------------------------------------------------------------------------------------------------------------
#> Variable           Label                                     Stats / Values                 Freqs (% of Valid)   Graph       Valid     Missing  
#> ------------------ ----------------------------------------- ------------------------------ -------------------- ----------- --------- ---------
#> F600               Wie attraktiv finden Sie die BKW als      1. [1] 1 - Überhaupt nicht a    44 ( 3.6%)                      1211      5        
#> [haven_labelled,   Arbeitgeberin?                            2. [2] 2                        50 ( 4.1%)                      (99.6%)   (0.4%)   
#> vctrs_vctr,                                                  3. [3] 3                       132 (10.9%)          II                             
#> double]                                                      4. [4] 4                       472 (39.0%)          IIIIIII                        
#>                                                              5. [5] 5                       312 (25.8%)          IIIII                          
#>                                                              6. [6] 6                       117 ( 9.7%)          I                              
#>                                                              7. [7] 7 - Sehr attraktiv       84 ( 6.9%)          I                              
#> 
#> F800_1             Sicherheit und langfristige Stabilität    1. [1] Überhaupt nicht gut      11 ( 0.9%)                      1210      6        
#> [haven_labelled,   des Arbeitgebers                          2. [2] 2                        21 ( 1.7%)                      (99.5%)   (0.5%)   
#> vctrs_vctr,                                                  3. [3] 3                        67 ( 5.5%)          I                              
#> double]                                                      4. [4] 4                       303 (25.0%)          IIIII                          
#>                                                              5. [5] 5                       276 (22.8%)          IIII                           
#>                                                              6. [6] 6                       338 (27.9%)          IIIII                          
#>                                                              7. [7] Sehr gut  7             194 (16.0%)          III                            
#> 
#> F800_2             Karriere- und Entwicklungsmöglichkeiten   1. [1] Überhaupt nicht gut      11 ( 0.9%)                      1204      12       
#> [haven_labelled,                                             2. [2] 2                        34 ( 2.8%)                      (99.0%)   (1.0%)   
#> vctrs_vctr,                                                  3. [3] 3                        70 ( 5.8%)          I                              
#> double]                                                      4. [4] 4                       418 (34.7%)          IIIIII                         
#>                                                              5. [5] 5                       330 (27.4%)          IIIII                          
#>                                                              6. [6] 6                       244 (20.3%)          IIII                           
#>                                                              7. [7] Sehr gut  7              97 ( 8.1%)          I                              
#> ------------------------------------------------------------------------------------------------------------------------------------------------
#> 
#> ── Descriptive Statistics 
#> Variable | Mean |   SD |        Range |  Quartiles | Skewness | Kurtosis |    n | n_Missing
#> -------------------------------------------------------------------------------------------
#> F600     | 4.36 | 1.32 | [1.00, 7.00] | 4.00, 5.00 |    -0.19 |     0.44 | 1211 |         5
#> F800_1   | 5.15 | 1.29 | [1.00, 7.00] | 4.00, 6.00 |    -0.44 |    -0.11 | 1210 |         6
#> F800_2   | 4.78 | 1.21 | [1.00, 7.00] | 4.00, 6.00 |    -0.19 |     0.15 | 1204 |        12

# Median and interquartile range instead of mean and standard deviation
eda_summary(
  data = bkw_missings,
  variables = c("F600", "F800_1", "F800_2"),
  browser_output = FALSE,
  describe_distribution_args = list(centrality = "median", indices = c("iqr", "range"))
)
#> Warning: unable to open connection to X11 display ''
#> Warning: unable to open connection to X11 display ''
#> Warning: unable to open connection to X11 display ''
#> 
#> ── Data Frame Summary 
#> Data Frame Summary  
#> data  
#> Dimensions: 1216 x 3  
#> Duplicates: 1038  
#> 
#> ------------------------------------------------------------------------------------------------------------------------------------------------
#> Variable           Label                                     Stats / Values                 Freqs (% of Valid)   Graph       Valid     Missing  
#> ------------------ ----------------------------------------- ------------------------------ -------------------- ----------- --------- ---------
#> F600               Wie attraktiv finden Sie die BKW als      1. [1] 1 - Überhaupt nicht a    44 ( 3.6%)                      1211      5        
#> [haven_labelled,   Arbeitgeberin?                            2. [2] 2                        50 ( 4.1%)                      (99.6%)   (0.4%)   
#> vctrs_vctr,                                                  3. [3] 3                       132 (10.9%)          II                             
#> double]                                                      4. [4] 4                       472 (39.0%)          IIIIIII                        
#>                                                              5. [5] 5                       312 (25.8%)          IIIII                          
#>                                                              6. [6] 6                       117 ( 9.7%)          I                              
#>                                                              7. [7] 7 - Sehr attraktiv       84 ( 6.9%)          I                              
#> 
#> F800_1             Sicherheit und langfristige Stabilität    1. [1] Überhaupt nicht gut      11 ( 0.9%)                      1210      6        
#> [haven_labelled,   des Arbeitgebers                          2. [2] 2                        21 ( 1.7%)                      (99.5%)   (0.5%)   
#> vctrs_vctr,                                                  3. [3] 3                        67 ( 5.5%)          I                              
#> double]                                                      4. [4] 4                       303 (25.0%)          IIIII                          
#>                                                              5. [5] 5                       276 (22.8%)          IIII                           
#>                                                              6. [6] 6                       338 (27.9%)          IIIII                          
#>                                                              7. [7] Sehr gut  7             194 (16.0%)          III                            
#> 
#> F800_2             Karriere- und Entwicklungsmöglichkeiten   1. [1] Überhaupt nicht gut      11 ( 0.9%)                      1204      12       
#> [haven_labelled,                                             2. [2] 2                        34 ( 2.8%)                      (99.0%)   (1.0%)   
#> vctrs_vctr,                                                  3. [3] 3                        70 ( 5.8%)          I                              
#> double]                                                      4. [4] 4                       418 (34.7%)          IIIIII                         
#>                                                              5. [5] 5                       330 (27.4%)          IIIII                          
#>                                                              6. [6] 6                       244 (20.3%)          IIII                           
#>                                                              7. [7] Sehr gut  7              97 ( 8.1%)          I                              
#> ------------------------------------------------------------------------------------------------------------------------------------------------
#> 
#> ── Descriptive Statistics 
#> Variable | Median | IQR |        Range |    n | n_Missing
#> ---------------------------------------------------------
#> F600     |      4 |   1 | [1.00, 7.00] | 1211 |         5
#> F800_1   |      5 |   2 | [1.00, 7.00] | 1210 |         6
#> F800_2   |      5 |   2 | [1.00, 7.00] | 1204 |        12

if (FALSE) { # interactive()
# Summary of all variables in the browser
eda_summary(bkw_missings)
}
```

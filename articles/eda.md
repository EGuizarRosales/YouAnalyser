# 2. Exploratory Data Analysis (EDA)

``` r

library(YouAnalyser)
library(dplyr)
```

## Introduction

**Exploratory data analysis (EDA)** means getting to know a dataset
before analysing it: *which variables are there, what do their
distributions look like, where are missing values, how are the variables
related, and how do groups of respondents differ?* The term goes back to
Tukey (1977), who argued that looking at the data, mostly with simple
statistics and plots, should come before testing hypotheses and fitting
models.

In survey research, EDA serves two purposes:

- **Checking the data.** Are all values within the range of the scale?
  Are codes such as 99 = “don’t know” set as missing values, or do they
  distort the means? How many respondents did not answer a question? Are
  there variables with almost no variance, or with heavily skewed
  distributions? Errors found here are cheap to fix. Errors found after
  the KDA or the segmentation are not.
- **Describing the data.** Many questions of a study are answered with
  descriptive statistics alone: how much do respondents agree with a
  statement, and do women, older respondents or the members of a segment
  agree more than others? These results are often the core of a report.

EDA is also the first step of the more complex analyses of this package.
A Key Driver Analysis
([`vignette("kda")`](https://eguizarrosales.github.io/YouAnalyser/articles/kda.md))
assumes that the drivers are measured on the same scale, that the
missing values were checked and that the drivers are not too highly
correlated. A segmentation
([`vignette("seg")`](https://eguizarrosales.github.io/YouAnalyser/articles/seg.md))
needs carefully chosen clustering variables and ends with the
description of the segments, which is again EDA.

The EDA functions of YouAnalyser all start with `eda_` and are covered
in the following sections:

| Section | Question | Function | Most useful when |
|----|----|----|----|
| 1\. First overview | What does each variable look like, and where are missing values? | [`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md) | right after importing a new dataset |
| 2\. Correlations | How strongly are the variables related? | [`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md) | before a KDA or a segmentation, to check for redundant variables |
| 3\. Descriptive statistics | What are the means or distributions, overall or per group? | [`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md) | for tables in reports, weighted and by group |
| 4\. Group differences | Do the groups differ significantly? | [`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md) | to find out which groups differ on which variables |
| 5\. Plots of several variables | How do the variables (and groups) compare at a glance? | [`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md) | for charts of whole item batteries in reports |
| 6\. Detailed plot of one variable | What does the distribution of one variable look like in each group? | [`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md) | for a closer look at a single key variable |
| 7\. Interactive exploration | What is interesting in this dataset? | [`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md) | to browse a dataset without writing code |

Sections 1 and 2 are typically used to *check* the data, sections 3 to 6
to *describe* it.
[`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md)
(section 7) combines the functions of sections 3 to 6 in an interactive
app and generates the code to reproduce its results. The documentation
of each function
(e.g. [`?eda_test`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md))
contains further details and references.

**A note on the data:** the EDA functions work best with
*haven-labelled* data, i.e. data with variable labels and value labels
as read from an SPSS file. The variable labels are used in tables and
plots, and the value labels define the categories of categorical
variables. Read SPSS files with `haven::read_sav(path, user_na = TRUE)`,
so that user-defined missing values (e.g. 99 = “don’t know”) are kept as
such.
[`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md),
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md),
[`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md),
[`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md)
and
[`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md)
set them to `NA` before computing any statistic.
[`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md)
and
[`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md)
do not: use them to *find* such codes, and recode them before the
analysis. See
[`vignette("dp")`](https://eguizarrosales.github.io/YouAnalyser/articles/dp.md)
on data processing.

### Example data

We use the following datasets throughout this vignette:

- **`sm_synthetic`**: synthetic data based on a real study about
  nutrition (Swissmilk “Milch & Umwelt” 2024, see
  [`?sm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/sm_synthetic.md)),
  with 1,401 respondents. It contains 20 attitude statements towards
  nutrition (`F50_0_1` to `F50_0_20`, 1 = “Stimme überhaupt nicht zu” to
  10 = “Stimme voll und ganz zu”), the consumption frequency of food
  groups (`F1_0_1` to `F1_0_10`, 1 = “mehrmals täglich” to 10 = “nie”),
  sociodemographics (`gender`, `age_group`, `region`, `education`), a
  survey weight (`weight`) and four nutrition types from the original
  study (`cluster_benchmark`). It is the main dataset of this vignette.
- **`bkw_missings`**: synthetic data based on a real employer branding
  study (see
  [`?bkw_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_synthetic.md)),
  with 1,216 respondents and missing values. The outcome `F600` is the
  attractiveness of the company as an employer (1 = “Überhaupt nicht
  attraktiv” to 7 = “Sehr attraktiv”), the 14 drivers `F800_1` to
  `F800_14` measure how well the company fits various aspects of an
  employer (1 = “Überhaupt nicht gut” to 7 = “Sehr gut”).
- **`bkw_processed`**: the same variables for 1,104 respondents without
  missing values.
- **`bkw_bin`**: like `bkw_processed`, but with all variables
  dichotomized (0/1).

For readability, we select a few statements of `sm_synthetic` on health,
organic food, animal products, price and sustainability:

``` r

items <- paste0("F50_0_", c(7, 8, 9, 13, 16, 20))
sjlabelled::get_label(sm_synthetic[items])
#>                                                                        F50_0_7 
#>                                        "Ich achte auf eine gesunde Ernährung." 
#>                                                                        F50_0_8 
#> "Ich bevorzuge meiner Gesundheit zuliebe biologisch produzierte Lebensmittel." 
#>                                                                        F50_0_9 
#>                  "Tierische Produkte gehören zu einer ausgewogenen Ernährung." 
#>                                                                       F50_0_13 
#>                                   "Ich kaufe wenn immer möglich Bio-Produkte." 
#>                                                                       F50_0_16 
#>                       "Mir ist ein günstiger Preis bei Lebensmitteln wichtig." 
#>                                                                       F50_0_20 
#>                         "Ich interessiere mich für die nachhaltige Ernährung."
```

## 1. First overview: `eda_summary()`

[`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md)
is the first function to run on a new dataset. For each variable, it
shows

- a **data frame summary** (from the summarytools package): the variable
  label, the type, the value labels with the frequency of each value, a
  small histogram, and the number of valid and missing values, and
- **descriptive statistics** (from the datawizard package): mean,
  standard deviation, range, quartiles, skewness, kurtosis, and the
  number of valid and missing values.

It is most useful right after the import, to answer questions such as:

- Are all values within the range of the scale (*Range*)? A maximum of
  99 on a 7-point scale means that “don’t know” has not been set as
  missing.
- How many values are missing (*Missing*, *n_Missing*), and are some
  variables affected much more than others?
- Do all value labels exist and make sense (*Stats / Values*)? Are there
  categories without any respondents?
- Are the distributions roughly symmetric, or heavily skewed? Skewness
  describes the asymmetry of a distribution (0 = symmetric, negative =
  most respondents at the upper end of the scale), kurtosis the weight
  of its tails (0 = like a normal distribution). A common rule of thumb
  is that an absolute skewness above 1 indicates a clearly skewed
  distribution. Strongly skewed variables carry little information
  (e.g. almost everybody agrees) and may call for nonparametric tests or
  medians instead of means.

By default, the data frame summary opens in the browser, where it is
much easier to read, and the descriptive statistics are printed in the
console. `browser_output = FALSE` prints both in the console,
`console_output = FALSE` only opens the browser. `variables` restricts
the summary to some variables (by default, all variables are included):

``` r

eda_summary(
  data = bkw_missings,
  variables = c("F600", "F800_1", "F800_2", "country"),
  browser_output = FALSE
)
#> Warning: no DISPLAY variable so Tk is not available
#> Warning in png(png_loc <- tempfile(fileext = ".png"), width = 150 *
#> graph.magnif, : unable to open connection to X11 display ''
#> Warning in png(png_loc <- tempfile(fileext = ".png"), width = 150 *
#> graph.magnif, : unable to open connection to X11 display ''
#> Warning in png(png_loc <- tempfile(fileext = ".png"), width = 150 *
#> graph.magnif, : unable to open connection to X11 display ''
#> Warning in png(png_loc <- tempfile(fileext = ".png"), width = 150 *
#> graph.magnif, : unable to open connection to X11 display ''
#> 
#> ── Data Frame Summary
#> Data Frame Summary  
#> data  
#> Dimensions: 1216 x 4  
#> Duplicates: 963  
#> 
#> --------------------------------------------------------------------------------------------------------------------------------------------------------
#> Variable           Label                                     Stats / Values                 Freqs (% of Valid)   Graph              Valid      Missing  
#> ------------------ ----------------------------------------- ------------------------------ -------------------- ------------------ ---------- ---------
#> F600               Wie attraktiv finden Sie die BKW als      1. [1] 1 - Überhaupt nicht a    44 ( 3.6%)                             1211       5        
#> [haven_labelled,   Arbeitgeberin?                            2. [2] 2                        50 ( 4.1%)                             (99.6%)    (0.4%)   
#> vctrs_vctr,                                                  3. [3] 3                       132 (10.9%)          II                                     
#> double]                                                      4. [4] 4                       472 (39.0%)          IIIIIII                                
#>                                                              5. [5] 5                       312 (25.8%)          IIIII                                  
#>                                                              6. [6] 6                       117 ( 9.7%)          I                                      
#>                                                              7. [7] 7 - Sehr attraktiv       84 ( 6.9%)          I                                      
#> 
#> F800_1             Sicherheit und langfristige Stabilität    1. [1] Überhaupt nicht gut      11 ( 0.9%)                             1210       6        
#> [haven_labelled,   des Arbeitgebers                          2. [2] 2                        21 ( 1.7%)                             (99.5%)    (0.5%)   
#> vctrs_vctr,                                                  3. [3] 3                        67 ( 5.5%)          I                                      
#> double]                                                      4. [4] 4                       303 (25.0%)          IIIII                                  
#>                                                              5. [5] 5                       276 (22.8%)          IIII                                   
#>                                                              6. [6] 6                       338 (27.9%)          IIIII                                  
#>                                                              7. [7] Sehr gut  7             194 (16.0%)          III                                    
#> 
#> F800_2             Karriere- und Entwicklungsmöglichkeiten   1. [1] Überhaupt nicht gut      11 ( 0.9%)                             1204       12       
#> [haven_labelled,                                             2. [2] 2                        34 ( 2.8%)                             (99.0%)    (1.0%)   
#> vctrs_vctr,                                                  3. [3] 3                        70 ( 5.8%)          I                                      
#> double]                                                      4. [4] 4                       418 (34.7%)          IIIIII                                 
#>                                                              5. [5] 5                       330 (27.4%)          IIIII                                  
#>                                                              6. [6] 6                       244 (20.3%)          IIII                                   
#>                                                              7. [7] Sehr gut  7              97 ( 8.1%)          I                                      
#> 
#> country            Land                                      1. [1] CH                      855 (70.3%)          IIIIIIIIIIIIII     1216       0        
#> [haven_labelled,                                             2. [2] DE                      361 (29.7%)          IIIII              (100.0%)   (0.0%)   
#> vctrs_vctr,                                                                                                                                             
#> double]                                                                                                                                                 
#> --------------------------------------------------------------------------------------------------------------------------------------------------------
#> 
#> ── Descriptive Statistics
#> Variable | Mean |   SD |        Range |  Quartiles | Skewness | Kurtosis |    n | n_Missing
#> -------------------------------------------------------------------------------------------
#> F600     | 4.36 | 1.32 | [1.00, 7.00] | 4.00, 5.00 |    -0.19 |     0.44 | 1211 |         5
#> F800_1   | 5.15 | 1.29 | [1.00, 7.00] | 4.00, 6.00 |    -0.44 |    -0.11 | 1210 |         6
#> F800_2   | 4.78 | 1.21 | [1.00, 7.00] | 4.00, 6.00 |    -0.19 |     0.15 | 1204 |        12
#> country  | 1.30 | 0.46 | [1.00, 2.00] | 1.00, 2.00 |     0.89 |    -1.21 | 1216 |         0
```

The output tells us, among other things, that

- all ratings are within the range of their scale (1-7), so there are no
  codes for “don’t know” left,
- up to 1% of the values are missing per variable (e.g. 12 respondents
  did not rate `F800_2`), which has to be handled before a KDA (see
  [`vignette("kda")`](https://eguizarrosales.github.io/YouAnalyser/articles/kda.md),
  section on missing data),
- `country` is a categorical variable: its mean, skewness and kurtosis
  are meaningless. Only the frequencies (70% CH, 30% DE) are relevant.

In the browser, the data frame summary looks like this:

![Data frame summary of eda_summary() in the
browser](fig/eda_dfSummary_html.png)

Data frame summary of
[`eda_summary()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_summary.md)
in the browser

The descriptive statistics can be customized with
`describe_distribution_args`, a list of arguments passed to
[`datawizard::describe_distribution()`](https://easystats.github.io/datawizard/reference/describe_distribution.html).
For example, the median and the interquartile range, which are more
robust to outliers and skewed distributions:

``` r

eda_summary(
  data = bkw_missings,
  variables = c("F600", "F800_1", "F800_2"),
  console_output = TRUE,
  browser_output = FALSE,
  describe_distribution_args = list(centrality = "median", indices = c("iqr", "range"))
)
#> Warning in png(png_loc <- tempfile(fileext = ".png"), width = 150 *
#> graph.magnif, : unable to open connection to X11 display ''
#> Warning in png(png_loc <- tempfile(fileext = ".png"), width = 150 *
#> graph.magnif, : unable to open connection to X11 display ''
#> Warning in png(png_loc <- tempfile(fileext = ".png"), width = 150 *
#> graph.magnif, : unable to open connection to X11 display ''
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
```

## 2. Correlations: `eda_correlation()`

[`eda_correlation()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_correlation.md)
computes the correlations between all pairs of variables (with the
correlation package) and shows them as a heatmap (with
[`GGally::ggcorr()`](https://ggobi.github.io/ggally/reference/ggcorr.html)).
It returns a list with the correlations as a data frame (`d`), including
confidence intervals and p-values, and the heatmap as a ggplot object
(`p`).

It is most useful

- **before a KDA**, to check the correlations between the drivers.
  Highly correlated drivers (multicollinearity) make the regression
  coefficients unstable. A common rule of thumb is that absolute
  correlations above 0.7 are problematic (Dormann et al., 2013).
  Dominance analysis and Johnson’s relative weights, the importance
  measures of
  [`kda_regression()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_regression.md),
  are designed for correlated drivers, but very high correlations still
  suggest that two drivers measure the same thing.
- **before a segmentation**, to find redundant clustering variables.
  Several highly correlated items give their common theme more weight in
  the distances between respondents.
- **to understand the structure of an item battery**: which items belong
  together, and which are unrelated or opposed?

``` r

out <- eda_correlation(
  data = bkw_processed,
  variables = c("F600", paste0("F800_", 1:14)) # If NULL (default), all variables are used
)

out$p
```

![](eda_files/figure-html/eda-correlation-1.png)

The heatmap shows positive correlations in red and negative ones in
blue. All drivers are positively correlated with each other and with the
outcome `F600`, which is typical for ratings of a single brand:
respondents who like a brand tend to rate it well on all aspects (a
“halo effect”).

With many variables, the data frame `d` is long (one row per pair of
variables). It is easiest to sort it by the size of the correlations,
e.g. to find the most strongly related pairs:

``` r

out$d |>
  as_tibble() |>
  arrange(desc(abs(r))) |>
  select(Parameter1, Parameter2, r, CI_low, CI_high) |>
  head(5)
#> # A tibble: 5 × 5
#>   Parameter1 Parameter2     r CI_low CI_high
#>   <chr>      <chr>      <dbl>  <dbl>   <dbl>
#> 1 F800_4     F800_8     0.699  0.668   0.728
#> 2 F800_2     F800_7     0.650  0.615   0.683
#> 3 F800_2     F800_6     0.648  0.613   0.681
#> 4 F800_9     F800_12    0.636  0.599   0.670
#> 5 F800_3     F800_10    0.631  0.594   0.665
```

No pair of drivers exceeds 0.7, so multicollinearity is not a concern
for a KDA with these drivers. The strongest relationship is between
`F800_4` and `F800_8`.

### Choosing the correlation type

`correlation_type` sets the method (passed to
[`correlation::correlation()`](https://easystats.github.io/correlation/reference/correlation.html),
see its argument `method` for all options):

| `correlation_type` | Use for |
|----|----|
| `"pearson"` (default) | numeric variables, e.g. rating scales with 5 or more points. Measures linear relationships. |
| `"spearman"` | ordinal variables or skewed distributions with outliers. Correlation of the ranks, measures monotonic relationships. |
| `"polychoric"` | ordinal variables with few categories (e.g. a 4-point scale), assuming that they measure an underlying continuous variable. |
| `"tetrachoric"` | binary variables (0/1), assuming that they measure an underlying continuous variable. |

For binary variables, the Pearson correlation (phi coefficient)
underestimates the relationship, especially if the categories are
unequally frequent. The tetrachoric correlation estimates the
correlation of the underlying continuous variables instead:

``` r

out_bin <- eda_correlation(
  data = bkw_bin,
  variables = c("F600", paste0("F800_", 1:5)),
  correlation_type = "tetrachoric"
)

out_bin$p
```

![](eda_files/figure-html/eda-correlation-tetrachoric-1.png)

Further arguments of
[`correlation::correlation()`](https://easystats.github.io/correlation/reference/correlation.html)
can be passed with `correlation_args` (e.g. `list(p_adjust = "none")`
for unadjusted p-values; by default, they are Holm-adjusted), and
arguments of
[`GGally::ggcorr()`](https://ggobi.github.io/ggally/reference/ggcorr.html)
with `ggcorr_args` (e.g. to change the colours or the label size).

## 3. Descriptive statistics: `eda_describe()`

[`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md)
computes descriptive statistics for several variables at once,
optionally **by group** and **weighted**. It is most useful for the
tables of a report: the means of an item battery, the sociodemographic
structure of the sample, or the profile of the members of a segment.

### Numeric and categorical variables

[`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md)
distinguishes two types of variables:

- **Numeric** variables are summarized by the number of valid answers
  (`n`), missing values (`missing`), mean, standard deviation (`sd`),
  standard error (`se`), confidence interval (`ci_low`, `ci_high`),
  median, quartiles (`q1`, `q3`), minimum and maximum.
- **Categorical** variables are summarized by the frequency (`n`), the
  weighted frequency (`n_weighted`) and the percentage (`percent`) of
  each category, among the valid answers.

With `treat_as = "auto"` (default), a variable is treated as numeric if
it has at least five value labels (e.g. a 5-point Likert scale), at
least five distinct values (e.g. a 1-10 scale with labelled end points
only), or no value labels at all. All other variables are treated as
categorical. The threshold can be changed with `min_labels`, and
`treat_as = "numeric"` or `"categorical"` treats all variables the same
way.

`vars` selects the variables with a character vector or a tidyselect
expression, e.g. `starts_with("F50_0_")` for a whole item battery:

``` r

eda_describe(sm_synthetic, vars = all_of(items))
#> 
#> ── Descriptive statistics ──
#> 
#> • Variables: 6 (6 numeric, 0 categorical)
#> • Group: none
#> • Weight: none
#> 
#> ── Numeric variables
#> # A tibble: 6 × 14
#>   variable label         n missing  mean    sd    se ci_low ci_high median    q1
#>   <chr>    <chr>     <int>   <int> <dbl> <dbl> <dbl>  <dbl>   <dbl>  <dbl> <dbl>
#> 1 F50_0_7  Ich acht…  1381      20  7.69  1.81  0.05   7.59    7.78      8     7
#> 2 F50_0_8  Ich bevo…  1355      46  5.52  2.7   0.07   5.38    5.67      6     3
#> 3 F50_0_9  Tierisch…  1359      42  7.34  2.26  0.06   7.22    7.46      8     6
#> 4 F50_0_13 Ich kauf…  1376      25  5.43  2.88  0.08   5.28    5.58      5     3
#> 5 F50_0_16 Mir ist …  1366      35  5.98  2.35  0.06   5.85    6.1       6     5
#> 6 F50_0_20 Ich inte…  1355      46  6.45  2.35  0.06   6.33    6.58      7     5
#> # ℹ 3 more variables: q3 <dbl>, min <dbl>, max <dbl>
```

The printed tables are abbreviated. The result is a list with the
tibbles `numeric` and `categorical`, which contain all columns and can
be processed further, e.g. to sort the items by their mean or to export
them with `writexl::write_xlsx()`:

``` r

desc <- eda_describe(sm_synthetic, vars = starts_with("F50_0_"))
desc$numeric |>
  select(variable, label, n, mean, ci_low, ci_high) |>
  arrange(desc(mean)) |>
  head(5)
#> # A tibble: 5 × 6
#>   variable label                                          n  mean ci_low ci_high
#>   <chr>    <chr>                                      <int> <dbl>  <dbl>   <dbl>
#> 1 F50_0_7  Ich achte auf eine gesunde Ernährung.       1381  7.69   7.59    7.78
#> 2 F50_0_14 Ich achte darauf, woher die Produkte komm…  1377  7.40   7.29    7.51
#> 3 F50_0_3  Ich probiere gerne neue Gerichte aus.       1377  7.36   7.25    7.47
#> 4 F50_0_9  Tierische Produkte gehören zu einer ausge…  1359  7.34   7.22    7.46
#> 5 F50_0_4  Je natürlicher das Produkt, desto besser …  1326  7.20   7.08    7.32
```

Respondents agree most with the statement on a healthy diet (`F50_0_7`,
mean 7.7 on the 10-point scale).

### Weights

Survey data is usually weighted to correct for deviations of the sample
from the population. With `weight`, all means, standard deviations,
quantiles and percentages are weighted. The standard errors and
confidence intervals are based on the **effective sample size** of Kish
(1965), n\_{eff} = (\sum w)^2 / \sum w^2, which accounts for the loss of
precision due to weighting: the more the weights vary, the smaller
n\_{eff} compared to n. The sociodemographics are categorical variables,
so the percentages are reported:

``` r

eda_describe(
  sm_synthetic,
  vars = c("gender", "age_group", "region", "education"),
  weight = "weight"
)
#> 
#> ── Descriptive statistics ──
#> 
#> • Variables: 4 (0 numeric, 4 categorical)
#> • Group: none
#> • Weight: weight
#> 
#> ── Categorical variables
#> # A tibble: 10 × 6
#>    variable  label        value           n n_weighted percent
#>    <chr>     <chr>        <fct>       <int>      <dbl>   <dbl>
#>  1 gender    GESCHLECHT   MÄNNER        653      679.    48.2 
#>  2 gender    GESCHLECHT   FRAUEN        748      729.    51.8 
#>  3 age_group ALTER        16-34 JAHRE   389      447.    31.7 
#>  4 age_group ALTER        35-49 JAHRE   431      394.    28.0 
#>  5 age_group ALTER        50++ JAHRE    581      567.    40.3 
#>  6 region    REGION       D-CH         1023     1067.    75.8 
#>  7 region    REGION       W-CH          378      341.    24.2 
#>  8 education SCHULBILDUNG TIEF           40       38.3    2.75
#>  9 education SCHULBILDUNG MITTEL        589      589.    42.3 
#> 10 education SCHULBILDUNG HOCH          759      767.    55.0
```

### By group

With `group`, the statistics are computed for each group, and
`total = TRUE` adds the total sample as a further group for comparison.
This is the typical table for comparing segments, age groups or regions:

``` r

desc_cl <- eda_describe(
  sm_synthetic,
  vars = all_of(items),
  group = "cluster_benchmark",
  weight = "weight",
  total = TRUE
)

desc_cl$numeric |>
  filter(variable == "F50_0_13") |>
  select(group, n, n_eff, mean, ci_low, ci_high)
#> # A tibble: 5 × 6
#>   group                                 n n_eff  mean ci_low ci_high
#>   <fct>                             <int> <dbl> <dbl>  <dbl>   <dbl>
#> 1 Ausgewogener Omnivore               394  386.  4.98   4.76    5.21
#> 2 Nachhaltig-Ökologischer Geniesser   368  362.  8.52   8.37    8.67
#> 3 Pragmatiker                         361  350.  5.16   4.95    5.38
#> 4 Preisbewusster Carnivore            253  243.  2.09   1.90    2.28
#> 5 Total                              1376 1341.  5.44   5.29    5.60
```

The “Nachhaltig-Ökologischer Geniesser” buy organic products whenever
possible (`F50_0_13`, mean 8.5), the “Preisbewusster Carnivore” hardly
ever (2.1). Respondents with a missing group are excluded.

[`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md)
also accepts the output of
[`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md)
as `data`. Each cluster solution is then available as grouping variable
(e.g. `cluster_k4`), together with all variables of the original data
(see
[`vignette("seg")`](https://eguizarrosales.github.io/YouAnalyser/articles/seg.md),
section 6). `test = TRUE` adds the tests of
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md)
to the result, described in the next section.

## 4. Group differences: `eda_test()`

The descriptive statistics show *how large* the differences between
groups are,
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md)
shows *whether they are statistically significant*, i.e. larger than
expected by chance in a sample of this size. It is most useful to find
out which variables distinguish the groups (e.g. to describe and name
segments), and which group differs from the others on a variable.

For each variable,
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md)
computes

- an **omnibus test** of whether the variable differs between *any* of
  the groups, with an effect size, and
- for numeric variables, **comparisons** of single groups with a
  reference (by default, the total).

``` r

tests <- eda_test(
  sm_synthetic,
  vars = all_of(c(items, "gender", "age_group")),
  group = "cluster_benchmark",
  weight = "weight"
)
tests
#> 
#> ── Tests of group differences (cluster_benchmark)
#> # A tibble: 8 × 13
#>   variable  label     type  test  statistic   df1   df2 p     effect effect_size
#>   <chr>     <chr>     <chr> <chr>     <dbl> <int> <dbl> <chr> <chr>        <dbl>
#> 1 F50_0_7   Ich acht… nume… Weig…    196.       3  1377 < .0… Eta2         0.3  
#> 2 F50_0_8   Ich bevo… nume… Weig…    608.       3  1351 < .0… Eta2         0.574
#> 3 F50_0_9   Tierisch… nume… Weig…     72.8      3  1355 < .0… Eta2         0.139
#> 4 F50_0_13  Ich kauf… nume… Weig…    604.       3  1372 < .0… Eta2         0.569
#> 5 F50_0_16  Mir ist … nume… Weig…     78.3      3  1362 < .0… Eta2         0.147
#> 6 F50_0_20  Ich inte… nume… Weig…    353.       3  1351 < .0… Eta2         0.44 
#> 7 gender    GESCHLEC… cate… Chi-…      7.52     3    NA .057  Crame…       0.073
#> 8 age_group ALTER     cate… Chi-…    105.       6    NA < .0… Crame…       0.194
#> # ℹ 3 more variables: effect_ci_low <dbl>, effect_ci_high <dbl>, n <int>
#> 
#> ── Comparisons with the total (p adjusted: holm)
#> # A tibble: 24 × 14
#>    variable group1  group2 estimate1 estimate2 difference direction    se ci_low
#>    <chr>    <chr>   <chr>      <dbl>     <dbl>      <dbl> <chr>     <dbl>  <dbl>
#>  1 F50_0_7  Ausgew… Total       8.40      7.66      0.737 higher    0.062  0.616
#>  2 F50_0_7  Nachha… Total       8.72      7.66      1.06  higher    0.063  0.933
#>  3 F50_0_7  Pragma… Total       6.57      7.66     -1.09  lower     0.068 -1.22 
#>  4 F50_0_7  Preisb… Total       6.60      7.66     -1.06  lower     0.105 -1.26 
#>  5 F50_0_8  Ausgew… Total       5.16      5.54     -0.37  lower     0.086 -0.539
#>  6 F50_0_8  Nachha… Total       8.47      5.54      2.94  higher    0.069  2.8  
#>  7 F50_0_8  Pragma… Total       5.14      5.54     -0.398 lower     0.085 -0.566
#>  8 F50_0_8  Preisb… Total       2.42      5.54     -3.11  lower     0.09  -3.29 
#>  9 F50_0_9  Ausgew… Total       8.24      7.32      0.929 higher    0.081  0.77 
#> 10 F50_0_9  Nachha… Total       6.50      7.32     -0.821 lower     0.113 -1.04 
#> 11 F50_0_9  Pragma… Total       6.56      7.32     -0.755 lower     0.095 -0.941
#> 12 F50_0_9  Preisb… Total       8.20      7.32      0.88  higher    0.112  0.66 
#> 13 F50_0_13 Ausgew… Total       4.98      5.44     -0.461 lower     0.092 -0.641
#> 14 F50_0_13 Nachha… Total       8.52      5.44      3.08  higher    0.073  2.94 
#> 15 F50_0_13 Pragma… Total       5.16      5.44     -0.28  lower     0.091 -0.457
#> 16 F50_0_13 Preisb… Total       2.09      5.44     -3.35  lower     0.095 -3.54 
#> 17 F50_0_16 Ausgew… Total       6.36      5.96      0.404 higher    0.094  0.219
#> 18 F50_0_16 Nachha… Total       4.76      5.96     -1.2   lower     0.106 -1.41 
#> 19 F50_0_16 Pragma… Total       5.75      5.96     -0.208 lower     0.09  -0.384
#> 20 F50_0_16 Preisb… Total       7.36      5.96      1.40  higher    0.122  1.17 
#> 21 F50_0_20 Ausgew… Total       6.91      6.46      0.446 higher    0.075  0.299
#> 22 F50_0_20 Nachha… Total       8.38      6.46      1.91  higher    0.073  1.77 
#> 23 F50_0_20 Pragma… Total       5.95      6.46     -0.513 lower     0.08  -0.671
#> 24 F50_0_20 Preisb… Total       3.80      6.46     -2.66  lower     0.124 -2.90 
#> # ℹ 5 more variables: ci_high <dbl>, t <dbl>, df <int>, p <chr>, p_adj <chr>
```

### Omnibus tests and effect sizes

The omnibus tests (`tests$omnibus`) depend on the type of the variable:

| Variable | Test | Effect size |
|----|----|----|
| numeric, `method = "parametric"` (default) | one-way ANOVA (F-test, weighted least squares if weighted) | \eta^2, the share of the variance explained by the groups |
| numeric, `method = "nonparametric"` | Kruskal-Wallis test of the ranks (unweighted) | rank \epsilon^2 |
| categorical | Pearson’s chi-square test of independence | Cramér’s V |

With large samples, even tiny differences become significant. The
**effect size** shows whether a difference is also relevant. Common
guidelines (Cohen, 1988) are \eta^2 = 0.01 / 0.06 / 0.14 and Cramér’s V
= 0.1 / 0.3 / 0.5 (for two categories) for small / medium / large
effects.

``` r

tests$omnibus |>
  select(variable, test, statistic, p, effect, effect_size) |>
  arrange(desc(effect_size))
#> # A tibble: 8 × 6
#>   variable  test                  statistic         p effect     effect_size
#>   <chr>     <chr>                     <dbl>     <dbl> <chr>            <dbl>
#> 1 F50_0_8   Weighted ANOVA           608.   5.40e-250 Eta2            0.574 
#> 2 F50_0_13  Weighted ANOVA           604.   4.28e-250 Eta2            0.569 
#> 3 F50_0_20  Weighted ANOVA           353.   2.63e-169 Eta2            0.440 
#> 4 F50_0_7   Weighted ANOVA           196.   5.11e-106 Eta2            0.300 
#> 5 age_group Chi-square (weighted)    105.   1.85e- 20 Cramer's V      0.194 
#> 6 F50_0_16  Weighted ANOVA            78.3  9.40e- 47 Eta2            0.147 
#> 7 F50_0_9   Weighted ANOVA            72.8  1.20e- 43 Eta2            0.139 
#> 8 gender    Chi-square (weighted)      7.52 5.71e-  2 Cramer's V      0.0733
```

The four nutrition types differ most in their attitude towards organic
food (`F50_0_8`, `F50_0_13`, \eta^2 \approx 0.57) and sustainable
nutrition (`F50_0_20`), which is not surprising, as they were defined on
these statements. They also differ in their age structure (Cramér’s V =
0.19), but hardly in their gender (p = 0.057).

### Comparisons

The comparisons (`tests$pairwise`) show which groups differ. They are
linear contrasts of the group means of one linear model per variable,
with heteroscedasticity-consistent (HC3) standard errors, so the groups
may have different variances (Long & Ervin, 2000). The p-values are
adjusted for the number of comparisons within each variable (`p_adjust`,
default Holm, 1979). The reference of the comparisons is set with
`reference`:

| `reference` | Each group is compared with | Most useful when |
|----|----|----|
| `"total"` (default) | the (weighted) mean of all respondents, *including* the group | describing each group relative to the average respondent, e.g. “segment 2 agrees more than average”. Matches the “Total” bar of [`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md). |
| `"rest"` | the mean of all other respondents | reporting the difference “members vs. non-members”. Same p-values as `"total"`, but larger differences. |
| `"meandev"` | the unweighted mean of the group means | every group should count equally, regardless of its size. Equals `"total"` if all groups are of the same size. |
| `"groups"` | every other group (all pairs) | there are only a few groups, or the question is which specific groups differ, e.g. “do the 50+ differ from the 35-49-year-olds?” |

Comparing a group with the total is not the same as a two-sample test of
the group against the total, because the group is part of the total. The
contrasts account for this. See
[`?eda_test`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md)
for the formulas.

``` r

tests$pairwise |>
  filter(variable == "F50_0_16") |>
  select(variable, group1, group2, estimate1, estimate2, difference, direction, p_adj)
#> # A tibble: 4 × 8
#>   variable group1       group2 estimate1 estimate2 difference direction    p_adj
#>   <chr>    <chr>        <chr>      <dbl>     <dbl>      <dbl> <chr>        <dbl>
#> 1 F50_0_16 Ausgewogene… Total       6.36      5.96      0.404 higher    3.85e- 5
#> 2 F50_0_16 Nachhaltig-… Total       4.76      5.96     -1.20  lower     7.87e-28
#> 3 F50_0_16 Pragmatiker  Total       5.75      5.96     -0.208 lower     2.08e- 2
#> 4 F50_0_16 Preisbewuss… Total       7.36      5.96      1.41  higher    6.67e-29
```

All four nutrition types differ significantly from the total in how
important a low price is (`F50_0_16`): the “Preisbewusster Carnivore”
agree most (+1.4 points), the “Nachhaltig-Ökologischer Geniesser” least
(-1.2 points).

To compare all pairs of groups, use `reference = "groups"`. For example,
the importance of a low price by age group:

``` r

tests_age <- eda_test(
  sm_synthetic,
  vars = "F50_0_16",
  group = "age_group",
  reference = "groups"
)
tests_age$pairwise |>
  select(group1, group2, estimate1, estimate2, difference, p_adj)
#> # A tibble: 3 × 6
#>   group1      group2      estimate1 estimate2 difference     p_adj
#>   <chr>       <chr>           <dbl>     <dbl>      <dbl>     <dbl>
#> 1 16-34 JAHRE 35-49 JAHRE      6.22      6.26    -0.0384 0.806    
#> 2 16-34 JAHRE 50++ JAHRE       6.22      5.60     0.617  0.000117 
#> 3 35-49 JAHRE 50++ JAHRE       6.26      5.60     0.656  0.0000529
```

Respondents aged 50 and older find a low price less important than both
younger age groups, while the two younger groups do not differ. Note the
small effect size of this difference (\eta^2 = 0.02 in
`tests_age$omnibus`): age explains only 2% of the variance.

### Parametric or nonparametric?

The parametric tests compare **means**. Thanks to the robust standard
errors and the large samples of typical surveys, they are robust to
non-normal distributions and different variances, and are the
recommended default for rating scales. `method = "nonparametric"`
compares the **ranks** instead (Kruskal-Wallis test and contrasts of the
mean ranks, Conover & Iman, 1981). It is more appropriate for strongly
skewed variables or variables with outliers (e.g. amounts spent or
numbers of purchases). The estimates are then reported as medians, which
are often equal on rating scales even if the groups differ in their mean
ranks, and weights are ignored.

### Limitations

The weighted tests treat the weights as precision weights of a linear
model. This is a good approximation for typical survey weights, but not
a full design-based analysis (strata, clusters, calibration), for which
the survey package is recommended. The p-values are only adjusted within
each variable, not across variables: when testing many variables, some
will be significant by chance. Interpret isolated significant results
with caution and pay attention to the effect sizes.

## 5. Plots of several variables: `eda_plot()`

[`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md)
plots several variables in one plot, optionally by group and weighted.
The variables are shown with their variable labels. It is most useful
for the charts of a report, e.g. the means of an item battery, the
profiles of the segments, or the distributions of the answers. It uses
the same statistics as
[`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md)
and the same tests as
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md).

### Means with confidence intervals

By default, numeric variables are shown as horizontal bar charts of the
means with 95% confidence intervals:

``` r

eda_plot(sm_synthetic, vars = all_of(items), weight = "weight")
```

![](eda_files/figure-html/eda-plot-1.png)

The error bars can be changed with `error` (`"ci"`, `"se"`, `"sd"` or
`"none"`), the orientation with `orientation = "vertical"`, the labels
with `axis_labels` (`"label"`, `"name"` or `"both"`) and `label_width`,
and the number of decimals with `digits`. `show_values = FALSE` removes
the values on the bars, and `title` adds a title.

### By group, with significant differences

With `group`, the means are shown per group, and `total = TRUE` adds the
total as a further bar. `show_sig = TRUE` marks significant differences,
based on the comparisons of
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md).
With `reference = "total"` (default), `"rest"` or `"meandev"`, green
triangles pointing up (red, pointing down) mark groups that are
significantly higher (lower) than the reference:

``` r

eda_plot(
  sm_synthetic,
  vars = all_of(items),
  group = "cluster_benchmark",
  weight = "weight",
  total = TRUE,
  show_sig = TRUE
)
```

![](eda_files/figure-html/eda-plot-group-1.png)

The plot shows the profiles of the four nutrition types at a glance. For
instance, the “Ausgewogener Omnivore” agree more than average with
“Tierische Produkte gehören zu einer ausgewogenen Ernährung” and with
eating healthily, but less than average with the statements on organic
food, though much more than the “Preisbewusster Carnivore”. The caption
notes that the results are weighted.

With `reference = "groups"`, each group gets a letter (A, B, C, …), and
each bar shows the letters of the groups it significantly exceeds. This
is the notation of many market research tables and is easiest to read
with few groups. Here with vertical bars and without error bars:

``` r

eda_plot(
  sm_synthetic,
  vars = c("F50_0_7", "F50_0_9", "F50_0_16"),
  group = "age_group",
  weight = "weight",
  show_sig = TRUE,
  reference = "groups",
  orientation = "vertical",
  error = "none"
)
```

![](eda_files/figure-html/eda-plot-letters-1.png)

The 16-34- and 35-49-year-olds (A, B) find a low price more important
than the 50+ (C), as the letter “C” above their bars shows. Conversely,
the 50+ agree more with eating healthily than both younger groups
(letters “AB”).

### Boxplots

`type = "box"` shows boxplots instead of means: the box spans the middle
50% of the answers (from the first to the third quartile), the line in
the box marks the median and the diamond the mean. Boxplots show the
**spread and the shape of the distributions**, which the means hide,
e.g. whether respondents agree uniformly or are divided:

``` r

eda_plot(
  sm_synthetic,
  vars = all_of(items),
  type = "box",
  orientation = "vertical",
  label_width = 20
)
```

![](eda_files/figure-html/eda-plot-box-1.png)

The statements on organic food (`F50_0_8`, `F50_0_13`) have the largest
spread: respondents are divided on this topic, while most agree with the
statement on a healthy diet (`F50_0_7`).

### Distributions

`type = "stacked"` shows the distribution of the answers as stacked bar
chart (percentages of the valid answers). With `type = "auto"`, this is
chosen automatically if not all variables are numeric, e.g. for
sociodemographics:

``` r

eda_plot(
  sm_synthetic,
  vars = c("gender", "age_group", "region"),
  group = "cluster_benchmark",
  weight = "weight",
  type = "stacked",
  facet = TRUE
)
```

![](eda_files/figure-html/eda-plot-stacked-socdem-1.png)

`facet = TRUE` shows each variable in its own panel. This is necessary
when the variables have different categories (as here) or, for bar
charts, different scales.

Stacked bars are also the better choice for numeric variables whose mean
is hard to interpret. The consumption frequencies `F1_0_x` have ten
value labels, so
[`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md)
treats them as numeric, but a mean on a scale from “mehrmals täglich” to
“nie” with unequal intervals is hard to interpret. The distribution is
much more informative:

``` r

eda_plot(
  sm_synthetic,
  vars = c("F1_0_1", "F1_0_2", "F1_0_3", "F1_0_4"),
  weight = "weight",
  type = "stacked"
)
```

![](eda_files/figure-html/eda-plot-stacked-freq-1.png)

Conversely, `type = "bar"` or `"box"` treats all variables as numeric,
e.g. to plot the mean of a 4-point scale.

### Saving plots

[`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md)
returns a ggplot object, which can be modified with ggplot2 functions
and saved with
[`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md):

``` r

p <- eda_plot(sm_synthetic, vars = all_of(items), group = "cluster_benchmark", show_sig = TRUE)
ya_save_plot(p, file_path = "03_outputs/profiles.jpeg", width = 30, height = 20)
```

## 6. Detailed plot of one variable: `eda_plot_detail()`

[`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md)
shows the distribution of a **single variable by group** together with
the results of statistical tests, using the ggstatsplot package (Patil,
2021) in the YouAnalyser style. It is most useful for a closer look at a
key variable, e.g. to see the full distribution behind a difference in
means, or to check a result with robust or Bayesian tests. It requires
the ggstatsplot package.

For a numeric variable, it shows a violin plot (the shape of the
distribution), a boxplot and the individual answers per group, the mean
of each group, the omnibus test in the subtitle and the significant
pairwise comparisons as brackets:

``` r

eda_plot_detail(sm_synthetic, var = "F50_0_16", group = "age_group")
```

![](eda_files/figure-html/eda-plot-detail-1.png)

The tests are computed by ggstatsplot and differ from those of
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md).
`type` selects them:

| `type` | Omnibus test | Pairwise comparisons | Most useful when |
|----|----|----|----|
| `"parametric"` (default) | Welch’s ANOVA | Games-Howell test | numeric variables such as rating scales |
| `"nonparametric"` | Kruskal-Wallis test | Dunn’s test | skewed variables or outliers |
| `"robust"` | ANOVA of 20% trimmed means | Yuen’s test | outliers that should not dominate the means |
| `"bayes"` | Bayesian ANOVA (Bayes factor) | Bayesian t-tests | quantifying the evidence for (or against) a difference |

The elements of the plot can be switched off (`violin`, `points`,
`boxplot`, `centrality`), and `pairwise_display` shows `"significant"`
(default), `"all"` or `"none"` of the pairwise comparisons. For example,
only boxplots with nonparametric tests:

``` r

eda_plot_detail(
  sm_synthetic,
  var = "F50_0_16",
  group = "age_group",
  type = "nonparametric",
  violin = FALSE,
  points = FALSE,
  pairwise_display = "all"
)
```

![](eda_files/figure-html/eda-plot-detail-np-1.png)

For a categorical variable, it shows a stacked bar chart per group, with
the chi-square test of independence in the subtitle. The tests above the
bars check whether the categories are equally frequent *within* each
group, not whether the groups differ:

``` r

eda_plot_detail(sm_synthetic, var = "age_group", group = "cluster_benchmark")
```

![](eda_files/figure-html/eda-plot-detail-cat-1.png)

Note that ggstatsplot does not support weights: the plot and the tests
are always unweighted. If `weight` is given, the caption says so. For
weighted results, use
[`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md)
and
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md).

## 7. Interactive exploration: `eda_explore()`

[`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md)
opens an interactive app (a Shiny gadget) in the viewer pane of RStudio
or Positron (or with `viewer = "browser"` in the browser). It combines
[`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md),
[`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md),
[`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md)
and
[`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md)
in one interface. It is most useful

- to **browse a new dataset** without writing code, e.g. to find the
  variables on which segments or regions differ,
- to **try out settings** (plot types, references, weights) and see
  their effect immediately,
- as a **starting point for a script**: the app generates the code to
  reproduce its results.

``` r

eda_explore(sm_synthetic)
```

![The eda_explore() app with the first five statements of sm_synthetic
by age group](fig/eda_explore_screenshot.png)

The
[`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md)
app with the first five statements of `sm_synthetic` by age group

In the sidebar, you select

- the **dataset**: all data frames and
  [`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md)
  outputs of the global environment are available,
- the **variables**, searchable by name and variable label, or by a
  regular expression such as `^F50_0_` for a whole item battery,
- an optional **grouping variable** and **weight**,
- the settings of the plot, the statistics and the detailed plot
  (collapsible panels at the bottom).

The results are shown in tabs:

| Tab | Content |
|----|----|
| Plot | the plot of [`eda_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot.md), downloadable as JPEG (with [`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md), size in cm) |
| Statistics | the descriptive statistics of [`eda_describe()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_describe.md), downloadable as Excel file |
| Tests | the tests of group differences of [`eda_test()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_test.md) |
| Detailed plot | the plot of [`eda_plot_detail()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_plot_detail.md) for one of the selected variables (if ggstatsplot is installed) |
| Codebook | the variable and value labels of the selected variables |
| Code | the R code to reproduce the plot and the statistics in a script |

Click “Done” to close the app. It then returns (invisibly) a list with
the `plot`, the `describe` output and the `code`, which can be assigned
to an object:

``` r

res <- eda_explore(sm_synthetic)
res$plot # the plot as ggplot object
cat(res$code) # the code to reproduce it
```

[`eda_explore()`](https://eguizarrosales.github.io/YouAnalyser/reference/eda_explore.md)
is especially convenient for interpreting a segmentation: passed the
output of
[`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md),
every cluster solution is available as grouping variable
(e.g. `cluster_k4`), together with all variables of the original data:

``` r

prep <- seg_prep_data(sim_segments, vars = starts_with("item_"), verbose = FALSE)
km <- seg_cluster(prep, k = 2:4, plots = FALSE, verbose = FALSE)
eda_explore(km)
```

See
[`vignette("seg")`](https://eguizarrosales.github.io/YouAnalyser/articles/seg.md),
section 6, for a complete example.

## References

Cohen, J. (1988). *Statistical power analysis for the behavioral
sciences* (2nd ed.). Lawrence Erlbaum.

Conover, W. J., & Iman, R. L. (1981). Rank transformations as a bridge
between parametric and nonparametric statistics. *The American
Statistician, 35*(3), 124-129.
<https://doi.org/10.1080/00031305.1981.10479327>

Dormann, C. F., Elith, J., Bacher, S., Buchmann, C., Carl, G., Carré,
G., … & Lautenbach, S. (2013). Collinearity: A review of methods to deal
with it and a simulation study evaluating their performance. *Ecography,
36*(1), 27-46. <https://doi.org/10.1111/j.1600-0587.2012.07348.x>

Holm, S. (1979). A simple sequentially rejective multiple test
procedure. *Scandinavian Journal of Statistics, 6*(2), 65-70.

Kish, L. (1965). *Survey sampling*. Wiley.

Long, J. S., & Ervin, L. H. (2000). Using heteroscedasticity consistent
standard errors in the linear regression model. *The American
Statistician, 54*(3), 217-224.
<https://doi.org/10.1080/00031305.2000.10474549>

Patil, I. (2021). Visualizations with statistical details: The
‘ggstatsplot’ approach. *Journal of Open Source Software, 6*(61), 3167.
<https://doi.org/10.21105/joss.03167>

Tukey, J. W. (1977). *Exploratory data analysis*. Addison-Wesley.

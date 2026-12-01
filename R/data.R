#' Synthetic BKW Employer Brand Positioning Study Data (Synthetic)
#'
#' @description
#' Synthetic data generated from the BKW Employer Brand Positioning Study conducted in 2026 (14713 BKW Zielgruppenumfrage Arbeitgeberpositionierung 2026).
#' Key Driver Analyses (linear regression with dominance analysis) were performed.
#' The data includes the dependent variable (F600) and 14 independent variables (F800_1 to F800_14) used in the regression model.
#' Additional grouping variables (country and cluster) are included to allow for subgroup analyses.
#'
#' @details
#' The data was generated with [synthpop::syn()] (CART method, seed 123) from
#' the respondents of the original study who answered `F600` (see
#' `data-raw/bkw_synthetic.R`). It reproduces the distributions of and the
#' relationships between the variables, but contains no real respondents.
#'
#' All variables are haven-labelled with variable and value labels, as if
#' read from an SPSS file. The data is also available as an SPSS file:
#' `system.file("extdata", "bkw_synthetic.sav", package = "YouAnalyser")`.
#'
#' The other `bkw_` datasets are derived from this one:
#'
#' * [bkw_missings]: with missing values.
#' * [bkw_processed]: complete cases of the regression variables of
#'   [bkw_missings].
#' * [bkw_bin], [bkw_bin_outcome], [bkw_bin_predictors]: [bkw_processed]
#'   with dichotomized variables.
#' * [bkw_unlabelled], [bkw_labels]: [bkw_processed] without labels, and the
#'   labels as a separate codebook.
#'
#' @format ## `bkw_synthetic`
#' A tibble with 1,216 rows and 18 columns:
#' \describe{
#'   \item{id}{unique identifier for each respondent, starting from 1}
#'   \item{country}{country of the respondent (1: CH, 2: DE)}
#'   \item{cluster}{job cluster the respondent belongs to (1: Betrieb, Installation & Instandhaltung von Anlagen und Netzen, 2: Planung, Projektierung, Engineering, Architektur & Bauplanung, 3: Energie-, Finanz- & Commodity-Handel / Trading & Marktsteuerung, 4: IT, Software, Daten & digitale Lösungen, 5: Support- & Querschnittsfunktionen, 6: Early Careers)}
#'   \item{F600}{Dependent variable: Wie attraktiv finden Sie die BKW als Arbeitgeberin? (1: Überhaupt nicht attraktiv - 7: Sehr attraktiv)}
#'   \item{F800_1, ..., F800_14}{Independent variables used in the regression model. Main question: Wie gut passt die BKW Ihrer Meinung nach zu den folgenden Aspekten, die Ihnen bei einem Arbeitgeber wichtig sind? (1: Überhaupt nicht gut - 7: Sehr gut); F800_1: "Sicherheit und langfristige Stabilität des Arbeitgebers", ... , F800_14: "Diversität, Gleichstellung und Inklusion"}
#' }
#'
#' @family datasets
#' @examples
#' # Variable and value labels
#' sjlabelled::get_label(bkw_synthetic$F600)
#' sjlabelled::get_labels(bkw_synthetic$F600, values = "p")
#'
#' # Respondents per country
#' table(sjlabelled::as_label(bkw_synthetic$country))
"bkw_synthetic"

#' Synthetic BKW Employer Brand Positioning Study Data (With Missing Values)
#'
#' @description
#' [bkw_synthetic] with missing values in the dependent and independent
#' variables, to illustrate the handling of missing data, e.g. with
#' [kda_regression_with_imputation()].
#'
#' @details
#' The missing values were generated with [mice::ampute()] (`prop = 0.10`,
#' missing at random (MAR), seed 123) in `F600` and `F800_1` to `F800_14` (see
#' `data-raw/bkw_synthetic.R`): 112 respondents (about 10%) have one missing
#' value each. `id`, `country` and `cluster` are complete.
#'
#' The data is also available as an SPSS file:
#' `system.file("extdata", "bkw_missings.sav", package = "YouAnalyser")`.
#'
#' @format ## `bkw_missings`
#' A tibble with 1,216 rows and 18 columns, with the same variables as
#' [bkw_synthetic]:
#' \describe{
#'   \item{id}{unique identifier for each respondent, starting from 1}
#'   \item{country}{country of the respondent (1: CH, 2: DE)}
#'   \item{cluster}{job cluster the respondent belongs to (1 to 6, see [bkw_synthetic])}
#'   \item{F600}{Dependent variable: Wie attraktiv finden Sie die BKW als Arbeitgeberin? (1: Überhaupt nicht attraktiv - 7: Sehr attraktiv)}
#'   \item{F800_1, ..., F800_14}{Independent variables used in the regression model. Main question: Wie gut passt die BKW Ihrer Meinung nach zu den folgenden Aspekten, die Ihnen bei einem Arbeitgeber wichtig sind? (1: Überhaupt nicht gut - 7: Sehr gut); F800_1: "Sicherheit und langfristige Stabilität des Arbeitgebers", ... , F800_14: "Diversität, Gleichstellung und Inklusion"}
#' }
#'
#' @family datasets
#' @examples
#' # Missing values per variable
#' colSums(is.na(bkw_missings))
#'
#' # Respondents with at least one missing value
#' sum(!stats::complete.cases(bkw_missings))
"bkw_missings"

#' Synthetic BKW Employer Brand Positioning Study Data (Processed)
#'
#' @description
#' Processed data created based on [bkw_missings], ready for a key driver
#' analysis. Only the dependent variable (F600) and the 14 independent
#' variables (F800_1 to F800_14) used in the regression model are included.
#' It is the example data of most `kda_` functions.
#'
#' @details
#' Respondents with a missing value in any of the 15 variables were removed
#' (listwise deletion, [tidyr::drop_na()]), so 1,104 of the 1,216 respondents
#' of [bkw_missings] remain (see `data-raw/bkw_processed.R`). All variables are
#' haven-labelled with variable and value labels.
#'
#' @format ## `bkw_processed`
#' A tibble with 1,104 rows and 15 columns:
#' \describe{
#'   \item{F600}{Dependent variable: Wie attraktiv finden Sie die BKW als Arbeitgeberin? (1: Überhaupt nicht attraktiv - 7: Sehr attraktiv)}
#'   \item{F800_1, ..., F800_14}{Independent variables used in the regression model. Main question: Wie gut passt die BKW Ihrer Meinung nach zu den folgenden Aspekten, die Ihnen bei einem Arbeitgeber wichtig sind? (1: Überhaupt nicht gut - 7: Sehr gut); F800_1: "Sicherheit und langfristige Stabilität des Arbeitgebers", ... , F800_14: "Diversität, Gleichstellung und Inklusion"}
#' }
#'
#' @family datasets
#' @examples
#' # Linear regression of the attractiveness on the first three predictors
#' m <- lm(F600 ~ F800_1 + F800_2 + F800_3, data = bkw_processed)
#' parameters::model_parameters(m)
#'
#' # Importance of the predictors
#' kda_importance_jrw(m)$out
"bkw_processed"

#' Synthetic BKW Employer Brand Positioning Study Data (Binary)
#'
#' @description
#' [bkw_processed] with a binary dependent variable *and* binary independent
#' variables, to illustrate a key driver analysis with logistic regression
#' and correlations of binary variables (e.g. tetrachoric correlations with
#' [eda_correlation()]).
#'
#' @details
#' All variables were dichotomized at the middle of the 7-point scale: values
#' of 4 or higher became 1, values below 4 became 0 (see
#' `data-raw/bkw_bin.R`). The middle category 4 is thus counted as
#' positive. About 80% of the respondents find the BKW attractive
#' (`F600 = 1`), and 78% to 91% rate the aspects as good. The variable labels
#' of [bkw_processed] are kept; the value labels are replaced by the two new
#' categories.
#'
#' See [bkw_bin_outcome] and [bkw_bin_predictors] for data in which only the
#' dependent or only the independent variables are binary.
#'
#' @format ## `bkw_bin`
#' A tibble with 1,104 rows and 15 columns:
#' \describe{
#'   \item{F600}{Dependent variable: Wie attraktiv finden Sie die BKW als Arbeitgeberin? (0: Nicht attraktiv, 1: Attraktiv)}
#'   \item{F800_1, ..., F800_14}{Independent variables. Main question: Wie gut passt die BKW Ihrer Meinung nach zu den folgenden Aspekten, die Ihnen bei einem Arbeitgeber wichtig sind? (0: Nicht gut, 1: Gut); F800_1: "Sicherheit und langfristige Stabilität des Arbeitgebers", ... , F800_14: "Diversität, Gleichstellung und Inklusion"}
#' }
#'
#' @family datasets
#' @examples
#' table(sjlabelled::as_label(bkw_bin$F600))
#'
#' # Logistic regression with binary predictors
#' m <- stats::glm(
#'   F600 ~ F800_1 + F800_2 + F800_3,
#'   data = bkw_bin,
#'   family = stats::binomial()
#' )
#' parameters::model_parameters(m, exponentiate = TRUE)
"bkw_bin"

#' BKW Employer Brand Positioning Study Data (Binary Outcome)
#'
#' @description
#' [bkw_processed] with a binary dependent variable, to illustrate a key
#' driver analysis with logistic regression (e.g. with [kda_regression()],
#' which fits a logistic regression model for binary outcomes).
#'
#' @details
#' The dependent variable `F600` was dichotomized at the middle of the
#' 7-point scale: values of 4 or higher became 1 ("Attraktiv"), values below
#' 4 became 0 ("Nicht attraktiv"); about 80% of the respondents are coded 1
#' (see `data-raw/bkw_bin.R`). The independent variables are unchanged.
#'
#' @format ## `bkw_bin_outcome`
#' A tibble with 1,104 rows and 15 columns:
#' \describe{
#'   \item{F600}{Dependent variable: Wie attraktiv finden Sie die BKW als Arbeitgeberin? (0: Nicht attraktiv, 1: Attraktiv)}
#'   \item{F800_1, ..., F800_14}{Independent variables. Main question: Wie gut passt die BKW Ihrer Meinung nach zu den folgenden Aspekten, die Ihnen bei einem Arbeitgeber wichtig sind? (1: Überhaupt nicht gut - 7: Sehr gut); F800_1: "Sicherheit und langfristige Stabilität des Arbeitgebers", ... , F800_14: "Diversität, Gleichstellung und Inklusion"}
#' }
#'
#' @family datasets
#' @examples
#' m <- stats::glm(
#'   F600 ~ F800_1 + F800_2 + F800_3,
#'   data = bkw_bin_outcome,
#'   family = stats::binomial()
#' )
#' parameters::model_parameters(m, exponentiate = TRUE)
"bkw_bin_outcome"

#' BKW Employer Brand Positioning Study Data (Binary Predictors)
#'
#' @description
#' [bkw_processed] with binary independent variables, to illustrate a key
#' driver analysis with binary predictors (e.g. aspects that apply or do not
#' apply to a brand).
#'
#' @details
#' The independent variables `F800_1` to `F800_14` were dichotomized at the
#' middle of the 7-point scale: values of 4 or higher became 1 ("Gut"),
#' values below 4 became 0 ("Nicht gut") (see `data-raw/bkw_bin.R`). The
#' dependent variable is unchanged. With binary predictors, the performance
#' of [kda_performance()] is the share of respondents who rate an aspect as
#' good.
#'
#' @format ## `bkw_bin_predictors`
#' A tibble with 1,104 rows and 15 columns:
#' \describe{
#'   \item{F600}{Dependent variable: Wie attraktiv finden Sie die BKW als Arbeitgeberin? (1: Überhaupt nicht attraktiv - 7: Sehr attraktiv)}
#'   \item{F800_1, ..., F800_14}{Independent variables. Main question: Wie gut passt die BKW Ihrer Meinung nach zu den folgenden Aspekten, die Ihnen bei einem Arbeitgeber wichtig sind? (0: Nicht gut, 1: Gut); F800_1: "Sicherheit und langfristige Stabilität des Arbeitgebers", ... , F800_14: "Diversität, Gleichstellung und Inklusion"}
#' }
#'
#' @family datasets
#' @examples
#' m <- lm(F600 ~ F800_1 + F800_2 + F800_3, data = bkw_bin_predictors)
#'
#' # Performance = share of respondents rating the aspect as good
#' kda_performance(m)$out
"bkw_bin_predictors"

#' BKW Employer Brand Positioning Study Data (Unlabelled Data)
#'
#' @description
#' Data based on [bkw_processed] with unlabelled variables.
#' The data contains no variable labels or value labels, mimicking
#' a typical dataset that a user might have read in from a .csv or .xlsx
#' file. Together with the codebook [bkw_labels], it illustrates how to label
#' such data with [dp_convert_to_labelled()].
#'
#' @details
#' The labels of [bkw_processed] were removed with [haven::zap_labels()]
#' (see `data-raw/bkw_unlabelled.R`); the values are unchanged. The data is
#' also available as .csv and .xlsx files:
#' `system.file("extdata", "bkw_unlabelled.csv", package = "YouAnalyser")`
#' and `system.file("extdata", "bkw_unlabelled.xlsx", package = "YouAnalyser")`.
#'
#' @format ## `bkw_unlabelled`
#' A tibble with 1,104 rows and 15 numeric columns:
#' \describe{
#'   \item{F600}{Dependent variable: attractiveness of the BKW as an employer (1 - 7)}
#'   \item{F800_1, ..., F800_14}{Independent variables: fit of the BKW with 14 aspects of an employer (1 - 7)}
#' }
#'
#' @family datasets
#' @examples
#' # No labels
#' sjlabelled::get_label(bkw_unlabelled$F600)
#'
#' # Add the labels from the codebook
#' bkw_relabelled <- dp_convert_to_labelled(bkw_unlabelled, codebook = bkw_labels)
#' sjlabelled::get_label(bkw_relabelled$F600)
"bkw_unlabelled"

#' BKW Employer Brand Positioning Study Data (Variable and Value Labels)
#'
#' @description
#' Codebook with the variable and value labels of [bkw_processed], in the
#' format expected by [dp_convert_to_labelled()]. It is needed to label data
#' that was read in without labels, e.g. from .csv or .xlsx files (see
#' [bkw_unlabelled]).
#'
#' @details
#' The codebook has one row per value label of each variable (15 variables
#' with 7 value labels each); the variable label is repeated in each row of a
#' variable (see `data-raw/bkw_unlabelled.R`). The same structure is used by
#' the codebook template of [dp_copy_codebook_template()]. The codebook is
#' also available as .csv and .xlsx files:
#' `system.file("extdata", "bkw_labels.csv", package = "YouAnalyser")` and
#' `system.file("extdata", "bkw_labels.xlsx", package = "YouAnalyser")`.
#'
#' @format ## `bkw_labels`
#' A tibble with 105 rows and 4 columns:
#' \describe{
#'   \item{variable}{variable name, e.g. `"F600"`}
#'   \item{variable_label}{variable label, e.g. "Wie attraktiv finden Sie die BKW als Arbeitgeberin?"}
#'   \item{value}{numeric code of the value, e.g. `1`}
#'   \item{value_label}{label of the value, e.g. "1 - Überhaupt nicht attraktiv"}
#' }
#'
#' @family datasets
#' @examples
#' # Codebook of the dependent variable
#' bkw_labels[bkw_labels$variable == "F600", ]
"bkw_labels"

#' Anonymized Random Subsample of a DEKA Study
#'
#' @description
#' Randomly subsampled data from a DEKA study, containing three variables (q120, q117, q118) related to assets and income.
#' The data only serves as illustrative example for the handling of user-defined missing values, e.g. with [dp_recode_missing()].
#'
#' @details
#' The 1,000 respondents were sampled with replacement (seed 123) from the
#' original study (see `data-raw/deka.R`), so some respondents occur more
#' than once. The variables are haven-labelled with the original variable and
#' value labels (in German).
#'
#' The missing codes are ordinary labelled values (not declared as
#' user-defined missing values) and must be recoded to `NA` before an
#' analysis:
#'
#' * 977 (`q120`) and 777 (`q117`, `q118`) = "keine Angabe" (no answer).
#' * 14 in `q118` = "habe kein persönliches Einkommen" (no personal income)
#'   is not an income category either, whereas 14 in `q120` is a valid answer
#'   ("500.000 bis unter 1 Mio. Euro"). Such codes must be recoded in the
#'   variables concerned only (see [dp_recode_missing()]).
#'
#' @format ## `deka_sample`
#' A tibble with 1,000 rows and 3 columns:
#' \describe{
#'   \item{q120}{Household financial assets (savings, shares, funds, deposits, ...); 15 categories (1: "ich habe kein Vermögen", 2: "unter 2.500 Euro", ..., 15: "1 Mio. Euro und mehr") and 977: "keine Angabe"}
#'   \item{q117}{Household net income per month; 13 categories (1: "unter EUR 500", ..., 13: "EUR 10.000 und mehr") and 777: "keine Angabe"}
#'   \item{q118}{Individual net income per month; 13 categories as in `q117`, 14: "habe kein persönliches Einkommen" and 777: "keine Angabe"}
#' }
#'
#' @family datasets
#' @examples
#' dp_inspect_codebook(deka_sample)
#'
#' # Recode "keine Angabe" to NA
#' deka_recoded <- dp_recode_missing(deka_sample, missing_values = c(777, 977))
#' colSums(is.na(deka_recoded))
"deka_sample"

#' YouGov Colors
#'
#' @description
#' A named character vector containing the official YouGov colors with their corresponding hex codes.
#' Colors were sourced from the YouGov Marketing Portal.
#' The plots of the package use these colors; use them in your own plots to
#' match the YouGov corporate design.
#'
#' @details
#' The names consist of the color and a number (e.g. "Red 1", "Red 2",
#' "Red 3"), the variants of a color. For plots that color several groups,
#' use [yougov_palette], an unnamed selection of these colors in a fixed
#' order.
#'
#' Select single colors with double brackets (`yougov_colors[["Red 1"]]`),
#' which drop the name. When passing several colors to the manual scales of
#' ggplot2, remove the names with [unname()]: ggplot2 matches named values
#' against the levels of the grouping variable.
#'
#' @format ## `yougov_colors`
#' A named character vector with 24 elements. Access each element using e.g. `yougov_colors[["Red 1"]]` to get the hex code for "Red 1".
#'
#' @family datasets
#' @examples
#' yougov_colors[["Red 1"]]
#' names(yougov_colors)
#'
#' # Show all colors
#' scales::show_col(yougov_colors)
#'
#' # Use selected colors in a plot
#' ggplot2::ggplot(mtcars, ggplot2::aes(factor(cyl), fill = factor(cyl))) +
#'   ggplot2::geom_bar() +
#'   ggplot2::scale_fill_manual(
#'     values = unname(yougov_colors[c("Red 1", "Blue 1", "Teal 1")])
#'   )
"yougov_colors"

#' YouGov Palette
#'
#' An unnamed character vector of YouGov colors (taken from [yougov_colors])
#' in a fixed order, for plots that color groups such as clusters or segments.
#' Use it wherever a palette of colors is expected, e.g. as the `palette`
#' argument of factoextra functions (instead of e.g. `"jco"`) or in
#' [ggplot2::scale_color_manual()] / [ggplot2::scale_fill_manual()].
#'
#' The vector is unnamed on purpose: named vectors are matched against the
#' group levels by ggplot2's manual scales.
#'
#' @format ## `yougov_palette`
#' An unnamed character vector with 14 hex codes, in this order: Red 1,
#' Purple 1, Blue 1, Teal 1, Yellow 1, Pink 1, Navy 1, Green 1, Lavender 1,
#' Salmon 1, Blue 2, Teal 2, Pink 2, Yellow 2 (see [yougov_colors]).
#'
#' @family datasets
#' @examples
#' yougov_palette[1:4]
"yougov_palette"

#' Synthetic CH Media Oneplus Streaming Study Data (Synthetic)
#'
#' @description
#' Synthetic data generated from the CH Media Oneplus Streaming Study conducted in 2025 (14131 Ch Media Oneplus Streaming Markenstudie 2025).
#' A Van Westendorp Price Sensitivity Meter with Newton Miller Smith Extension was performed.
#' The data includes the four basic questions (PSM, `tooCheap`, `cheap`, `tooExpensive`, `expensive`) and the two extension questions (NMS, `purchaseIntentionCheap` and `purchaseIntentionExpensive`).
#' It is the example data of the `psm_` functions.
#'
#' @details
#' The respondents were asked about the monthly price (in CHF) of a video
#' streaming service with Swiss and international content. Respondents with
#' a missing or "weiss nicht" answer to any of the six questions were
#' excluded, and the data was generated with [synthpop::syn()] (CART method,
#' seed 123) from the remaining respondents (see `data-raw/chm_synthetic.R`).
#' It reproduces the distributions of and the relationships between the
#' answers, but contains no real respondents.
#'
#' The answers are not necessarily consistent (e.g. *too cheap* higher than
#' *cheap*); use `validate = TRUE` in [psm_analysis()] to keep only the
#' respondents with consistent answers. The `weight` is a random weight
#' (normally distributed with mean 1 and SD 0.23, truncated to 0.5 to 2), not
#' a real survey weight; it serves to illustrate [psm_analysis_weighted()].
#'
#' The variables are haven-labelled with the original (German) variable
#' labels. Convert the data with [as.data.frame()] before passing it to
#' [psm_analysis()].
#'
#' @format ## `chm_synthetic`
#' A tibble with 815 rows and 8 columns:
#' \describe{
#'   \item{id}{unique identifier for each respondent, starting from 1}
#'   \item{weight}{(random) weight for each participant}
#'   \item{tooCheap}{Price in CHF per month (0 to 600). e.g., "At what price would you consider Product X to be priced so low that you would feel the quality couldn't be very good?"}
#'   \item{cheap}{Price in CHF per month (0 to 300). e.g., "At what price would you consider Product X to be a bargain - a great buy for the money?"}
#'   \item{tooExpensive}{Price in CHF per month (0 to 800). e.g., "At what price would you consider Product X to be so expensive that you would not consider buying it?"}
#'   \item{expensive}{Price in CHF per month (0 to 700). e.g., "At what price would you consider Product X starting to get expensive, so that it is not out of the question, but you would have to give some thought to buying it?"}
#'   \item{purchaseIntentionCheap}{e.g., "How likely are you to purchase Product X at \[pipe answer from cheap\]? (1: sehr unwahrscheinlich, 2: eher unwahrscheinlich, 3: vielleicht ja, vielleicht nein, 4: eher wahrscheinlich, 5: sehr wahrscheinlich)"}
#'   \item{purchaseIntentionExpensive}{e.g., "How likely are you to purchase Product X at \[pipe answer from expensive\]? (1: sehr unwahrscheinlich, 2: eher unwahrscheinlich, 3: vielleicht ja, vielleicht nein, 4: eher wahrscheinlich, 5: sehr wahrscheinlich)"}
#' }
#'
#' @family datasets
#' @examples
#' psm <- psm_analysis(
#'   data = as.data.frame(chm_synthetic),
#'   toocheap = "tooCheap",
#'   cheap = "cheap",
#'   expensive = "expensive",
#'   tooexpensive = "tooExpensive",
#'   validate = TRUE
#' )
#' summary(psm)
"chm_synthetic"

#' Synthetic Swissmilk Milch & Umwelt Study Data (Synthetic)
#'
#' @description
#' Synthetic data generated from the 2024 wave of the Swissmilk study "Milch & Umwelt" (137241 Schweizer Milchproduzenten SMP, Milch & Umwelt 2024).
#' The study includes a segmentation of respondents into four nutrition types based on 20 attitude items towards nutrition (`F50_0_1` to `F50_0_20`).
#' The data includes the original segment membership (`cluster_benchmark`), the segmentation variables, profiling variables and sociodemographics.
#' It is the example data of the `seg_` functions and of `vignette("seg")`.
#'
#' @details
#' The data was generated with [synthpop::syn()] (CART method, seed 123) from
#' the respondents of the 2024 wave (see `data-raw/sm_synthetic.R`). The
#' segment membership (`cluster_benchmark`) was synthesized first, so that all
#' other variables depend on it as in the original data. The data reproduces
#' the distributions of and the relationships between the variables, but
#' contains no real respondents.
#'
#' All "weiss nicht / keine Angabe" answers (code 99) were recoded to `NA`,
#' so the attitude items contain missing values. Prepare them for a cluster
#' analysis with [seg_prep_data()], e.g. with `missing = "mice"`. The attitude
#' items show only a weak cluster structure, which is typical for real survey
#' data; see [sim_segments] for data with a clear cluster structure. The data
#' is also available as an SPSS file:
#' `system.file("extdata", "sm_synthetic.sav", package = "YouAnalyser")`.
#'
#' @format ## `sm_synthetic`
#' A tibble (haven-labelled) with 1,401 rows and 75 columns:
#' \describe{
#'   \item{id}{unique identifier for each respondent, starting from 1}
#'   \item{weight}{survey weight}
#'   \item{cluster_benchmark}{segment membership from the original 2024 analysis (1: Ausgewogener Omnivore, 2: Nachhaltig-Ökologischer Geniesser, 3: Pragmatiker, 4: Preisbewusster Carnivore)}
#'   \item{gender}{gender (1: Männer, 2: Frauen)}
#'   \item{age}{age in years}
#'   \item{age_group}{age group (1: 16-34 Jahre, 2: 35-49 Jahre, 3: 50+ Jahre)}
#'   \item{region}{language region (1: D-CH, 2: W-CH)}
#'   \item{education}{education (1: tief, 2: mittel, 3: hoch)}
#'   \item{F50_0_1, ..., F50_0_20}{Segmentation variables. Main question: Inwiefern treffen die folgenden Aussagen auf Sie zu? (1: Stimme überhaupt nicht zu - 10: Stimme voll und ganz zu); F50_0_1: "Ich bin ein richtiger Feinschmecker und achte auf das Geschmackserlebnis beim Essen.", ..., F50_0_20: "Ich interessiere mich für die nachhaltige Ernährung."}
#'   \item{F1_0_1, ..., F1_0_10}{Consumption frequency of food groups. Main question: Wie oft essen Sie durchschnittlich die folgenden Nahrungsmittel? (1: mehrmals täglich - 10: nie); F1_0_1: "Fleisch", ..., F1_0_10: "Fleischersatzprodukte"}
#'   \item{F50c_1, ..., F50c_4}{Attitudes towards milk and dairy products (1: Stimme überhaupt nicht zu - 10: Stimme voll und ganz zu); F50c_1: "Milch und Milchprodukte sind gesund.", ..., F50c_4: "Milch und Milchprodukte verbinde ich mit Genuss."}
#'   \item{F4_1}{Ich habe mein Einkaufsverhalten in den letzten 24 Monaten verändert, indem ich heute nachhaltiger einkaufe. (1: trifft überhaupt nicht zu - 10: trifft voll und ganz zu)}
#'   \item{F40_0_x_1, ..., F40_0_x_99}{Diets followed in the household (0: No, 1: Yes), for x = 1: vegetarian, 2: vegan, 3: flexitarian, 6: lactose intolerance, 7: other food intolerances/allergies, 8: weight loss diet; suffix 1: "Befolge ich selber", 2: "Befolgt jemand anderes aus dem Haushalt", 3: "Befolgt niemand aus dem Haushalt", 99: "weiss nicht/keine Angabe"}
#'   \item{F12_0_1, ..., F12_0_7, F12_0_9}{Attitudes towards environment and climate (1: Stimme überhaupt nicht zu - 10: Stimme voll und ganz zu); F12_0_1: "Ich vertraue den Labels, welche auf den Lebensmitteln zu finden sind.", ..., F12_0_9: "Ich vertraue den Schweizer Lebensmitteln."}
#' }
#'
#' @family datasets
#' @examples
#' # Segment sizes of the original analysis
#' table(sjlabelled::as_label(sm_synthetic$cluster_benchmark))
#'
#' # Missing values in the segmentation variables
#' colSums(is.na(dplyr::select(sm_synthetic, dplyr::starts_with("F50_0_"))))
"sm_synthetic"

#' Simulated Survey Data with a Clear Segment Structure
#'
#' Simulated survey data with three well separated segments, used to
#' illustrate the segmentation functions (`seg_`) on data with a known,
#' clear cluster structure. In contrast, the attitude items of
#' [YouAnalyser::sm_synthetic] show only a weak cluster structure, which is
#' typical for real survey data.
#'
#' The data was generated as follows (see `data-raw/sim_segments.R`): each of
#' the three segments of 200 respondents has a mean profile on the 20 rating
#' items, scoring high (8) on its "own" block of items and low to medium
#' (3 to 5) on the others. Normally distributed noise (SD = 1.5) was added,
#' and the values were rounded and restricted to the rating scale from 1 to
#' 10.
#'
#' | Segment | Items 1-7 | Items 8-14 | Items 15-20 |
#' |---|---|---|---|
#' | A | 8 | 3 | 5 |
#' | B | 3 | 8 | 4 |
#' | C | 5 | 4 | 8 |
#'
#' A cluster analysis on the 20 items should recover the three segments, which
#' can be checked against the true segment membership (`segment`).
#'
#' @format ## `sim_segments`
#' A data frame (haven-labelled) with 600 rows and 22 columns:
#' \describe{
#'   \item{id}{unique identifier for each respondent, starting from 1}
#'   \item{segment}{true segment membership (1: Segment A, 2: Segment B, 3: Segment C), 200 respondents each}
#'   \item{item_1, ..., item_20}{simulated rating items (1: Strongly disagree - 10: Strongly agree); items 1-7 are high in segment A, items 8-14 in segment B and items 15-20 in segment C}
#' }
#'
#' @family datasets
#' @examples
#' \donttest{
#' prep <- seg_prep_data(
#'   sim_segments,
#'   vars = dplyr::starts_with("item_"),
#'   id = "id",
#'   verbose = FALSE
#' )
#' cl <- seg_cluster(prep, k = 3, verbose = FALSE)
#' table(cluster = cl$cluster, segment = cl$data_full$segment)
#' cl$plots$heatmap
#' }
"sim_segments"

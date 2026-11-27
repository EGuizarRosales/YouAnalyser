devtools::load_all()

library(haven)
library(tidyverse)
library(easystats)


# ---- ya_save_plot(): single plot and named lists of plots --------------------
# All files are written to Downloads/ya_save_plot_playground

dl_dir <- file.path(Sys.getenv("USERPROFILE"), "Downloads", "ya_save_plot_playground")

kda <- kda_regression(
  data = bkw_processed,
  outcome = "F600",
  predictors = paste0("F800_", 1:8),
  importance_method = "jrw",
  diagnostics = TRUE
)

# 1. Single plot (unchanged behaviour), returns NULL invisibly
ya_save_plot(
  kda$plots$ipma_scatterPlot$p,
  file.path(dl_dir, "single", "ipma_scatterPlot.jpeg"),
  width = 30,
  height = 20
)

# 2. All KDA plots (elements are list(d = ..., p = ...)): one file per plot,
# named by the list names; returns the file paths invisibly
kda_files <- ya_save_plot(kda$plots, file.path(dl_dir, "kda"), width = 30, height = 20)
kda_files

# 3. Same with kda_regression_with_imputation() (m = 5 to keep it fast)
kda_imp <- kda_regression_with_imputation(
  bkw_missings[c("F600", paste0("F800_", 1:5))],
  outcome = "F600",
  predictors = paste0("F800_", 1:5),
  imputation_args = list(m = 5, method = "pmm", seed = 123, printFlag = FALSE),
  show_progress = FALSE
)
ya_save_plot(kda_imp$plots, file.path(dl_dir, "kda_imputation"), width = 30, height = 20)

# 4. Renamed / subset list (e.g. prefix), and a list of bare plots
ya_save_plot(
  purrr::set_names(kda$plots[c("importance_barPlot", "ipma_scatterPlot")], \(x) paste0("v2_", x)),
  file.path(dl_dir, "kda_subset")
)

prep <- seg_prep_data(
  sm_synthetic,
  vars = dplyr::starts_with("F50_0_"),
  id = "id",
  missing = "mice",
  max_missing_prop = 0.2,
  verbose = FALSE
)
cl <- seg_cluster(prep, k = 4)
ya_save_plot(cl$plots, file.path(dl_dir, "seg"), width = 30, height = 20)

# 5. Mixed list: an element without a plot is skipped with a warning
ya_save_plot(
  list(ipma = kda$plots$ipma_scatterPlot, nothing = list(d = mtcars), cluster = cl$plots$cluster),
  file.path(dl_dir, "mixed")
)

# 6. Errors
try(ya_save_plot(kda$plots, file.path(dl_dir, "kda.jpeg"))) # file path for a list
try(ya_save_plot(unname(kda$plots), file.path(dl_dir, "unnamed"))) # no names
try(ya_save_plot(kda$plots$ipma_scatterPlot$p, file.path(dl_dir, "no_ext"))) # single, no .jpeg

utils::browseURL(dl_dir)


# ---- KDA: interactive workflow with missing data -----------------------------
# kda_interactive_workflow() switches to kda_regression_with_imputation()
# (m = 100, takes a few minutes) if the data has missing values.

kda_vars <- c("F600", paste0("F800_", 1:5))
kda_base <- file.path(tempdir(), "kda_playground")
dir.create(kda_base, showWarnings = FALSE)

# Helper: set up a fresh KDA project, write the data as .sav, run the workflow
run_kda_workflow <- function(data, project, preparePPTX = FALSE) {
  unlink(file.path(kda_base, project), recursive = TRUE)
  ya_setup_folder_structure(project, base_path = kda_base, template = "kda")
  path_sav <- file.path(kda_base, paste0(project, ".sav"))
  haven::write_sav(data[kda_vars], path_sav)

  old_wd <- setwd(file.path(kda_base, project))
  on.exit(setwd(old_wd))
  kda_interactive_workflow(
    path_to_data = path_sav,
    outcome = "F600",
    predictors = kda_vars[-1],
    preparePPTX = preparePPTX
  )
  utils::browseURL(file.path(kda_base, project, "03_output", "plots"))
}

# 1. Missing values (bkw_missings): info block, orange warning, imputation
run_kda_workflow(bkw_missings, "kda_missings")

# 2. One variable with > 20% missing values: additional red warning
bkw_many_missings <- bkw_missings
bkw_many_missings$F800_5[1:300] <- NA
run_kda_workflow(bkw_many_missings, "kda_many_missings")

# 3. No missing values (bkw_processed): unchanged workflow with kda_regression()
run_kda_workflow(bkw_processed, "kda_complete", preparePPTX = TRUE)


# ---- KDA: kda_regression_with_imputation() outputs ---------------------------
# Same $d / $p structure as kda_regression(); m = 5 to keep it fast

kda_imp <- kda_regression_with_imputation(
  bkw_missings[kda_vars],
  outcome = "F600",
  predictors = kda_vars[-1],
  imputation_args = list(m = 5, method = "pmm", seed = 123, printFlag = FALSE)
)

names(kda_imp$plots)
kda_imp$plots$model_forestPlot$p # pooled coefficients (Rubin's rules)
kda_imp$plots$model_forestPlot$d
kda_imp$plots$diagnostics_correlation$p # original data, pairwise deletion
kda_imp$plots$diagnostics_importance$p
kda_imp$plots$diagnostics_performance$d
kda_imp$model$parameters # pooled parameters with labels
kda_imp$model$r2 # R2 per imputed dataset
kda_imp$model$r2_aggregated # median

# R2 in the forest plot subtitle follows the aggregation function
kda_regression_with_imputation(
  bkw_missings[kda_vars],
  outcome = "F600",
  predictors = kda_vars[-1],
  imputation_args = list(m = 5, method = "pmm", seed = 123, printFlag = FALSE),
  imputation_aggregation_function = "mean",
  show_progress = FALSE
)$plots$model_forestPlot$p

# Compare with kda_regression() (listwise deletion)
kda_regression(
  bkw_missings[kda_vars],
  outcome = "F600",
  predictors = kda_vars[-1]
)$plots$model_forestPlot$p

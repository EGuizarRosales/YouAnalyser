devtools::load_all()

library(haven)
library(tidyverse)
library(easystats)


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

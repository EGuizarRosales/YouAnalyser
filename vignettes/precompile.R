# Pre-compute the long-running vignettes ---------------------------------------
#
# The vignettes "kda" and "seg" take several minutes to run. To keep
# R CMD check, devtools::install(build_vignettes = TRUE) and
# remotes::install_github(build_vignettes = TRUE) fast, their R code is run
# here, once, by the package developer: `<name>.Rmd.orig` (the source, with R
# code) is knitted into `<name>.Rmd` (plain Markdown with the printed output),
# and the figures are written to `vignettes/fig/<name>-*.png`. R CMD check then
# only renders the Markdown.
#
# Rerun this script whenever you
#   * edit `vignettes/kda.Rmd.orig` or `vignettes/seg.Rmd.orig`, or
#   * change functions whose output is shown in these vignettes.
# Never edit `vignettes/kda.Rmd` or `vignettes/seg.Rmd` by hand.
#
# Usage (from the package root, e.g. the YouAnalyser R project):
#   source("vignettes/precompile.R")      # both vignettes (~ 2.5 min)
# Once sourced, a single vignette can be re-run with:
#   precompile_vignettes("seg")
# From the terminal, the environment variable PRECOMPILE_VIGNETTES selects
# the vignettes (comma-separated), e.g.:
#   PRECOMPILE_VIGNETTES=kda Rscript -e 'source("vignettes/precompile.R")'
#
# Each vignette is knitted in a fresh background R session (callr), so the
# result is the same whether the script is run from the terminal, RStudio or
# Positron: the session in which the script is sourced (its options, loaded
# packages, graphics device and console width) does not affect the output.
#
# Afterwards, commit the `.Rmd.orig`, the generated `.Rmd` and the files in
# `vignettes/fig/` together.

precompile_vignettes <- function(vignettes = c("kda", "seg")) {
  if (!file.exists("DESCRIPTION") || !dir.exists("vignettes")) {
    stop("Run this script from the package root (the folder with DESCRIPTION).")
  }
  if (!requireNamespace("callr", quietly = TRUE)) {
    stop("Install the package 'callr' to pre-compute the vignettes.")
  }

  pkg_dir <- normalizePath(".", winslash = "/")

  for (v in vignettes) {
    src <- file.path(pkg_dir, "vignettes", paste0(v, ".Rmd.orig"))
    if (!file.exists(src)) {
      stop("Vignette source '", src, "' not found.")
    }

    # Remove the figures of the previous run, so that no outdated files remain
    unlink(Sys.glob(file.path(pkg_dir, "vignettes", "fig", paste0(v, "-*.png"))))

    message("Precomputing ", v, ".Rmd ...")
    t <- system.time(
      callr::r(
        function(pkg_dir, v) {
          # Plain console output: wrapped at 80 characters, without colours
          # and hyperlinks (which cli would otherwise add e.g. in Positron)
          options(width = 80, cli.num_colors = 1, cli.hyperlink = FALSE)

          # Use the current development version of the package.
          # `library(YouAnalyser)` in the vignettes then reuses this version
          # instead of the installed one.
          pkgload::load_all(pkg_dir, export_all = FALSE, quiet = TRUE)

          setwd(file.path(pkg_dir, "vignettes"))
          knitr::knit(
            paste0(v, ".Rmd.orig"),
            output = paste0(v, ".Rmd"),
            quiet = TRUE,
            envir = new.env()
          )
          invisible(NULL)
        },
        args = list(pkg_dir = pkg_dir, v = v),
        show = TRUE
      )
    )
    message("  done in ", round(t[["elapsed"]]), " s")
  }

  invisible(NULL)
}

precompile_vignettes(
  strsplit(Sys.getenv("PRECOMPILE_VIGNETTES", "kda,seg"), ",", fixed = TRUE)[[1]]
)

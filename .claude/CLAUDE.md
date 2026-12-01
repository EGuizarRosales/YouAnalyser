# CLAUDE.md (YouAnalyser)

## Pre-computed vignettes (kda, seg)

The vignettes `kda` and `seg` are pre-computed, because running their code takes minutes.

- **Sources:** `vignettes/kda.Rmd.orig` and `vignettes/seg.Rmd.orig`. Always edit these files.
- **Generated:** `vignettes/kda.Rmd`, `vignettes/seg.Rmd` (plain Markdown with the printed output) and `vignettes/fig/kda-*.png`, `vignettes/fig/seg-*.png`. Never edit them by hand; they are overwritten.
- **Regenerate** whenever
  - a `.Rmd.orig` file is edited, or
  - a function whose output is shown in one of these vignettes changes (in practice: any change to `kda_*` or `seg_*` functions, or to `eda_*`/`ya_*` functions used in them, that affects printed output or plots).

  From the package root:

  ```r
  source("vignettes/precompile.R")   # both vignettes, ~2.5 min
  precompile_vignettes("kda")        # once sourced: a single vignette
  ```

  From the terminal (Pandoc must be available, see below):

  ```sh
  Rscript -e 'source("vignettes/precompile.R")'                       # both
  PRECOMPILE_VIGNETTES=kda Rscript -e 'source("vignettes/precompile.R")'  # only kda
  ```

  Each vignette is knitted in a fresh background R session (`callr`), so the output is the same from the terminal, RStudio or Positron (plain text, 80 characters wide, no hyperlinks).
- **After regenerating:** check the generated `.Rmd` for unwanted output (progress bars, messages, errors, `#> Warning`); hide them with chunk options in the `.Rmd.orig` (e.g. `message = FALSE`), not by editing the `.Rmd`. Then commit the `.Rmd.orig`, the generated `.Rmd` and the changed files in `vignettes/fig/` together.
- `R CMD check` does **not** run the code of these vignettes, so regenerate them before every release.
- The vignettes `dp`, `eda` and `psm` are fast and are still knitted normally; edit their `.Rmd` directly.
- A new long-running vignette: save it as `vignettes/<name>.Rmd.orig`, add `fig.path = "fig/<name>-"` to its `knitr::opts_chunk$set()`, and add `"<name>"` to the default of `precompile_vignettes()` in `vignettes/precompile.R`.

## Checking the package

- Routine check (~2-3 min): `devtools::check(vignettes = FALSE, cran = FALSE)`.
- Full check before a release (~4 min): `devtools::check()`. It must end with 0 errors, 0 warnings, 0 notes.
- R is installed at `%LOCALAPPDATA%/Programs/R/R-4.6.1/bin/Rscript.exe` (not on `PATH`). Rscript from the terminal does not find Pandoc; set `RSTUDIO_PANDOC` to Positron's bundled copy first:

  ```sh
  export RSTUDIO_PANDOC="$(cygpath -w "$LOCALAPPDATA/Programs/Positron/resources/app/quarto/bin/tools")"
  ```

## Tests

Details in `tests/README.md`. The tests come in two tiers:

- **Fast tier (default, ~2 min):** `devtools::test()`; also run by `devtools::check()`. Keep it at about 2 minutes: small data, shared fixtures from `tests/testthat/helper-fixtures.R`.
- **Slow tier (opt-in):** tests starting with `skip_if_not_slow()` run only if `YA_SLOW_TESTS=true`, e.g. `withr::with_envvar(c(YA_SLOW_TESTS = "true"), devtools::test())`. Run it before every release.
- Explicit assertions against independent calculations only, no snapshot tests.
- In the terminal, write R calls containing `|` or `>` to a script file and run it with Rscript: the Windows shell interprets them in `Rscript -e`.

## Conventions

- Document every change in `NEWS.md` under the current development version.
- Examples must follow R CMD check conventions: fast examples run unwrapped (< 5 s), slow ones in `\donttest{}`, interactive ones with `@examplesIf interactive()`; lines at most 100 characters; files only written to `tempdir()`.
- R code must be ASCII only: write non-ASCII characters as Unicode escapes (e.g. `"R\u00b2"` instead of a literal superscript two).
- Call functions from `stats`, `utils`, `grDevices` and tidyselect with their namespace (e.g. `stats::lm()`), and declare new data-masked column names in `utils::globalVariables()` in `R/YouAnalyser-package.R`.

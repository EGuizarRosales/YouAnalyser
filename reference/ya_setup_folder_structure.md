# Set up a standardized folder structure for a project

Set up a standardized folder structure for a project, including
subfolders for input data, scripts, and output. Optionally, copy a
template script into the scripts folder and create an R project file in
the main folder. The function provides informative messages about the
created folder structure and any actions taken.

## Usage

``` r
ya_setup_folder_structure(
  folder_name,
  base_path = tcltk::tk_choose.dir(),
  template = NULL,
  make_rproj = FALSE
)
```

## Arguments

- folder_name:

  A single string specifying the name of the main folder to be created
  within the base directory. This folder will contain the standardized
  subfolder structure for organizing project files.

- base_path:

  A single string specifying the base directory where the folder
  structure should be created. Defaults to a folder chosen in a dialog
  ([`tcltk::tk_choose.dir()`](https://rdrr.io/r/tcltk/tk_choose.dir.html)).

- template:

  Optional. A single string specifying the template script to be copied
  into the scripts folder (`02_scripts`). The templates are R scripts in
  the "templates" directory of the YouAnalyser package:

  - `"kda"`: Key Driver Analysis, see
    [`vignette("kda", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/kda.md).

  - `"seg"`: Segmentation (cluster analysis) with hierarchical k-means,
    from the data preparation to the validation, interpretation and
    export of the segments and the assignment of new respondents, see
    [`vignette("seg", package = "YouAnalyser")`](https://eguizarrosales.github.io/YouAnalyser/articles/seg.md).

  Defaults to `NULL` (no template).

- make_rproj:

  Optional. A logical value indicating whether to create an R project
  file in the main folder. Defaults to FALSE.

## Value

NULL, invisibly. The function creates a standardized folder structure
for a project at the specified location and optionally copies a template
script and creates an R project file. Informative messages about the
created folder structure are printed to the console.

## Details

The following folders are created in `base_path` (existing folders and
files are kept):

    <folder_name>/
    +-- 01_input/
    |   +-- data/
    |       +-- raw/         original data, e.g. the .sav file from the field
    |       +-- processed/   cleaned and recoded data
    +-- 02_scripts/          R scripts (and the template, if chosen)
    +-- 03_output/
        +-- data/            exported data, e.g. for PowerPoint charts
        +-- plots/           saved plots, e.g. with ya_save_plot()
        +-- reports/         reports and presentations

The template script is copied into `02_scripts` as `<template>.R` (e.g.
`kda.R`); copying fails if a file of the same name already exists. The
script contains the complete analysis workflow with placeholders to
adapt (e.g. the data file and the variable names).

With `make_rproj = TRUE`, the main folder is set up as an R project with
[`usethis::create_project()`](https://usethis.r-lib.org/reference/create_package.html)
(packages usethis and rstudioapi required). In an interactive session,
the new project is then opened (in RStudio in a new session).

## See also

Other utilities:
[`ya_choose_file()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_choose_file.md),
[`ya_choose_file_path()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_choose_file_path.md),
[`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md)

## Examples

``` r
# Folder structure in a temporary directory
ya_setup_folder_structure("my_kda", base_path = tempdir(), template = "kda")
#> ✔ Folder structure created:
#> ℹ Folder tree:
#> /tmp/RtmpVC8Lek/my_kda
#> ├── 01_input
#> │   └── data
#> │       ├── processed
#> │       └── raw
#> ├── 02_scripts
#> │   └── kda.R
#> └── 03_output
#>     ├── data
#>     ├── plots
#>     └── reports
#> ℹ Open the "kda.R" template to get started:
#>   /tmp/RtmpVC8Lek/my_kda/02_scripts/kda.R

unlink(file.path(tempdir(), "my_kda"), recursive = TRUE)

if (FALSE) { # interactive()
# Segmentation project in a folder chosen in a dialog
ya_setup_folder_structure("my_segmentation", template = "seg")
}
```

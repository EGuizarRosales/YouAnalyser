# Choose a file interactively and return its path

Opens a dialog to choose an existing file and returns its full path. Use
it to choose interactively which file is read, e.g. an SPSS data file
with `haven::read_sav(ya_choose_file(), user_na = TRUE)`.

## Usage

``` r
ya_choose_file()
```

## Value

A single string: the full path of the chosen file. An error is thrown if
the dialog is cancelled.

## Details

The file is chosen with
[`tcltk::tk_choose.files()`](https://rdrr.io/r/tcltk/tk_choose.files.html),
which needs an interactive session with Tcl/Tk (included in the R
installers for Windows and macOS). The dialog may open behind other
windows. Choose a single file.

The path is normalized with
[`base::normalizePath()`](https://rdrr.io/r/base/normalizePath.html),
with forward slashes as separators (also on Windows), so it can be
pasted into a script. To make the analysis reproducible, copy the
printed path into the script instead of calling `ya_choose_file()` each
time.

## See also

Other utilities:
[`ya_choose_file_path()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_choose_file_path.md),
[`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md),
[`ya_setup_folder_structure()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_setup_folder_structure.md)

## Examples

``` r
if (FALSE) { # interactive()
file_path <- ya_choose_file()
file_path

# E.g. read the chosen SPSS file, keeping user-defined missing values
data <- haven::read_sav(file_path, user_na = TRUE)
}
```

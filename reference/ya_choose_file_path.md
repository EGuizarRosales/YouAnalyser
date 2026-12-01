# Choose a folder interactively and build a file path in it

Opens a dialog to choose an existing folder and returns the path of a
(new) file with the name `file_name` in that folder. Use it to choose
interactively where an output is saved, e.g. with
[`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md),
[`kda_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/kda_save_data_for_chart.md)
or
[`psm_save_data_for_chart()`](https://eguizarrosales.github.io/YouAnalyser/reference/psm_save_data_for_chart.md).

## Usage

``` r
ya_choose_file_path(file_name)
```

## Arguments

- file_name:

  A single string: the name of the file (including its extension, e.g.
  `"my_plot.jpeg"`), appended to the chosen folder.

## Value

A single string: the full path of the file, i.e. the chosen folder and
`file_name`. An error is thrown if the dialog is cancelled.

## Details

The folder is chosen with
[`tcltk::tk_choose.dir()`](https://rdrr.io/r/tcltk/tk_choose.dir.html),
which needs an interactive session with Tcl/Tk (included in the R
installers for Windows and macOS). The dialog may open behind other
windows. The file itself is neither created nor checked: an existing
file of the same name will be overwritten by the function that writes to
the path.

The path of the folder is normalized with
[`base::normalizePath()`](https://rdrr.io/r/base/normalizePath.html),
with forward slashes as separators (also on Windows).

## See also

Other utilities:
[`ya_choose_file()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_choose_file.md),
[`ya_save_plot()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_save_plot.md),
[`ya_setup_folder_structure()`](https://eguizarrosales.github.io/YouAnalyser/reference/ya_setup_folder_structure.md)

## Examples

``` r
if (FALSE) { # interactive()
file_path <- ya_choose_file_path("my_plot.jpeg")
file_path

p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
  ggplot2::geom_point()
ya_save_plot(p, file_path)
}
```

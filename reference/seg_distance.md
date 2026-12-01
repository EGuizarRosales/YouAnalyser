# Compute a distance matrix for cluster analysis

Thin wrapper around
[`factoextra::get_dist()`](https://rpkgs.datanovia.com/factoextra/reference/dist.html)
and [`cluster::daisy()`](https://rdrr.io/pkg/cluster/man/daisy.html)
with a common interface. Usually called via
[`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md),
but can be used on its own on already prepared (e.g. standardized) data.

## Usage

``` r
seg_distance(
  x,
  distance = "euclidean",
  distance_engine = c("auto", "get_dist", "daisy"),
  labels = NULL,
  daisy_args = list()
)
```

## Arguments

- x:

  A data frame or numeric matrix with the (prepared) clustering
  variables.

- distance:

  Distance measure, see
  [`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md).

- distance_engine:

  `"auto"`, `"get_dist"` or `"daisy"`, see
  [`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md).

- labels:

  Optional vector of labels for the observations (length `nrow(x)`),
  used as labels of the distance matrix.

- daisy_args:

  A list of further arguments passed to
  [`cluster::daisy()`](https://rdrr.io/pkg/cluster/man/daisy.html).

## Value

A distance matrix of class `dist` (for `"daisy"` additionally of class
`dissimilarity`).

## Details

The data is used as given: it is *not* rescaled (`stand = FALSE`), so
rescale variables measured on different scales first (e.g. with
[`base::scale()`](https://rdrr.io/r/base/scale.html), or use
[`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md)).
Value labels are removed, so haven-labelled variables are treated as
numeric.

With `distance_engine = "auto"`,
[`cluster::daisy()`](https://rdrr.io/pkg/cluster/man/daisy.html) is used
for `distance = "gower"` and
[`factoextra::get_dist()`](https://rpkgs.datanovia.com/factoextra/reference/dist.html)
otherwise. Missing values are only allowed with
[`cluster::daisy()`](https://rdrr.io/pkg/cluster/man/daisy.html), which
computes the dissimilarities from the pairs of values available for both
respondents. See
[`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md)
for a description of the distance measures and when to use them.

The distance matrix grows with the square of the number of respondents
(e.g. about 400 MB for 10,000 respondents).

## See also

Other data preparation:
[`seg_clustering_tendency()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_clustering_tendency.md),
[`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md)

## Examples

``` r
x <- scale(datasets::USArrests)
d <- seg_distance(x, distance = "manhattan")
as.matrix(d)[1:4, 1:4]
#>           Alabama   Alaska  Arizona Arkansas
#> Alabama  0.000000 4.237162 4.433076 2.296372
#> Alaska   4.237162 0.000000 4.460279 3.958759
#> Arizona  4.433076 4.460279 0.000000 4.709019
#> Arkansas 2.296372 3.958759 4.709019 0.000000

# Gower distance (each variable is rescaled to its range internally)
d_gower <- seg_distance(datasets::USArrests, distance = "gower")
as.matrix(d_gower)[1:4, 1:4]
#>            Alabama    Alaska   Arizona  Arkansas
#> Alabama  0.0000000 0.2641989 0.2829926 0.1505288
#> Alaska   0.2641989 0.0000000 0.2779581 0.2505456
#> Arizona  0.2829926 0.2779581 0.0000000 0.3009913
#> Arkansas 0.1505288 0.2505456 0.3009913 0.0000000

# Ordered dissimilarity matrix
factoextra::fviz_dist(d, show_labels = FALSE)

```

# Convert an existing segmentation to a cluster solution

Turns an existing cluster assignment (e.g. a segmentation from a
previous wave, or the result of another tool) into a `seg_cluster`
object with the same structure as the results of
[`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md).
This makes it possible to visualize, profile and validate it in the same
way as new solutions, and to compare them.

## Usage

``` r
seg_as_cluster(
  x,
  cluster,
  name = "external",
  relabel = FALSE,
  plots = TRUE,
  cluster_plot_args = list(),
  centers_args = list(),
  heatmap_n = 200,
  seed = 123,
  verbose = TRUE
)
```

## Arguments

- x:

  The output of
  [`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md)
  (recommended), or a data frame or numeric matrix with already prepared
  clustering variables (no missing values).

- cluster:

  The cluster assignment: either a vector with one value per respondent
  in the prepared data, or a single string naming a column of the
  original data (`x$data_full`, e.g. `"cluster_benchmark"`).

- name:

  Name of the solution (stored as `method`). Defaults to `"external"`.

- relabel:

  Logical. Whether to renumber the clusters by size (1 = largest).
  Defaults to `FALSE`, which keeps the original codes; their value
  labels (if any) are kept in `cluster_labels`.

- plots:

  Logical. Whether to create the plots. Defaults to `TRUE`.

- cluster_plot_args:

  A list of arguments passed to
  [`factoextra::fviz_cluster()`](https://rpkgs.datanovia.com/factoextra/reference/fviz_cluster.html),
  overriding the defaults (see
  [`seg_plot_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_cluster.md)),
  e.g. `list(ellipse.type = "convex")`.

- centers_args:

  A list of arguments passed to
  [`seg_plot_centers()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_centers.md),
  overriding the defaults, e.g.
  `list(type = "bars", scale = "original")`.

- heatmap_n:

  Number of respondents randomly sampled for the heatmap. Defaults to
  200.

- seed:

  Random seed. The global random seed is left untouched. Defaults to
  123.

- verbose:

  Logical. Whether to print the results. Defaults to `TRUE`.

## Value

For a single number of clusters, an object of class `seg_cluster`, a
list with the elements:

- `method`, `family`: the clustering method and its family.

- `k`: the requested number of clusters (`NA` for density-based
  methods).

- `k_found`: the number of clusters found (excluding noise).

- `cluster`: integer vector with the cluster of each respondent (0 =
  noise), in the order of the prepared data.

- `membership`: matrix with the membership degrees (fuzzy) or
  probabilities (model-based) of each respondent in each cluster, `NULL`
  for the other methods.

- `sizes`: tibble with the size and share of each cluster.

- `centers`: tibble with the mean of each clustering variable per
  cluster.

- `assignment`: tibble with the respondent identifier, the cluster and
  method-specific information (e.g. the highest membership degree).

- `data`, `data_full`, `dist`: the prepared clustering variables, the
  original data of the retained respondents and the distance matrix (if
  available), as passed on from
  [`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md).

- `fit`: the result of the underlying clustering function.

- `tree`: the hierarchical tree (class `hclust`) for hierarchical
  methods and hierarchical k-means, otherwise `NULL`.

- `cluster_map`: named integer vector mapping the cluster codes of `fit`
  (names) to the renumbered codes, `NULL` if not renumbered.

- `prep`: the preparation settings of
  [`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md)
  (variables, missing values, rescaling parameters), used to prepare new
  respondents in
  [`predict.seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/predict.seg_cluster.md).

- `plots`: list of plots (see "Visualizations").

- `settings`: list of the settings used.

For several numbers of clusters, an object of class `seg_cluster_set`, a
list with the elements `solutions` (named list of `seg_cluster` objects,
e.g. `solutions$k4`), `summary` (tibble with the cluster sizes per
solution), `plot` (the cluster plots of all solutions combined) and
`method`.

## Details

The cluster assignment must refer to the respondents retained by
[`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md),
in the same order (`x$data_full` contains exactly these respondents).
Passing the name of a column of the original data is therefore the
safest way. The assignment must not contain missing values; respondents
without a segment have to be removed before
[`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md).

No clustering is done: the cluster sizes, centers and plots are computed
for the given assignment on the prepared clustering variables. These can
differ from the variables or the preparation used for the original
segmentation, so the results show how the existing segments look *on the
current variables*. Assess their separation with
[`seg_validation()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_validation.md)
and compare them with new solutions with
[`seg_agreement()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_agreement.md).

The original codes are kept as cluster numbers (unless
`relabel = TRUE`), and their value labels (e.g. segment names from an
SPSS file) are kept in `cluster_labels`. A code 0 is treated as noise
(as for density-based clustering) and not counted as a cluster.

## See also

Other clustering:
[`predict.seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/predict.seg_cluster.md),
[`seg_agreement()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_agreement.md),
[`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md),
[`seg_cluster_density()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_density.md),
[`seg_cluster_fuzzy()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_fuzzy.md),
[`seg_cluster_hierarchical()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_hierarchical.md),
[`seg_cluster_hkmeans()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_hkmeans.md),
[`seg_cluster_model()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_model.md),
[`seg_cluster_partitioning()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_partitioning.md),
[`seg_dbscan_eps()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_dbscan_eps.md),
[`seg_plot_centers()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_centers.md),
[`seg_plot_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_cluster.md),
[`seg_plot_dend()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_dend.md),
[`seg_plot_heatmap()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_heatmap.md)

## Examples

``` r
# \donttest{
prep <- seg_prep_data(
  sm_synthetic,
  vars = dplyr::starts_with("F50_0_"),
  missing = "mice",
  max_missing_prop = 0.2,
  verbose = FALSE
)
benchmark <- seg_as_cluster(prep, "cluster_benchmark", name = "benchmark 2024")
#> 
#> ── Cluster solution: benchmark 2024, k = 4 ──
#> 
#> • Cluster 1 (Ausgewogener Omnivore): n = 389 (28%)
#> • Cluster 2 (Nachhaltig-Ökologischer Geniesser): n = 367 (27%)
#> • Cluster 3 (Pragmatiker): n = 361 (26%)
#> • Cluster 4 (Preisbewusster Carnivore): n = 254 (19%)
#> Plots: `$plots$cluster`, `$plots$heatmap`, and `$plots$centers`
benchmark$sizes
#> # A tibble: 4 × 3
#>   cluster     n share
#>     <int> <int> <dbl>
#> 1       1   389 0.284
#> 2       2   367 0.268
#> 3       3   361 0.263
#> 4       4   254 0.185
# }
```

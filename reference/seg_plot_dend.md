# Plot the dendrogram of a hierarchical cluster solution

Plots the dendrogram of hierarchical clustering or hierarchical k-means
with
[`factoextra::fviz_dend()`](https://rpkgs.datanovia.com/factoextra/reference/fviz_dend.html),
colored by cluster. The dendrogram shows how the respondents are merged
into clusters and helps to choose the number of clusters: long vertical
branches above the cut indicate well separated clusters. It is also part
of the results of the hierarchical clustering functions (`$plots$dend`).

## Usage

``` r
seg_plot_dend(object, max_leaves = 100, ...)
```

## Arguments

- object:

  A `seg_cluster` object, e.g. from
  [`seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster.md).

- max_leaves:

  Maximum number of leaves shown. Defaults to 100.

- ...:

  Arguments passed to
  [`factoextra::fviz_dend()`](https://rpkgs.datanovia.com/factoextra/reference/fviz_dend.html),
  overriding the defaults, e.g. `type = "phylogenic"` or
  `type = "circular"`, `rect = TRUE` or `horiz = TRUE`.

## Value

A ggplot object, or `NULL` (with a message) for solutions without a
tree.

## Details

Dendrograms of all respondents are slow to draw and unreadable for large
samples. Therefore, only the upper part of the tree is plotted, with
`max_leaves` leaves (each leaf being a small group of respondents). The
structure of the upper part, which determines the clusters, is
unchanged. The colors show the clusters of the solution (for
hierarchical k-means: the final cluster of most members of each branch).

A dendrogram is only available for solutions with a tree: hierarchical
clustering
([`seg_cluster_hierarchical()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_hierarchical.md))
and hierarchical k-means
([`seg_cluster_hkmeans()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_cluster_hkmeans.md)).
For other solutions, `NULL` is returned with a message.

## See also

Other clustering:
[`predict.seg_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/predict.seg_cluster.md),
[`seg_agreement()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_agreement.md),
[`seg_as_cluster()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_as_cluster.md),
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
[`seg_plot_heatmap()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_plot_heatmap.md)

## Examples

``` r
# \donttest{
prep <- seg_prep_data(
  sim_segments,
  vars = dplyr::starts_with("item_"),
  id = "id",
  verbose = FALSE
)
cl <- seg_cluster(prep, k = 3, plots = FALSE, verbose = FALSE)
seg_plot_dend(cl)


# Fewer leaves, with rectangles around the clusters
seg_plot_dend(cl, max_leaves = 30, rect = TRUE)

# }
```

# seg_cluster(), the method-specific functions, seg_as_cluster(),
# seg_dbscan_eps(), the plots and the print methods

prep <- fixture_seg_prep_mean()
n <- nrow(prep$data)

fit <- function(method, k = 3, ...) {
  seg_cluster(prep, method, k = k, ..., plots = FALSE, verbose = FALSE)
}

# Properties every cluster solution must have
expect_valid_solution <- function(cl, k, info = NULL) {
  expect_s3_class(cl, "seg_cluster")
  expect_length(cl$cluster, n)
  expect_setequal(unique(cl$cluster), seq_len(k))
  expect_equal(cl$k_found, k, info = info)
  # Sizes: sum to n, numbered by size (largest first)
  expect_equal(sum(cl$sizes$n), n, info = info)
  expect_equal(sum(cl$sizes$share), 1, info = info)
  expect_equal(cl$sizes$n, as.vector(table(cl$cluster)[as.character(cl$sizes$cluster)]), info = info)
  expect_false(is.unsorted(rev(cl$sizes$n)), info = info)
  # Assignment of the respondents (ids of the prepared data)
  expect_equal(cl$assignment$id, prep$data_full$id, ignore_attr = TRUE, info = info)
  expect_equal(cl$assignment$cluster, cl$cluster, info = info)
  # Centers: means of the clustering variables per cluster
  centers <- tibble::as_tibble(prep$data) |>
    dplyr::mutate(cluster = cl$cluster) |>
    dplyr::summarise(dplyr::across(dplyr::everything(), mean), .by = "cluster") |>
    dplyr::arrange(.data$cluster)
  expect_equal(cl$centers, centers, ignore_attr = TRUE, info = info)
  # Membership probabilities (fuzzy and model-based clustering)
  if (!is.null(cl$membership)) {
    expect_equal(unname(rowSums(cl$membership)), rep(1, n), info = info)
    expect_equal(max.col(cl$membership, ties.method = "first"), cl$cluster, info = info)
  }
}


# Methods ----------------------------------------------------------------------

test_that("all methods with k return valid solutions", {
  for (m in c("kmeans", "hkmeans", "pam", "agnes", "diana", "fuzzy")) {
    cl <- fit(m)
    expect_valid_solution(cl, 3, info = m)
    expect_equal(cl$method, m)
  }
  skip_if_not_installed("mclust")
  expect_valid_solution(fit("mclust"), 3, info = "mclust")
})

test_that("seg_cluster() calls the method-specific functions", {
  expect_equal(
    fit("kmeans")$cluster,
    seg_cluster_partitioning(prep, k = 3, method = "kmeans", plots = FALSE, verbose = FALSE)$cluster
  )
  expect_equal(
    fit("agnes", linkage = "average")$cluster,
    seg_cluster_hierarchical(
      prep, k = 3, method = "agnes", linkage = "average", plots = FALSE, verbose = FALSE
    )$cluster
  )
  expect_equal(
    fit("hkmeans")$cluster,
    seg_cluster_hkmeans(prep, k = 3, plots = FALSE, verbose = FALSE)$cluster
  )
  expect_equal(
    fit("fuzzy")$cluster,
    seg_cluster_fuzzy(prep, k = 3, plots = FALSE, verbose = FALSE)$cluster
  )
})

test_that("k-means equals stats::kmeans() up to the numbering of the clusters", {
  cl <- fit("kmeans")
  km <- withr::with_seed(123, stats::kmeans(prep$data, centers = 3, nstart = 25, iter.max = 50))
  expect_equal(seg_compare_clusters(cl$cluster, km$cluster)$agreement, 1)
})

test_that("PAM equals cluster::pam() up to the numbering of the clusters", {
  cl <- fit("pam")
  pm <- cluster::pam(prep$dist, k = 3, diss = TRUE)
  expect_equal(seg_compare_clusters(cl$cluster, pm$clustering)$agreement, 1)
})

test_that("results are reproducible with the seed", {
  expect_identical(fit("kmeans")$cluster, fit("kmeans")$cluster)
  expect_identical(fit("fuzzy")$cluster, fit("fuzzy")$cluster)
})

test_that("several k give a set of solutions", {
  set <- seg_cluster(prep, "kmeans", k = 2:4, plots = FALSE, verbose = FALSE)
  expect_s3_class(set, "seg_cluster_set")
  expect_named(set$solutions, c("k2", "k3", "k4"))
  expect_equal(set$summary$k, 2:4)
  expect_equal(set$summary$k_found, 2:4)
  expect_equal(set$solutions$k3$cluster, fit("kmeans")$cluster)
  expect_equal(set$summary$smallest_share[2], min(fit("kmeans")$sizes$share))
})

test_that("density-based methods find the simulated segments", {
  skip_if_not_installed("dbscan")
  sim <- seg_prep_data(sim_segments, vars = dplyr::starts_with("item_"), id = "id", verbose = FALSE)
  for (m in c("dbscan", "hdbscan")) {
    cl <- suppressWarnings(seg_cluster(sim, m, plots = FALSE, verbose = FALSE))
    expect_s3_class(cl, "seg_cluster")
    expect_true(is.na(cl$k), info = m)
    expect_gte(cl$k_found, 2)
    expect_equal(sum(cl$sizes$n), nrow(sim$data), info = m)
  }

  eps <- seg_dbscan_eps(sim)
  expect_named(eps, c("eps", "min_pts", "knn", "plot"))
  expect_gt(eps$eps, 0)
  expect_s3_class(eps$plot, "ggplot")
})

test_that("invalid input is rejected", {
  expect_error(fit("nope"))
  # k: integers from 1 to n - 1
  expect_error(fit("kmeans", k = 0), "integers between 1")
  expect_error(fit("kmeans", k = 2.5), "integers between 1")
  expect_error(fit("kmeans", k = n), "integers between 1")
  expect_error(seg_cluster(list(), "kmeans", k = 3, verbose = FALSE))
})


# Existing segmentations -------------------------------------------------------

test_that("seg_as_cluster() converts a column with its labels", {
  bm <- seg_as_cluster(prep, "cluster_benchmark", plots = FALSE, verbose = FALSE)
  expect_s3_class(bm, "seg_cluster")
  expect_equal(sum(bm$sizes$n), n)
  expect_equal(
    unname(sort(bm$cluster_labels)),
    sort(unname(names(attr(prep$data_full$cluster_benchmark, "labels"))))
  )
})

test_that("seg_as_cluster() keeps the numbers of a vector unless relabelled", {
  x <- rep_len(c(3, 1, 2, 2), n)
  kept <- seg_as_cluster(prep, x, relabel = FALSE, plots = FALSE, verbose = FALSE)
  expect_equal(kept$cluster, as.integer(x))
  relabelled <- seg_as_cluster(prep, x, relabel = TRUE, plots = FALSE, verbose = FALSE)
  # Cluster 2 is the largest
  expect_equal(relabelled$cluster[x == 2][1], 1L)
  expect_error(seg_as_cluster(prep, x[-1], plots = FALSE, verbose = FALSE))
})


# Plots and printing -----------------------------------------------------------

test_that("solutions get their plots", {
  cl <- seg_cluster(prep, "agnes", k = 3, heatmap_n = 50, verbose = FALSE)
  expect_true(all(c("cluster", "heatmap", "centers") %in% names(cl$plots)))
  for (p in cl$plots) {
    expect_true(ggplot2::is_ggplot(p))
  }
})

test_that("the plot functions return ggplots", {
  cl <- fit("agnes")
  expect_true(ggplot2::is_ggplot(seg_plot_cluster(cl)))
  expect_true(ggplot2::is_ggplot(seg_plot_dend(cl, max_leaves = 30)))
  expect_true(ggplot2::is_ggplot(seg_plot_heatmap(cl, n = 50)))
  expect_true(ggplot2::is_ggplot(seg_plot_heatmap(cl, n = 50, row_order = "dendrogram")))
  expect_true(ggplot2::is_ggplot(seg_plot_silhouette(cl)))
})

test_that("the print methods list the clusters", {
  msgs <- testthat::capture_messages(print(fit("kmeans")))
  expect_true(any(grepl("Cluster 1: n = ", msgs)))
  set <- seg_cluster(prep, "kmeans", k = 2:3, plots = FALSE, verbose = FALSE)
  expect_no_error(utils::capture.output(suppressMessages(print(set))))
})

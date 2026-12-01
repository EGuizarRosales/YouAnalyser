# seg_validation(), seg_optimal_clusters() and the seg_nbclust_*() functions,
# seg_compare_algorithms()

prep <- fixture_seg_prep_mean()
n <- nrow(prep$data)
cl <- seg_cluster(prep, "kmeans", k = 3, plots = FALSE, verbose = FALSE)


# Validation -------------------------------------------------------------------

test_that("internal measures equal those of cluster and fpc", {
  v <- seg_validation(cl, verbose = FALSE)
  expect_s3_class(v, "seg_validation")
  s <- v$summary
  expect_equal(s$n, n)
  expect_equal(s$k, 3)

  sil <- cluster::silhouette(cl$cluster, prep$dist)
  expect_equal(s$silhouette, mean(sil[, "sil_width"]))
  expect_equal(s$negative_silhouette, mean(sil[, "sil_width"] < 0))
  expect_equal(s$smallest_share, min(cl$sizes$share))

  stats <- fpc::cluster.stats(prep$dist, cl$cluster)
  expect_equal(s$dunn, stats$dunn)
  expect_equal(v$statistics$ch, stats$ch)

  # Silhouette per respondent and per cluster
  sil_tbl <- v$silhouette[[1]]
  expect_equal(sil_tbl$sil_width, unname(sil[, "sil_width"]))
  cs <- v$cluster_silhouette
  expect_equal(cs$n, cl$sizes$n[order(cl$sizes$cluster)])
  expect_equal(
    cs$avg_width,
    as.vector(tapply(sil[, "sil_width"], cl$cluster, mean))
  )
})

test_that("external validation compares with a reference grouping", {
  v <- seg_validation(cl, external = "cluster_benchmark", verbose = FALSE)
  ref <- as.integer(prep$data_full$cluster_benchmark)
  stats <- fpc::cluster.stats(prep$dist, cl$cluster, alt.clustering = ref, compareonly = TRUE)
  expect_equal(v$summary$corrected_rand, stats$corrected.rand)
  expect_equal(v$summary$vi, stats$vi)
  ct <- v$crosstabs[[1]]
  expect_equal(sum(ct), n)

  # The same with a vector and with a cluster solution
  v_vec <- seg_validation(cl, external = ref, verbose = FALSE)
  expect_equal(v_vec$summary$corrected_rand, stats$corrected.rand)
  bm <- seg_as_cluster(prep, "cluster_benchmark", plots = FALSE, verbose = FALSE)
  v_cl <- seg_validation(cl, external = bm, verbose = FALSE)
  expect_equal(v_cl$summary$corrected_rand, stats$corrected.rand)

  expect_error(seg_validation(cl, external = ref[-1], verbose = FALSE), "one value per respondent")
})

test_that("several solutions are validated together", {
  set <- seg_cluster(prep, "kmeans", k = 2:4, plots = FALSE, verbose = FALSE)
  v <- seg_validation(set, silhouette_plots = FALSE, verbose = FALSE)
  expect_equal(v$summary$k, 2:4)
  expect_equal(v$summary$silhouette[2], seg_validation(cl, verbose = FALSE)$summary$silhouette)
  expect_true(ggplot2::is_ggplot(v$plot))
})

test_that("small clusters are flagged", {
  v <- seg_validation(cl, min_cluster_share = 0.5, verbose = FALSE)
  expect_true(v$summary$too_small)
  expect_false(seg_validation(cl, min_cluster_share = 0.01, verbose = FALSE)$summary$too_small)
})

test_that("the print method reports the validation", {
  v <- seg_validation(cl, verbose = FALSE)
  msgs <- testthat::capture_messages(print(v))
  expect_true(any(grepl("silhouette", msgs)))
})


# Number of clusters -----------------------------------------------------------

test_that("the within-cluster sum of squares starts at the total sum of squares", {
  wss <- seg_nbclust_wss(prep, k_max = 5)
  expect_equal(wss$values$k, 1:5)
  # z-scaled data: total sum of squares = (n - 1) * number of variables
  expect_equal(wss$values$wss[1], (n - 1) * ncol(prep$data))
  expect_false(is.unsorted(rev(wss$values$wss)))
  expect_true(wss$optimal_k %in% 2:5)
  expect_true(ggplot2::is_ggplot(wss$plot))
})

test_that("the silhouette criterion chooses the k with the highest silhouette", {
  sil <- seg_nbclust_silhouette(prep, k_max = 5)
  expect_equal(sil$values$k, 2:5)
  expect_equal(sil$optimal_k, sil$values$k[which.max(sil$values$silhouette)])
  km3 <- withr::with_seed(123, stats::kmeans(prep$data, centers = 3, nstart = 25))
  expect_equal(
    sil$values$silhouette[sil$values$k == 3],
    mean(cluster::silhouette(km3$cluster, prep$dist)[, "sil_width"])
  )
})

test_that("seg_optimal_clusters() combines the criteria", {
  opt <- seg_optimal_clusters(prep, methods = c("wss", "silhouette"), k_max = 5, verbose = FALSE)
  expect_s3_class(opt, "seg_optimal")
  expect_equal(opt$summary$method, c("wss", "silhouette"))
  expect_equal(opt$summary$optimal_k[2], seg_nbclust_silhouette(prep, k_max = 5)$optimal_k)
  expect_named(opt$plots, c("wss", "silhouette"))
})

test_that("hierarchical clustering and PAM can be used to choose k", {
  for (m in c("hclust", "pam")) {
    wss <- seg_nbclust_wss(prep, cluster_method = m, k_max = 4)
    expect_equal(wss$values$wss[1], (n - 1) * ncol(prep$data), info = m)
    expect_true(wss$optimal_k %in% 2:4, info = m)
    sil <- seg_nbclust_silhouette(prep, cluster_method = m, k_max = 4)
    expect_equal(sil$optimal_k, sil$values$k[which.max(sil$values$silhouette)], info = m)
  }
  # Ward clustering: the WSS of k = 3 equals the WSS of cutree(hclust())
  hc <- stats::hclust(prep$dist, method = "ward.D2")
  groups <- stats::cutree(hc, 3)
  wss_3 <- sum(vapply(
    split(as.data.frame(prep$data), groups),
    \(g) sum(scale(g, scale = FALSE)^2),
    numeric(1)
  ))
  expect_equal(seg_nbclust_wss(prep, cluster_method = "hclust", k_max = 4)$values$wss[3], wss_3)
})

test_that("the print methods summarize the number of clusters", {
  opt <- seg_optimal_clusters(prep, methods = c("wss", "silhouette"), k_max = 4, verbose = FALSE)
  msgs <- paste(testthat::capture_messages(print(opt)), collapse = "")
  expect_match(msgs, "silhouette")
  ca <- seg_compare_algorithms(prep, cl_methods = c("kmeans", "pam"), k = 2:3, verbose = FALSE)
  msgs_ca <- paste(testthat::capture_messages(print(ca)), collapse = "")
  expect_match(msgs_ca, "Silhouette")
})

test_that("gap statistic and NbClust indices work with small settings", {
  gap <- seg_nbclust_gap(prep, k_max = 4, nboot = 5)
  expect_true(gap$optimal_k %in% 1:4)
  ind <- seg_nbclust_indices(prep, k_max = 4, index = "ch")
  expect_true(ind$optimal_k %in% 2:4)
})

test_that("seg_optimal_clusters() with the default settings (slow)", {
  skip_if_not_slow()
  opt <- seg_optimal_clusters(prep, verbose = FALSE)
  expect_equal(opt$summary$method, c("wss", "silhouette", "gap_stat", "nbclust"))
  expect_true(all(opt$summary$optimal_k %in% 1:10))
})


# Comparison of algorithms -----------------------------------------------------

test_that("seg_compare_algorithms() compares methods and k", {
  ca <- seg_compare_algorithms(prep, cl_methods = c("kmeans", "pam"), k = 2:3, verbose = FALSE)
  expect_s3_class(ca, "seg_algorithms")
  m <- ca$measures
  expect_setequal(unique(as.character(m$method)), c("kmeans", "pam"))
  expect_setequal(unique(m$k), 2:3)

  # Cluster sizes add up to n for each method and k
  totals <- ca$cluster_sizes |>
    dplyr::summarise(n = sum(.data$n), share = sum(.data$share), .by = c("method", "k"))
  expect_equal(totals$n, rep(n, 4))
  expect_equal(totals$share, rep(1, 4))

  # The optimal solution of each measure has its best value
  for (i in seq_len(nrow(ca$optimal))) {
    row <- ca$optimal[i, ]
    values <- m$value[m$measure == row$measure]
    best <- if (row$better == "higher") max(values) else min(values)
    expect_equal(row$score, best, info = as.character(row$measure))
  }
})

test_that("seg_compare_algorithms() with the default settings (slow)", {
  skip_if_not_slow()
  ca <- seg_compare_algorithms(prep, verbose = FALSE)
  expect_setequal(unique(ca$measures$k), 2:6)
})

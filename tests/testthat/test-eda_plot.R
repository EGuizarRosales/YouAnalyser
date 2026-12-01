# eda_plot() and eda_plot_detail()

d_eda <- sm_synthetic[1:600, ]
items <- c("F50_0_1", "F50_0_2")

# Bar plots of means ------------------------------------------------------------

test_that("numeric variables are shown as bars of their means", {
  # No warnings (e.g. deprecated dplyr::case_when() with a scalar condition)
  expect_no_warning(p <- eda_plot(d_eda, dplyr::all_of(items), group = "region"))
  expect_s3_class(p, "ggplot")
  ed <- eda_describe(d_eda, dplyr::all_of(items), group = "region")$numeric
  d <- p$data
  expect_equal(nrow(d), nrow(ed))
  got <- d$mean[match(paste(ed$variable, ed$group), paste(d$variable, d$group))]
  expect_equal(got, ed$mean)
  # Default error bars: confidence interval
  expect_equal(d$lo, d$ci_low)
  expect_equal(d$hi, d$ci_high)
  expect_match(p$labels$y, "95% confidence interval")
})

test_that("the error bars can be changed or removed", {
  d_sd <- eda_plot(d_eda, F50_0_1, error = "sd")$data
  expect_equal(d_sd$hi - d_sd$mean, d_sd$sd)
  d_se <- eda_plot(d_eda, F50_0_1, error = "se")$data
  expect_equal(d_se$mean - d_se$lo, d_se$se)

  p_none <- eda_plot(d_eda, F50_0_1, error = "none")
  expect_equal(p_none$data$lo, p_none$data$mean)
  geoms <- purrr::map_chr(p_none$layers, \(l) class(l$geom)[1])
  expect_false("GeomErrorbar" %in% geoms)
  expect_equal(p_none$labels$y, "Mean")
})

test_that("horizontal plots are flipped, vertical plots are not", {
  expect_s3_class(eda_plot(d_eda, F50_0_1)$coordinates, "CoordFlip")
  expect_false(inherits(eda_plot(d_eda, F50_0_1, orientation = "vertical")$coordinates, "CoordFlip"))
})

test_that("axis labels use the variable labels or names", {
  p_name <- eda_plot(d_eda, dplyr::all_of(items), axis_labels = "name", orientation = "vertical")
  expect_equal(levels(p_name$data$x), items)
  p_label <- eda_plot(
    d_eda, dplyr::all_of(items), axis_labels = "label", label_width = 1000, orientation = "vertical"
  )
  expect_equal(levels(p_label$data$x), unname(sjlabelled::get_label(d_eda[items])))
})

test_that("the total, facets, title and the weight caption are added", {
  p <- eda_plot(
    d_eda, F50_0_1,
    group = "region", weight = "weight", total = TRUE, facet = TRUE, title = "My title"
  )
  expect_true("Total" %in% p$data$group)
  expect_s3_class(p$facet, "FacetWrap")
  expect_equal(p$labels$title, "My title")
  expect_equal(p$labels$caption, "Weighted by weight.")
})

test_that("significance markers follow the comparisons", {
  p <- eda_plot(d_eda, dplyr::all_of(items), group = "age_group", show_sig = TRUE)
  expect_true("sig" %in% names(p$data))
  expect_match(p$labels$subtitle, "Holm-adjusted")

  pw <- eda_test(d_eda, dplyr::all_of(items), group = "age_group")$pairwise
  sig <- pw[pw$p_adj < 0.05, ]
  marked <- p$data[!is.na(p$data$sig), ]
  expect_setequal(
    paste(marked$variable, marked$group, marked$sig),
    paste(sig$variable, sig$group1, sig$direction)
  )

  # Pairwise comparisons: letters of the groups
  p_groups <- eda_plot(
    d_eda, dplyr::all_of(items),
    group = "age_group", show_sig = TRUE, reference = "groups"
  )
  expect_match(p_groups$labels$subtitle, "Letters")
})

test_that("significance markers need a grouping variable", {
  expect_message(p <- eda_plot(d_eda, F50_0_1, show_sig = TRUE), "requires a grouping variable")
  expect_false("sig" %in% names(p$data))
})


# Box plots and stacked bars ---------------------------------------------------

test_that("box plots show the numeric variables", {
  p <- eda_plot(d_eda, F50_0_1, group = "region", type = "box")
  geoms <- purrr::map_chr(p$layers, \(l) class(l$geom)[1])
  expect_true(any(grepl("Box", geoms)))
})

test_that("categorical variables are shown as stacked percentages", {
  p <- eda_plot(d_eda, c(gender, age_group))
  expect_s3_class(p, "ggplot")
  expect_equal(p$labels$y, "Percent")
  sums <- p$data |>
    dplyr::summarise(total = sum(.data$percent), .by = "variable")
  expect_equal(sums$total, c(100, 100))

  p_group <- eda_plot(d_eda, gender, group = "region")
  expect_s3_class(p_group$facet, "FacetWrap")
})

test_that("mixed variables are shown as distributions, with a message", {
  expect_message(p <- eda_plot(d_eda, c(F50_0_1, gender)), "categorical")
  expect_true("percent" %in% names(p$data))
  expect_no_message(p_bar <- eda_plot(d_eda, c(F50_0_1, gender), type = "bar"))
  expect_true("mean" %in% names(p_bar$data))
})

test_that("invalid arguments are rejected", {
  expect_error(eda_plot(d_eda, F50_0_1, type = "pie"))
  expect_error(eda_plot(d_eda, F50_0_1, error = "nope"))
  expect_error(eda_plot(d_eda, F50_0_1, group = "nope"), "name of a column")
})


# Detailed plot ----------------------------------------------------------------

test_that("eda_plot_detail() returns a ggstatsplot plot", {
  skip_if_not_installed("ggstatsplot")
  p <- eda_plot_detail(d_eda[1:200, ], "F50_0_1", "region")
  expect_s3_class(p, "ggplot")
  # Without weight: the Bayes factor in the caption (an expression)
  expect_false(is.character(p$labels$caption))

  # With weight: the caption notes that the plot is unweighted, also when
  # ggstatsplot shows test results (numeric and categorical variables)
  p_w <- eda_plot_detail(d_eda[1:200, ], "F50_0_1", "region", weight = "weight")
  expect_match(p_w$labels$caption, "Unweighted")
  p_cat <- eda_plot_detail(d_eda[1:200, ], "gender", "region", weight = "weight")
  expect_match(p_cat$labels$caption, "Unweighted")
  expect_error(eda_plot_detail(d_eda, "nope", "region"), "names of columns")
})

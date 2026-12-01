# psm_design_for_weighted(), psm_plot(), psm_save_data_for_chart() and
# psm_copy_pptx_template()

d_psm <- as.data.frame(chm_synthetic)

run_psm <- function(nms = FALSE) {
  args <- list(
    data = d_psm,
    toocheap = "tooCheap",
    cheap = "cheap",
    expensive = "expensive",
    tooexpensive = "tooExpensive"
  )
  if (nms) {
    args$pi_cheap <- "purchaseIntentionCheap"
    args$pi_expensive <- "purchaseIntentionExpensive"
  }
  do.call(psm_analysis, args)
}
psm <- run_psm()
psm_nms <- run_psm(nms = TRUE)

price_points <- function(x) {
  c(x$idp, x$opp, x$pricerange_lower, x$pricerange_upper)
}


# Weighted analysis ------------------------------------------------------------

test_that("psm_design_for_weighted() uses the weights of the column", {
  design <- psm_design_for_weighted(d_psm, "weight")
  expect_s3_class(design, "survey.design")
  expect_equal(unname(stats::weights(design)), d_psm$weight)
  expect_equal(nrow(design$variables), nrow(d_psm))
})

test_that("equal weights reproduce the unweighted analysis", {
  d <- d_psm
  d$w <- 1
  psm_w <- psm_analysis_weighted(
    toocheap = "tooCheap",
    cheap = "cheap",
    expensive = "expensive",
    tooexpensive = "tooExpensive",
    design = psm_design_for_weighted(d, "w")
  )
  expect_true(psm_w$weighted)
  expect_equal(price_points(psm_w), price_points(psm))
})

test_that("unequal weights change the price points", {
  psm_w <- psm_analysis_weighted(
    toocheap = "tooCheap",
    cheap = "cheap",
    expensive = "expensive",
    tooexpensive = "tooExpensive",
    design = psm_design_for_weighted(d_psm, "weight")
  )
  expect_false(isTRUE(all.equal(price_points(psm_w), price_points(psm))))
})


# Plots ------------------------------------------------------------------------

test_that("psm_plot() shows the four curves and the price points", {
  plots <- psm_plot(psm)
  expect_named(plots, c("psm", "nms_reach", "nms_revenue"))
  expect_s3_class(plots$psm, "ggplot")
  expect_null(plots$nms_reach)
  expect_null(plots$nms_revenue)

  # Layer 1: acceptable price range; layers 2 to 5: the curves
  range_layer <- ggplot2::layer_data(plots$psm, 1)
  expect_equal(range_layer$xmin, psm$pricerange_lower)
  expect_equal(range_layer$xmax, psm$pricerange_upper)
  curves <- purrr::map(2:5, \(i) ggplot2::layer_data(plots$psm, i))
  expect_equal(curves[[1]]$y, psm$data_vanwestendorp$ecdf_toocheap)
  expect_equal(curves[[2]]$y, psm$data_vanwestendorp$ecdf_tooexpensive)

  # Labels of the price points
  label_layers <- purrr::keep(
    seq_along(plots$psm$layers),
    \(i) inherits(plots$psm$layers[[i]]$geom, "GeomLabelRepel")
  )
  labels <- purrr::map_chr(label_layers, \(i) ggplot2::layer_data(plots$psm, i)$label)
  expect_equal(
    labels,
    paste(c("IDP: ", "OPP: ", "LPR: ", "UPR: "), round(price_points(psm), 2))
  )
})

test_that("psm_plot() uses xlim and the currency prefix", {
  plots <- psm_plot(psm, xlim = c(0, 20), currency_prefix = "EUR ")
  expect_equal(plots$psm$coordinates$limits$x, c(0, 20))
  built <- ggplot2::ggplot_build(plots$psm)
  x_labels <- built$layout$panel_params[[1]]$x$get_labels()
  expect_true(all(startsWith(stats::na.omit(x_labels), "EUR ")))
})

test_that("psm_plot() adds reach and revenue plots for the NMS extension", {
  plots <- psm_plot(psm_nms)
  expect_s3_class(plots$nms_reach, "ggplot")
  expect_s3_class(plots$nms_revenue, "ggplot")
  expect_equal(ggplot2::layer_data(plots$nms_reach, 1)$y, psm_nms$data_nms$reach)
  # ignore_attr: the optimal prices carry the variable label of the price
  expect_equal(
    ggplot2::layer_data(plots$nms_reach, 2)$xintercept,
    psm_nms$price_optimal_reach,
    ignore_attr = TRUE
  )
  expect_equal(ggplot2::layer_data(plots$nms_revenue, 1)$y, psm_nms$data_nms$revenue)
  expect_equal(
    ggplot2::layer_data(plots$nms_revenue, 2)$xintercept,
    psm_nms$price_optimal_revenue,
    ignore_attr = TRUE
  )
})


# Export -----------------------------------------------------------------------

read_sheet <- function(file, sheet) {
  openxlsx::read.xlsx(file, sheet = sheet, colNames = FALSE, startRow = 2)
}

test_that("psm_save_data_for_chart() writes the curves and the NMS data", {
  file <- file.path(withr::local_tempdir(), "new", "psm.xlsx")
  expect_message(res <- psm_save_data_for_chart(psm_nms, file), "saved")
  expect_null(res)

  vw <- psm_nms$data_vanwestendorp
  psm_sheet <- read_sheet(file, "PSM")
  expect_equal(nrow(psm_sheet), nrow(vw))
  expect_type(psm_sheet[[1]], "double")
  expect_equal(psm_sheet[[1]], as.numeric(vw$price))
  expect_equal(psm_sheet[[2]], vw$ecdf_not_cheap)
  expect_equal(psm_sheet[[3]], vw$ecdf_not_expensive)
  expect_equal(psm_sheet[[4]], vw$ecdf_toocheap)
  expect_equal(psm_sheet[[5]], vw$ecdf_tooexpensive)

  reach <- read_sheet(file, "Reach")
  expect_equal(reach[[2]], psm_nms$data_nms$reach)
  revenue <- read_sheet(file, "Revenue")
  expect_equal(revenue[[2]], psm_nms$data_nms$revenue)
})

test_that("psm_save_data_for_chart() leaves no sample data without NMS extension", {
  file <- file.path(withr::local_tempdir(), "psm.xlsx")
  suppressMessages(psm_save_data_for_chart(psm, file))
  expect_equal(nrow(read_sheet(file, "PSM")), nrow(psm$data_vanwestendorp))
  for (sheet in c("Reach", "Revenue")) {
    wb <- openxlsx::loadWorkbook(file)
    cells <- openxlsx::readWorkbook(wb, sheet = sheet, colNames = FALSE, skipEmptyRows = TRUE)
    # Only the header row is left (or nothing at all)
    expect_lte(NROW(cells), 1, label = sheet)
  }
})

test_that("psm_copy_pptx_template() copies the template into a new directory", {
  file <- file.path(withr::local_tempdir(), "new", "psm.pptx")
  expect_message(psm_copy_pptx_template(file), "copied")
  expect_equal(unname(tools::md5sum(file)), unname(tools::md5sum(ya_example("psm_template.pptx"))))
})

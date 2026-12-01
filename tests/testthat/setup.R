# Run once before all tests: draw plots into a null device, so that building
# plots (e.g. ggplot2::layer_data()) does not create Rplots.pdf
grDevices::pdf(NULL)
withr::defer(grDevices::dev.off(), testthat::teardown_env())

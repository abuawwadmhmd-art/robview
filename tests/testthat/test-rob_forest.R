test_that("rob_forest returns patchwork for ROB2", {
  p <- rob_forest(data_rob2_forest, tool = "ROB2", quiet = TRUE)
  expect_s3_class(p, "patchwork")
})

test_that("rob_forest errors on missing required columns", {
  d <- data_rob2_forest[, !names(data_rob2_forest) %in% "Effect"]
  expect_error(rob_forest(d, tool = "ROB2"), "Missing required columns")
})

test_that("rob_forest handles log_scale = TRUE", {
  d <- data_rob2_forest
  d$Effect   <- exp(d$Effect)
  d$CI_lower <- exp(d$CI_lower)
  d$CI_upper <- exp(d$CI_upper)
  expect_no_error(rob_forest(d, tool = "ROB2", null_value = 1,
                              log_scale = TRUE, quiet = TRUE))
})

test_that("rob_forest handles single study", {
  d <- data_rob2_forest[1, ]
  expect_no_error(rob_forest(d, tool = "ROB2", quiet = TRUE))
})

test_that("rob_forest rob_cols limits domain columns", {
  p <- rob_forest(data_rob2_forest, tool = "ROB2", rob_cols = 2, quiet = TRUE)
  expect_s3_class(p, "patchwork")
})

test_that("rob_forest_interactive keeps null_value, log_scale and label", {
  skip_if_not_installed("plotly")
  d <- data_rob2_forest
  ci <- c("Effect", "CI_lower", "CI_upper")
  d[ci] <- exp(d[ci])
  p <- rob_forest_interactive(d, tool = "ROB2", null_value = 1,
                              log_scale = TRUE, effect_label = "Odds ratio",
                              quiet = TRUE)
  x <- plotly::plotly_build(p)$x
  dashed <- Filter(function(tr) identical(tr$line$dash, "dash"), x$data)
  expect_equal(unique(dashed[[1]]$x), 0)          # log10(1)
  expect_match(paste(unlist(x$layout$xaxis$title), collapse = " "), "Odds ratio")
})

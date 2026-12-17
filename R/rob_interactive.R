#' Interactive risk-of-bias summary bar chart
#'
#' Wraps \code{\link{rob_summary}} in \code{plotly::ggplotly()} to produce
#' an interactive version with hover tooltips and zoom. Requires the
#' \pkg{plotly} package.
#'
#' @param data A data frame of risk-of-bias assessments (see \code{\link{rob_summary}}).
#' @param tool Character. Assessment tool name (see \code{\link{rob_tools}}).
#' @param ... Additional arguments passed to \code{\link{rob_summary}}.
#'
#' @return A \code{plotly} object.
#' @export
#' @examples
#' if (requireNamespace("plotly", quietly = TRUE)) {
#'   rob_summary_interactive(data_rob2, tool = "ROB2", quiet = TRUE)
#' }
rob_summary_interactive <- function(data, tool = "ROB2", ...) {
  .check_plotly()
  p <- rob_summary(data = data, tool = tool, ...)
  plotly::ggplotly(p) |>
    plotly::layout(legend = list(orientation = "h", y = -0.2))
}

#' Interactive risk-of-bias traffic-light plot
#'
#' Wraps \code{\link{rob_traffic_light}} in \code{plotly::ggplotly()}.
#'
#' @param data A data frame of risk-of-bias assessments (see \code{\link{rob_traffic_light}}).
#' @param tool Character. Assessment tool name (see \code{\link{rob_tools}}).
#' @param ... Additional arguments passed to \code{\link{rob_traffic_light}}.
#'
#' @return A \code{plotly} object.
#' @export
#' @examples
#' if (requireNamespace("plotly", quietly = TRUE)) {
#'   rob_traffic_light_interactive(data_rob2, tool = "ROB2", quiet = TRUE)
#' }
rob_traffic_light_interactive <- function(data, tool = "ROB2", ...) {
  .check_plotly()
  p <- rob_traffic_light(data = data, tool = tool, ...)
  plotly::ggplotly(p) |>
    plotly::layout(legend = list(orientation = "h", y = -0.15))
}

#' Interactive paired forest + ROB plot
#'
#' Converts both panels of \code{\link{rob_forest}} with
#' \code{plotly::ggplotly()} and places them side by side.
#'
#' @param data A data frame with Study, Effect, CI_lower, CI_upper and domain columns (see \code{\link{rob_forest}}).
#' @param tool Character. Assessment tool name (see \code{\link{rob_tools}}).
#' @param ... Additional arguments passed to \code{\link{rob_forest}}.
#'
#' @return A \code{plotly} object.
#' @export
#' @examples
#' if (requireNamespace("plotly", quietly = TRUE)) {
#'   rob_forest_interactive(data_rob2_forest, tool = "ROB2", quiet = TRUE)
#' }
rob_forest_interactive <- function(data, tool = "ROB2", ...) {
  .check_plotly()
  # ggplotly() cannot convert a patchwork object, so convert its two panels
  # separately. Taking them from rob_forest() keeps every option it was given.
  p <- rob_forest(data = data, tool = tool, ...)
  plotly::subplot(
    plotly::ggplotly(p[[1]]),
    plotly::ggplotly(p[[2]]),
    nrows = 1, shareY = TRUE, titleX = TRUE, widths = c(0.55, 0.45)
  ) |>
    plotly::layout(legend = list(orientation = "h", y = -0.2))
}

# -- Internal helper ------------------------------------------------------------
#' @keywords internal
.check_plotly <- function() {
  if (!requireNamespace("plotly", quietly = TRUE)) {
    cli::cli_abort(c(
      "Package {.pkg plotly} is required for interactive plots.",
      "i" = "Install it with {.code install.packages(\"plotly\")}."
    ))
  }
}

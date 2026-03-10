#' Save a robview plot to file
#'
#' Saves any \pkg{ggplot2} or \pkg{patchwork} object produced by
#' \pkg{robview} to PNG, JPEG, SVG, or PDF. For Word (\code{.docx}) and
#' PDF reports see \code{\link{rob_report}}.
#'
#' @param plot A \code{ggplot} or \code{patchwork} object.
#' @param filename Character. Output file path. The file extension determines
#'   the format: \code{.png}, \code{.jpg}/\code{.jpeg}, \code{.svg}, or
#'   \code{.pdf}.
#' @param width  Numeric. Width in inches. Default \code{9}.
#' @param height Numeric. Height in inches. Default \code{6}.
#' @param dpi    Integer. Resolution for raster formats. Default \code{300}.
#' @param bg     Character. Background colour. Default \code{"white"}.
#' @param ...    Additional arguments passed to \code{ggplot2::ggsave}.
#'
#' @return Invisibly returns \code{filename}.
#' @export
#' @examples
#' \dontrun{
#' p <- rob_summary(data_rob2, tool = "ROB2")
#' rob_save(p, "rob_summary.png")
#' rob_save(p, "rob_summary.jpg", width = 10, height = 5)
#' }
rob_save <- function(plot,
                     filename,
                     width  = 9,
                     height = 6,
                     dpi    = 300L,
                     bg     = "white",
                     ...) {

  ext <- tolower(tools::file_ext(filename))
  allowed <- c("png", "jpg", "jpeg", "svg", "pdf", "eps", "tiff")
  if (!ext %in% allowed) {
    cli::cli_abort(c(
      "Unsupported file extension {.val .{ext}}.",
      "i" = "Use one of: {.val {allowed}}."
    ))
  }

  ggplot2::ggsave(
    filename = filename,
    plot     = plot,
    width    = width,
    height   = height,
    dpi      = dpi,
    bg       = bg,
    ...
  )
  cli::cli_inform(c("v" = "Saved: {.file {filename}}"))
  invisible(filename)
}

#' Generate a Word or PDF risk-of-bias report
#'
#' Creates a formatted multi-section report containing both a summary bar
#' chart and a traffic-light plot (and a NOS star plot for NOS tools).
#' Requires the \pkg{officer}, \pkg{flextable}, and \pkg{rmarkdown} packages.
#'
#' @param data        Data frame (see \code{\link{rob_summary}}).
#' @param tool        Assessment tool name.
#' @param output_file Character. Output path. Extension determines format:
#'   \code{.docx} for Word, \code{.pdf} for PDF.
#' @param title       Character. Report title.
#' @param author      Character. Author name.
#' @param date        Character. Date string. Defaults to today.
#' @param overall     Logical. Include Overall domain. Default \code{FALSE}.
#' @param weighted    Logical. Use weighted summary chart. Default \code{TRUE}.
#' @param output_format Character. Override format detection: \code{"docx"} or
#'   \code{"pdf"}. If \code{NULL} (default) the format is inferred from the
#'   extension of \code{output_file}.
#' @param colour      Colour palette. Default \code{"cochrane"}.
#' @param quiet       Logical. Suppress messages. Default \code{FALSE}.
#'
#' @return Invisibly returns \code{output_file}.
#' @export
#' @examples
#' \dontrun{
#' rob_report(data_rob2, tool = "ROB2", output_file = "my_report.docx",
#'            title = "RoB Assessment", author = "Me")
#' }
rob_report <- function(data,
                       tool          = "ROB2",
                       output_file   = "rob_report.docx",
                       output_format = NULL,
                       title         = "Risk-of-Bias Assessment Report",
                       author        = "",
                       date          = format(Sys.Date(), "%d %B %Y"),
                       overall       = FALSE,
                       weighted      = TRUE,
                       colour        = "cochrane",
                       quiet         = FALSE) {

  # output_format overrides extension detection (needed for Shiny temp files)
  ext <- if (!is.null(output_format)) {
    tolower(output_format)
  } else {
    tolower(tools::file_ext(output_file))
  }
  if (!ext %in% c("docx", "pdf")) {
    cli::cli_abort(
      "{.arg output_file} must end in {.val .docx} or {.val .pdf}, or supply {.arg output_format}."
    )
  }

  # Check dependencies
  pkgs <- if (ext == "docx") c("officer", "flextable") else c("rmarkdown")
  for (pkg in pkgs) {
    if (!requireNamespace(pkg, quietly = TRUE)) {
      cli::cli_abort(c(
        "Package {.pkg {pkg}} is required for report export.",
        "i" = "Install with {.code install.packages(\"{pkg}\")}."
      ))
    }
  }

  tmpl <- .rv_tools[[tool]]

  # Generate plots
  p_sum <- rob_summary(data, tool = tool, overall = overall,
                       weighted = weighted, colour = colour, quiet = TRUE)
  p_tfl <- rob_traffic_light(data, tool = tool, overall = overall,
                              colour = colour, quiet = TRUE)

  # Temp PNG files
  tmp_sum <- tempfile(fileext = ".png")
  tmp_tfl <- tempfile(fileext = ".png")
  on.exit({ unlink(c(tmp_sum, tmp_tfl)) }, add = TRUE)

  n_studies <- nrow(data)
  tfl_h     <- max(4, n_studies * 0.35 + 2)

  ggplot2::ggsave(tmp_sum, p_sum, width = 9, height = 5, dpi = 200, bg = "white")
  ggplot2::ggsave(tmp_tfl, p_tfl, width = 9, height = tfl_h, dpi = 200, bg = "white")

  if (ext == "docx") {
    .write_docx(
      output_file = output_file,
      title       = title,
      author      = author,
      date        = date,
      tool        = tool,
      tmpl        = tmpl,
      data        = data,
      tmp_sum     = tmp_sum,
      tmp_tfl     = tmp_tfl,
      n_studies   = n_studies,
      quiet       = quiet
    )
  } else {
    .write_pdf(
      output_file = output_file,
      title       = title,
      author      = author,
      date        = date,
      tool        = tool,
      tmpl        = tmpl,
      tmp_sum     = tmp_sum,
      tmp_tfl     = tmp_tfl,
      n_studies   = n_studies,
      quiet       = quiet
    )
  }

  if (!quiet) cli::cli_inform(c("v" = "Report saved: {.file {output_file}}"))
  invisible(output_file)
}

# -- Internal Word writer -------------------------------------------------------
#' @keywords internal
.write_docx <- function(output_file, title, author, date, tool, tmpl, data,
                        tmp_sum, tmp_tfl, n_studies, quiet) {

  doc <- officer::read_docx()

  # Title
  doc <- officer::body_add_par(doc, title,  style = "heading 1")
  doc <- officer::body_add_par(doc, author, style = "Normal")
  doc <- officer::body_add_par(doc, date,   style = "Normal")
  doc <- officer::body_add_par(doc, "",     style = "Normal")

  # Tool information
  doc <- officer::body_add_par(doc, "Assessment Tool", style = "heading 2")
  doc <- officer::body_add_par(doc,
    paste0(tmpl$full_name, ". ", tmpl$citation), style = "Normal")
  doc <- officer::body_add_par(doc,
    paste0("Number of studies: ", n_studies), style = "Normal")
  doc <- officer::body_add_par(doc, "", style = "Normal")

  # Summary chart
  doc <- officer::body_add_par(doc, "Summary Bar Chart", style = "heading 2")
  doc <- officer::body_add_img(doc, src = tmp_sum, width = 6, height = 3.5)
  doc <- officer::body_add_par(doc, "", style = "Normal")

  # Traffic light
  doc <- officer::body_add_par(doc, "Traffic-Light Plot", style = "heading 2")
  tfl_h_in <- max(3.5, n_studies * 0.28 + 1.5)
  doc <- officer::body_add_img(doc, src = tmp_tfl, width = 6, height = tfl_h_in)
  doc <- officer::body_add_par(doc, "", style = "Normal")

  # Data table
  doc <- officer::body_add_par(doc, "Data Table", style = "heading 2")
  ft  <- flextable::flextable(data) |>
    flextable::autofit() |>
    flextable::theme_booktabs()
  doc <- flextable::body_add_flextable(doc, ft)

  print(doc, target = output_file)
}

# -- Internal PDF writer --------------------------------------------------------
#' @keywords internal
.write_pdf <- function(output_file, title, author, date, tool, tmpl,
                       tmp_sum, tmp_tfl, n_studies, quiet) {

  # Build a minimal Rmd in a temp dir and render
  rmd_dir  <- tempfile()
  dir.create(rmd_dir)
  on.exit(unlink(rmd_dir, recursive = TRUE), add = TRUE)

  rmd_file <- file.path(rmd_dir, "report.Rmd")
  rmd_text <- paste0(
'---
title: "', title, '"
author: "', author, '"
date: "', date, '"
output:
  pdf_document:
    toc: false
---

## Assessment Tool

**', tmpl$full_name, '**

', if (!is.na(tmpl$citation)) paste0("*", tmpl$citation, "*\n") else "", '

Number of studies: ', n_studies, '

## Summary Bar Chart

![](', tmp_sum, '){width=100%}

## Traffic-Light Plot

![](', tmp_tfl, '){width=100%}
'
  )

  writeLines(rmd_text, rmd_file)
  rmarkdown::render(
    input       = rmd_file,
    output_file = basename(output_file),
    output_dir  = dirname(output_file),
    quiet       = quiet
  )
}

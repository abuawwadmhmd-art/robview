#' Risk-of-bias traffic-light plot
#'
#' Produces a matrix ("traffic-light") plot displaying every domain-level
#' judgement for every study as a coloured symbol.
#'
#' @inheritParams rob_summary
#' @param psize Numeric. Point (symbol) size. Default \code{10}.
#' @param label Logical. If \code{TRUE}, abbreviated judgement labels are
#'   printed inside each symbol. Default \code{FALSE}.
#'
#' @return A \code{ggplot} object.
#'
#' @export
#' @examples
#' rob_traffic_light(data_rob2, tool = "ROB2")
#' rob_traffic_light(data_robins_i, tool = "ROBINS-I", psize = 8)
rob_traffic_light <- function(data,
                              tool    = "ROB2",
                              overall = FALSE,
                              colour  = "cochrane",
                              psize   = 10,
                              label   = FALSE,
                              quiet   = FALSE) {

  # -- 1. Validate -------------------------------------------------------------
  data <- .validate_data(data, tool, overall = overall)
  tmpl <- .rv_tools[[tool]]

  if (isTRUE(tmpl$score_based)) {
    data <- .nos_to_qualitative(data, tool)
  }

  # -- 2. Columns ---------------------------------------------------------------
  study_col <- names(data)[1L]
  dom_cols  <- .domain_cols(data, tool, overall = overall)

  if (length(dom_cols) == 0L) {
    cli::cli_abort("No domain columns found in {.arg data}.")
  }

  # Fix for issue #164: handle single-study input
  n_studies <- nrow(data)

  # -- 3. Long format -----------------------------------------------------------
  df_long <- tidyr::pivot_longer(
    data[, c(study_col, dom_cols), drop = FALSE],
    cols      = dplyr::all_of(dom_cols),
    names_to  = "Domain",
    values_to = "Judgement"
  )
  names(df_long)[1L] <- "Study"

  # Fill NAs with "No information"
  df_long$Judgement[is.na(df_long$Judgement)] <- "No information"
  # Fix for issue #151: "Serious" must be retained as its own level
  df_long$Judgement <- .standardise_judgement(df_long$Judgement)

  # Factor levels
  all_j   <- unique(df_long$Judgement)
  j_order <- c(tmpl$judgements, setdiff(all_j, tmpl$judgements))
  j_order <- j_order[j_order %in% all_j]

  df_long$Judgement <- factor(df_long$Judgement, levels = j_order)
  df_long$Domain    <- factor(df_long$Domain,    levels = dom_cols)

  # Study order: keep input order (reversed for ggplot bottom-to-top)
  study_levels <- rev(unique(data[[study_col]]))
  df_long$Study <- factor(df_long$Study, levels = study_levels)

  # -- 4. Colours & shapes ------------------------------------------------------
  colours   <- .resolve_colours(colour, all_j)
  fill_cols <- colours[j_order]
  fill_cols[is.na(fill_cols)] <- "#A8A8A8"
  names(fill_cols) <- j_order

  # shape 21 = filled circle (needs both fill AND colour)
  # Fix for issue #131 colour aesthetic mismatch: supply both scales
  p <- ggplot2::ggplot(
    df_long,
    ggplot2::aes(
      x    = .data$Domain,
      y    = .data$Study,
      fill = .data$Judgement,
      colour = .data$Judgement
    )
  ) +
    ggplot2::geom_point(
      shape = 21,
      size  = psize,
      stroke = 0.5
    ) +
    ggplot2::scale_fill_manual(
      values = fill_cols,
      drop   = FALSE,
      name   = "Judgement"
    ) +
    # Fix: colour scale must match fill to avoid aesthetic mismatch error
    ggplot2::scale_colour_manual(
      values = fill_cols,
      drop   = FALSE,
      guide  = "none"
    ) +
    ggplot2::scale_x_discrete(position = "top") +
    ggplot2::labs(
      x       = NULL,
      y       = NULL,
      caption = .tool_caption(tool)
    ) +
    ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(
      legend.position    = "bottom",
      legend.title       = ggplot2::element_text(face = "bold"),
      # Fix for issue #148: prevent caption/legend overlap
      plot.caption       = ggplot2::element_text(colour = "grey50", size = 7,
                                                  margin = ggplot2::margin(t = 8)),
      axis.text.x        = ggplot2::element_text(
        angle  = 20,
        hjust  = 0,
        size   = 9,
        face   = "bold"
      ),
      # Fix for issue #81: study labels always horizontal
      axis.text.y        = ggplot2::element_text(size = 9, angle = 0, hjust = 1),
      panel.grid.major   = ggplot2::element_line(colour = "grey90"),
      panel.grid.minor   = ggplot2::element_blank(),
      plot.margin        = ggplot2::margin(6, 12, 6, 6)
    ) +
    ggplot2::guides(
      fill = ggplot2::guide_legend(
        nrow          = 1,
        override.aes  = list(size = 5, stroke = 0.4)
      )
    )

  # Optional in-point labels
  # Note: colour aesthetic is NOT mapped here to avoid conflicting with the
  # existing scale_colour_manual used for point borders.  Instead we split
  # the data into two groups and draw two geom_text layers with hardcoded
  # colour values so no additional colour scale is required.
  if (label) {
    df_long$lbl <- .judgement_abbrev(as.character(df_long$Judgement))
    df_long$txt_col <- ifelse(
      .is_dark(fill_cols[as.character(df_long$Judgement)]),
      "white", "black"
    )
    df_white <- df_long[df_long$txt_col == "white", , drop = FALSE]
    df_black <- df_long[df_long$txt_col == "black", , drop = FALSE]
    if (nrow(df_white) > 0) {
      p <- p + ggplot2::geom_text(
        data        = df_white,
        mapping     = ggplot2::aes(x = .data$Domain, y = .data$Study,
                                   label = .data$lbl),
        colour      = "white",
        size        = psize * 0.22,
        fontface    = "bold",
        inherit.aes = FALSE
      )
    }
    if (nrow(df_black) > 0) {
      p <- p + ggplot2::geom_text(
        data        = df_black,
        mapping     = ggplot2::aes(x = .data$Domain, y = .data$Study,
                                   label = .data$lbl),
        colour      = "black",
        size        = psize * 0.22,
        fontface    = "bold",
        inherit.aes = FALSE
      )
    }
  }

  if (!quiet) cli::cli_inform(c(
    "v" = "rob_traffic_light: {tool} \u00b7 {n_studies} stud{?y/ies} \u00b7 \\
           {length(dom_cols)} domain{?s}."
  ))
  p
}

# -- Helpers --------------------------------------------------------------------

#' @keywords internal
.judgement_abbrev <- function(x) {
  dplyr::case_when(
    x == "Low"            ~ "L",
    x == "Some concerns"  ~ "SC",
    x == "Moderate"       ~ "M",
    x == "Serious"        ~ "S",
    x == "High"           ~ "H",
    x == "Critical"       ~ "CR",
    x == "Unclear"        ~ "U",
    x == "No information" ~ "NI",
    x == "Good"           ~ "G",
    x == "Fair"           ~ "F",
    x == "Poor"           ~ "P",
    x == "Very low"       ~ "VL",
    TRUE                  ~ substr(x, 1, 2)
  )
}

#' @keywords internal
.is_dark <- function(hex) {
  hex <- sub("^#", "", hex)
  r <- strtoi(substr(hex, 1, 2), 16L) / 255
  g <- strtoi(substr(hex, 3, 4), 16L) / 255
  b <- strtoi(substr(hex, 5, 6), 16L) / 255
  lum <- 0.2126 * r + 0.7152 * g + 0.0722 * b
  lum < 0.45
}

#' @keywords internal
.tool_caption <- function(tool) {
  tmpl <- .rv_tools[[tool]]
  if (is.na(tmpl$citation)) return(NULL)
  paste0(tmpl$full_name, ". ", tmpl$citation)
}

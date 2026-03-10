library(shiny)
library(DT)
library(robview)

# ---- Tool metadata helpers ---------------------------------------------------

# Returns judgement choices for a given tool (for dropdown cells)
.judgements_for_tool <- function(tool) {
  nos <- c("NOS-Cohort", "NOS-CaseControl", "NOS-CrossSectional")
  if (tool %in% nos) {
    return(as.character(0:9))  # star counts 0-9
  } else if (tool == "GRADE") {
    return(c("High", "Moderate", "Low", "Very low", "No information"))
  } else {
    return(c("Low", "Some concerns", "Moderate", "Serious", "High",
             "Critical", "Unclear", "No information"))
  }
}

# Returns TRUE if tool is NOS
.is_nos <- function(tool) tool %in% c("NOS-Cohort", "NOS-CaseControl", "NOS-CrossSectional")

# Build empty template data frame for a tool
.make_template <- function(tool) {
  info <- getFromNamespace(".rv_tools", "robview")[[tool]]
  if (is.null(info)) return(NULL)
  domains <- info$domains
  domains <- domains[domains != "Overall"]
  df <- as.data.frame(matrix(NA_character_, nrow = 3, ncol = length(domains) + 1),
                      stringsAsFactors = FALSE)
  colnames(df) <- c("Study", domains)
  df$Study <- paste0("Study ", seq_len(nrow(df)))
  default <- if (.is_nos(tool)) "0" else "Low"
  for (j in seq_along(domains)) df[[j + 1]] <- default
  df
}

# Map tool key -> example dataset name
.example_key <- function(tool) {
  switch(tool,
    "ROB2"              = "data_rob2",
    "ROB2-Cluster"      = "data_rob2",
    "ROBINS-I"          = "data_robins_i",
    "ROBINS-E"          = "data_robins_e",
    "QUADAS-2"          = "data_quadas2",
    "QUADAS-C"          = "data_quadas_c",
    "QUIPS"             = "data_quips",
    "ROBIS"             = "data_robis",
    "PROBAST"           = "data_probast",
    "NOS-Cohort"        = "data_nos_cohort",
    "NOS-CaseControl"   = "data_nos_cc",
    "NOS-CrossSectional"= "data_nos_cs",
    "GRADE"             = "data_grade",
    "Generic"           = "data_rob2",
    NULL
  )
}

# Human-readable tool labels
.tool_label <- function(tool) {
  c(
    ROB2              = "RoB 2",
    `ROB2-Cluster`    = "RoB 2 (Cluster)",
    `ROBINS-I`        = "ROBINS-I",
    `ROBINS-E`        = "ROBINS-E",
    `QUADAS-2`        = "QUADAS-2",
    `QUADAS-C`        = "QUADAS-C",
    QUIPS             = "QUIPS",
    ROBIS             = "ROBIS",
    PROBAST           = "PROBAST",
    `NOS-Cohort`      = "NOS - Cohort",
    `NOS-CaseControl` = "NOS - Case-Control",
    `NOS-CrossSectional`= "NOS - Cross-Sectional",
    GRADE             = "GRADE",
    Generic           = "Generic"
  )[[tool]] %||% tool
}

# ---- Colour helpers for DT cell colouring ------------------------------------
.cell_bg <- function(val) {
  switch(val,
    "Low"            = "#d4f0ec",
    "Some concerns"  = "#fef9c3",
    "Moderate"       = "#fef9c3",
    "High"           = "#fad7d9",
    "Serious"        = "#fde8d8",
    "Critical"       = "#e8c0c1",
    "Unclear"        = "#e8e0f5",
    "No information" = "#e8e8e8",
    "NI"             = "#e8e8e8",
    "Very low"       = "#fad7d9",
    "Poor"           = "#fad7d9",
    "Fair"           = "#fef9c3",
    "Good"           = "#d4f0ec",
    "#f0f4f8"        # default (NOS stars)
  )
}

# ---- Server ------------------------------------------------------------------

server <- function(input, output, session) {

  # State
  rv <- reactiveValues(
    data     = NULL,
    tool     = "ROB2",
    selected = NULL,
    plot_err = NULL
  )

  # ---- Tool change: clear data -----------------------------------------------
  observeEvent(input$tool, {
    rv$data     <- NULL
    rv$selected <- NULL
    rv$tool     <- input$tool
    rv$plot_err <- NULL
  }, ignoreInit = FALSE)

  # ---- Navigate from Home button ---------------------------------------------
  observeEvent(input$go_data, {
    nav_select("navbar", "Data", session = session)
  })

  # ---- Load example data -----------------------------------------------------
  observeEvent(input$load_example, {
    key <- .example_key(input$tool)
    if (is.null(key)) {
      showNotification("No example data available for this tool.", type = "warning")
      return()
    }
    df <- tryCatch(
      as.data.frame(robview::rob_example_data(key), stringsAsFactors = FALSE),
      error = function(e) {
        showNotification(paste("Could not load example:", e$message), type = "error"); NULL
      }
    )
    if (!is.null(df)) {
      rv$data     <- df
      rv$selected <- NULL
      showNotification(
        paste0("Loaded ", nrow(df), " stud", ifelse(nrow(df)==1,"y","ies"), " for ", .tool_label(input$tool)),
        type = "message", duration = 3
      )
    }
  })

  # ---- Upload CSV ------------------------------------------------------------
  observeEvent(input$upload_csv, {
    req(input$upload_csv)
    df <- tryCatch(
      read.csv(input$upload_csv$datapath, stringsAsFactors = FALSE, check.names = FALSE),
      error = function(e) {
        showNotification(paste("CSV read error:", e$message), type = "error"); NULL
      }
    )
    if (!is.null(df)) {
      rv$data     <- df
      rv$selected <- NULL
    }
  })

  # ---- Add row ---------------------------------------------------------------
  observeEvent(input$add_study, {
    req(rv$data)
    new_row       <- rv$data[1, , drop = FALSE]
    default       <- if (.is_nos(rv$tool)) "0" else "Low"
    for (j in seq_along(new_row)) new_row[1, j] <- default
    new_row[[1]]  <- paste0("Study ", nrow(rv$data) + 1)
    rv$data       <- rbind(rv$data, new_row)
    rownames(rv$data) <- NULL
  })

  # ---- Delete selected row ---------------------------------------------------
  observeEvent(input$delete_study, {
    req(rv$data)
    sel <- rv$selected
    if (length(sel) == 0 || is.null(sel)) {
      showNotification("Select a row first by clicking it.", type = "warning")
      return()
    }
    idx <- sel[sel >= 1 & sel <= nrow(rv$data)]
    if (length(idx) > 0) {
      rv$data <- rv$data[-idx, , drop = FALSE]
      rownames(rv$data) <- NULL
      rv$selected <- NULL
    }
  })

  # ---- Track selected row ----------------------------------------------------
  observeEvent(input$data_table_rows_selected, {
    rv$selected <- input$data_table_rows_selected
  })

  # ---- Cell edit -------------------------------------------------------------
  observeEvent(input$data_table_cell_edit, {
    info <- input$data_table_cell_edit
    row  <- info$row
    col  <- info$col + 1   # DT sends 0-based col index
    val  <- info$value
    if (row >= 1 && row <= nrow(rv$data) &&
        col >= 1 && col <= ncol(rv$data)) {
      rv$data[row, col] <- as.character(val)
    }
  })

  # ---- Shared flags ----------------------------------------------------------
  output$has_data <- reactive({ !is.null(rv$data) && nrow(rv$data) > 0 })
  outputOptions(output, "has_data", suspendWhenHidden = FALSE)

  # ---- Tool citation ---------------------------------------------------------
  output$tool_citation_ui <- renderUI({
    info <- tryCatch(getFromNamespace(".rv_tools", "robview")[[input$tool]], error = function(e) NULL)
    if (is.null(info)) return(NULL)
    div(class = "small text-muted mt-1",
      style = "font-size:.75rem; line-height:1.3;",
      info$citation
    )
  })

  # ---- Tool info inline (table header) ----------------------------------------
  output$tool_info_inline <- renderUI({
    lbl <- .tool_label(input$tool)
    n   <- if (!is.null(rv$data)) nrow(rv$data) else 0
    span(class = "text-muted small ms-2",
      tags$span(class = "badge bg-secondary", lbl),
      if (n > 0) tags$span(class = "ms-1", paste0(n, " stud", ifelse(n==1,"y","ies")))
    )
  })

  output$data_header_badge <- renderUI({
    if (!is.null(rv$data) && nrow(rv$data) > 0) {
      span(class = "badge bg-success", icon("circle-check"), " Data loaded")
    } else {
      span(class = "badge bg-warning text-dark", "No data")
    }
  })

  # ---- Empty state -----------------------------------------------------------
  output$data_empty_state <- renderUI({
    if (is.null(rv$data) || nrow(rv$data) == 0) {
      div(class = "no-data-placeholder",
        icon("table"),
        p(tags$strong("No data loaded yet.")),
        p(class = "small", "Upload a CSV or click \u201cLoad example data\u201d in the sidebar.")
      )
    }
  })

  # ---- Data table ------------------------------------------------------------
  output$data_table <- renderDT({
    req(rv$data)
    df    <- rv$data
    judgs <- .judgements_for_tool(input$tool)

    # Which columns are judgement columns (not Study, not Weight)
    judge_cols <- setdiff(names(df), c(names(df)[1], "Weight"))

    DT::datatable(
      df,
      selection   = "single",
      editable    = list(target = "cell"),
      rownames    = FALSE,
      class       = "table table-hover table-sm table-bordered",
      options     = list(
        pageLength = 25,
        scrollX    = TRUE,
        dom        = "tip",
        columnDefs = list(
          list(className = "dt-center", targets = "_all"),
          list(width = "140px", targets = 0)
        )
      )
    ) |>
    DT::formatStyle(
      columns         = judge_cols,
      backgroundColor = DT::styleEqual(
        c("Low","Some concerns","Moderate","Serious","High","Critical",
          "Unclear","No information","NI","Very low","Poor","Fair","Good"),
        c("#d4f0ec","#fef9c3","#fef9c3","#fde8d8","#fad7d9","#e8c0c1",
          "#e8e0f5","#e8e8e8","#e8e8e8","#fad7d9","#fad7d9","#fef9c3","#d4f0ec")
      )
    ) |>
    DT::formatStyle(names(df)[1], fontWeight = "600")
  })

  # ---- Downloads: data -------------------------------------------------------
  output$dl_data <- downloadHandler(
    filename = function() paste0("robview_data_", Sys.Date(), ".csv"),
    content  = function(file) { req(rv$data); write.csv(rv$data, file, row.names = FALSE) }
  )

  output$dl_template <- downloadHandler(
    filename = function() paste0("robview_template_", input$tool, ".csv"),
    content  = function(file) {
      df <- tryCatch(.make_template(input$tool), error = function(e) NULL)
      if (!is.null(df)) write.csv(df, file, row.names = FALSE)
    }
  )

  # ---- Plot ------------------------------------------------------------------

  # Reactive: auto-select best plot type for tool
  observe({
    tool <- input$tool
    nos  <- c("NOS-Cohort","NOS-CaseControl","NOS-CrossSectional")
    if (tool %in% nos && input$plot_type == "traffic") {
      updateRadioButtons(session, "plot_type", selected = "nos_star")
    } else if (!(tool %in% nos) && input$plot_type == "nos_star") {
      updateRadioButtons(session, "plot_type", selected = "traffic")
    }
  })

  # Reactive: build plot
  rob_plot_obj <- reactive({
    req(rv$data, nrow(rv$data) > 0)
    rv$plot_err <- NULL
    tool    <- input$tool
    ptype   <- input$plot_type
    palette <- input$colour_palette
    overall <- isTRUE(input$show_overall)

    withCallingHandlers(
      tryCatch({
        switch(ptype,
          traffic = rob_traffic_light(rv$data, tool = tool,
                      colour  = palette,
                      overall = overall,
                      label   = isTRUE(input$show_labels),
                      quiet   = TRUE),

          summary = rob_summary(rv$data, tool = tool,
                      colour  = palette,
                      overall = overall,
                      quiet   = TRUE),

          nos_star = {
            if (!.is_nos(tool))
              stop("NOS star plot is only available for NOS tools.")
            rob_nos_star(rv$data, tool = tool, quiet = TRUE)
          },

          forest = {
            if (!"Effect" %in% names(rv$data))
              stop("Forest + ROB plot requires an 'Effect' column in your data.")
            rob_forest(rv$data, tool = tool,
                       null_value = input$null_value,
                       colour     = palette,
                       quiet      = TRUE)
          },
          stop("Unknown plot type.")
        )
      }, error = function(e) {
        rv$plot_err <- conditionMessage(e)
        NULL
      }),
      warning = function(w) invokeRestart("muffleWarning")
    )
  })

  # Dynamic height
  plot_height <- reactive({
    if (is.null(rv$data)) return(400)
    n <- nrow(rv$data)
    switch(input$plot_type,
      traffic  = max(320, n * 46 + 130),
      summary  = max(320, n * 28 + 160),
      nos_star = max(320, n * 44 + 100),
      forest   = max(380, n * 44 + 160),
      400
    )
  })

  output$rob_plot <- renderPlot({
    p <- rob_plot_obj()
    req(p)
    print(p)
  }, height = function() plot_height())

  # Plot subtitle (tool + type)
  output$plot_subtitle_ui <- renderUI({
    span(class = "text-muted small",
      tags$span(class = "badge bg-secondary me-1", .tool_label(input$tool)),
      switch(input$plot_type,
        traffic  = "Traffic-light plot",
        summary  = "Summary bar chart",
        nos_star = "NOS star plot",
        forest   = "Forest + ROB plot",
        ""
      )
    )
  })

  # Plot error display
  output$plot_error_ui <- renderUI({
    req(rv$plot_err)
    div(class = "alert alert-warning mt-3 small",
      icon("triangle-exclamation"), " ",
      tags$strong("Plot could not be generated: "),
      rv$plot_err
    )
  })

  # No-data banner on plots tab
  output$plots_no_data_ui <- renderUI({
    if (is.null(rv$data) || nrow(rv$data) == 0) {
      div(class = "alert alert-warning text-center mt-2",
        icon("triangle-exclamation"), " ",
        tags$strong("No data loaded."),
        " Go to the ", tags$strong("Data"), " tab first."
      )
    }
  })

  # ---- Download: figure ------------------------------------------------------
  output$dl_plot <- downloadHandler(
    filename = function() {
      paste0("robview_", input$plot_type, "_", Sys.Date(), ".", input$dl_format)
    },
    content = function(file) {
      p <- rob_plot_obj()
      req(p)
      tryCatch(
        rob_save(p, file, width = input$dl_width, height = input$dl_height),
        error = function(e) showNotification(e$message, type = "error")
      )
    }
  )

  # ---- Download: report ------------------------------------------------------
  output$dl_report <- downloadHandler(
    filename = function() paste0("rob_report_", Sys.Date(), ".", input$report_format),
    content  = function(file) {
      req(rv$data)
      tryCatch(
        rob_report(rv$data,
                   tool          = input$tool,
                   output_file   = file,
                   output_format = input$report_format,
                   title         = input$report_title),
        error = function(e) showNotification(e$message, type = "error", duration = 10)
      )
    }
  )
}

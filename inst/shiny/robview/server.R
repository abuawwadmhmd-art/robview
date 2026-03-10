library(shiny)
library(DT)
library(robview)

# ---- Helpers -----------------------------------------------------------------

.is_nos <- function(tool) {
  tool %in% c("NOS-Cohort","NOS-CaseControl","NOS-CrossSectional")
}

.tool_label <- function(tool) {
  c(ROB2="RoB 2", `ROB2-Cluster`="RoB 2 (Cluster)",
    `ROBINS-I`="ROBINS-I", `ROBINS-E`="ROBINS-E",
    `QUADAS-2`="QUADAS-2", `QUADAS-C`="QUADAS-C",
    QUIPS="QUIPS", ROBIS="ROBIS", PROBAST="PROBAST",
    `NOS-Cohort`="NOS - Cohort", `NOS-CaseControl`="NOS - Case-Control",
    `NOS-CrossSectional`="NOS - Cross-Sectional",
    GRADE="GRADE", Generic="Generic")[[tool]] %||% tool
}

.example_key <- function(tool) {
  switch(tool,
    ROB2="data_rob2", `ROB2-Cluster`="data_rob2",
    `ROBINS-I`="data_robins_i", `ROBINS-E`="data_robins_e",
    `QUADAS-2`="data_quadas2", `QUADAS-C`="data_quadas_c",
    QUIPS="data_quips", ROBIS="data_robis", PROBAST="data_probast",
    `NOS-Cohort`="data_nos_cohort", `NOS-CaseControl`="data_nos_cc",
    `NOS-CrossSectional`="data_nos_cs",
    GRADE="data_grade", Generic="data_rob2", NULL
  )
}

.make_template <- function(tool) {
  rv_tools <- tryCatch(
    getFromNamespace(".rv_tools", "robview"),
    error = function(e) NULL
  )
  if (is.null(rv_tools) || is.null(rv_tools[[tool]])) return(NULL)
  domains <- rv_tools[[tool]]$domains
  domains <- domains[domains != "Overall"]
  df <- as.data.frame(
    matrix(NA_character_, nrow=3, ncol=length(domains)+1),
    stringsAsFactors=FALSE
  )
  colnames(df) <- c("Study", domains)
  df$Study <- paste0("Study ", seq_len(nrow(df)))
  default <- if (.is_nos(tool)) "0" else "Low"
  for (j in seq_along(domains)) df[[j+1]] <- default
  df
}

.read_file <- function(path, ext) {
  ext <- tolower(ext)
  if (ext == "csv") {
    read.csv(path, stringsAsFactors=FALSE, check.names=FALSE)
  } else if (ext %in% c("xlsx","xls")) {
    if (!requireNamespace("readxl", quietly=TRUE))
      stop("Package 'readxl' is required to read Excel files. Install it with: install.packages('readxl')")
    as.data.frame(readxl::read_excel(path), stringsAsFactors=FALSE)
  } else {
    stop("Unsupported file type: ", ext)
  }
}

.write_xlsx <- function(df, path) {
  if (!requireNamespace("openxlsx", quietly=TRUE)) {
    if (!requireNamespace("writexl", quietly=TRUE))
      stop("Install 'writexl' or 'openxlsx' to export Excel files.")
    writexl::write_xlsx(df, path)
  } else {
    openxlsx::write.xlsx(df, path)
  }
}

# ---- Server ------------------------------------------------------------------

server <- function(input, output, session) {

  rv <- reactiveValues(
    data     = NULL,
    tool     = "ROB2",
    selected = NULL,
    plot_err = NULL
  )

  # Tool change -> reset data
  observeEvent(input$tool, {
    rv$data     <- NULL
    rv$selected <- NULL
    rv$tool     <- input$tool
    rv$plot_err <- NULL

    # Auto-select appropriate plot type
    nos <- .is_nos(input$tool)
    if (nos) {
      updateRadioButtons(session, "plot_type", selected="nos_star")
    } else if (input$plot_type == "nos_star") {
      updateRadioButtons(session, "plot_type", selected="traffic")
    }
  }, ignoreInit=TRUE)

  # Home button -> Data tab
  observeEvent(input$go_data, {
    updateTabsetPanel(session, "navbar", selected="Data")
  })

  # Load example data
  observeEvent(input$load_example, {
    key <- .example_key(input$tool)
    if (is.null(key)) {
      showNotification("No example data for this tool.", type="warning"); return()
    }
    df <- tryCatch(
      as.data.frame(rob_example_data(key), stringsAsFactors=FALSE),
      error=function(e) { showNotification(e$message, type="error"); NULL }
    )
    if (!is.null(df)) {
      rv$data     <- df
      rv$selected <- NULL
      showNotification(
        paste0("Loaded ", nrow(df), " stud", ifelse(nrow(df)==1,"y","ies"),
               " for ", .tool_label(input$tool)),
        type="message", duration=3
      )
    }
  })

  # Upload file (CSV or Excel)
  observeEvent(input$upload_file, {
    req(input$upload_file)
    path <- input$upload_file$datapath
    name <- input$upload_file$name
    ext  <- tools::file_ext(name)
    df   <- tryCatch(
      .read_file(path, ext),
      error=function(e) { showNotification(paste("Read error:", e$message), type="error"); NULL }
    )
    if (!is.null(df)) {
      rv$data     <- df
      rv$selected <- NULL
      showNotification(
        paste0("Loaded ", nrow(df), " rows from ", name),
        type="message", duration=3
      )
    }
  })

  # Add row
  observeEvent(input$add_study, {
    req(rv$data)
    new_row      <- rv$data[1, , drop=FALSE]
    default      <- if (.is_nos(rv$tool)) "0" else "Low"
    for (j in seq_along(new_row)) new_row[1,j] <- default
    new_row[[1]] <- paste0("Study ", nrow(rv$data)+1)
    rv$data      <- rbind(rv$data, new_row)
    rownames(rv$data) <- NULL
  })

  # Delete selected row
  observeEvent(input$delete_study, {
    req(rv$data)
    sel <- rv$selected
    if (length(sel)==0 || is.null(sel)) {
      showNotification("Click a row to select it first.", type="warning"); return()
    }
    idx <- sel[sel>=1 & sel<=nrow(rv$data)]
    if (length(idx)>0) {
      rv$data <- rv$data[-idx, , drop=FALSE]
      rownames(rv$data) <- NULL
      rv$selected <- NULL
    }
  })

  observeEvent(input$data_table_rows_selected, {
    rv$selected <- input$data_table_rows_selected
  })

  # Cell edit
  observeEvent(input$data_table_cell_edit, {
    info <- input$data_table_cell_edit
    row  <- info$row
    col  <- info$col + 1
    val  <- as.character(info$value)
    if (row>=1 && row<=nrow(rv$data) && col>=1 && col<=ncol(rv$data)) {
      rv$data[row, col] <- val
    }
  })

  # ---- Shared flags ----------------------------------------------------------

  output$has_data <- reactive({ !is.null(rv$data) && nrow(rv$data)>0 })
  outputOptions(output, "has_data", suspendWhenHidden=FALSE)

  # ---- UI outputs ------------------------------------------------------------

  output$tool_citation_ui <- renderUI({
    rv_tools <- tryCatch(getFromNamespace(".rv_tools","robview"), error=function(e) NULL)
    info <- if (!is.null(rv_tools)) rv_tools[[input$tool]] else NULL
    if (is.null(info)) return(NULL)
    div(class="small text-muted mt-1", style="font-size:.75rem; line-height:1.3;",
        info$citation)
  })

  output$tool_info_inline <- renderUI({
    n <- if (!is.null(rv$data)) nrow(rv$data) else 0
    span(class="text-muted small ms-2",
      tags$span(class="badge bg-secondary", .tool_label(input$tool)),
      if (n>0) tags$span(class="ms-1", paste0(n," stud",ifelse(n==1,"y","ies")))
    )
  })

  output$data_header_badge <- renderUI({
    if (!is.null(rv$data) && nrow(rv$data)>0)
      span(class="badge bg-success", icon("circle-check")," Data loaded")
    else
      span(class="badge bg-warning text-dark","No data")
  })

  output$data_empty_state <- renderUI({
    if (is.null(rv$data) || nrow(rv$data)==0) {
      div(class="no-data-placeholder",
        icon("table"),
        p(tags$strong("No data loaded yet.")),
        p(class="small","Upload a CSV/Excel file or click \u201cLoad example data\u201d.")
      )
    }
  })

  output$plots_no_data_ui <- renderUI({
    if (is.null(rv$data) || nrow(rv$data)==0) {
      div(class="alert alert-warning text-center mt-2",
        icon("triangle-exclamation")," ",
        tags$strong("No data loaded."),
        " Go to the ",tags$strong("Data")," tab first."
      )
    }
  })

  # ---- Data table ------------------------------------------------------------

  output$data_table <- renderDT({
    req(rv$data)
    df <- rv$data

    judge_cols <- setdiff(names(df), c(names(df)[1],"Weight"))

    DT::datatable(
      df,
      selection = "single",
      editable  = list(target="cell"),
      rownames  = FALSE,
      class     = "table table-hover table-sm table-bordered",
      options   = list(
        pageLength = 25,
        scrollX    = TRUE,
        dom        = "tip",
        columnDefs = list(
          list(className="dt-center", targets="_all"),
          list(width="140px", targets=0)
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
    DT::formatStyle(names(df)[1], fontWeight="600")
  })

  # ---- Plot ------------------------------------------------------------------

  rob_plot_obj <- reactive({
    req(rv$data, nrow(rv$data)>0)
    rv$plot_err <- NULL
    tool    <- input$tool
    ptype   <- input$plot_type
    palette <- input$colour_palette
    overall <- isTRUE(input$show_overall)

    withCallingHandlers(
      tryCatch({
        switch(ptype,
          traffic = rob_traffic_light(rv$data, tool=tool,
                      colour=palette, overall=overall,
                      label=isTRUE(input$show_labels), quiet=TRUE),
          summary = rob_summary(rv$data, tool=tool,
                      colour=palette, overall=overall, quiet=TRUE),
          nos_star = {
            if (!.is_nos(tool)) stop("NOS star plot is only available for NOS tools.")
            rob_nos_star(rv$data, tool=tool, quiet=TRUE)
          },
          forest = {
            if (!"Effect" %in% names(rv$data))
              stop("Forest + ROB requires an 'Effect' column. Add effect sizes to your data.")
            rob_forest(rv$data, tool=tool,
                       null_value=input$null_value, colour=palette, quiet=TRUE)
          },
          stop("Unknown plot type.")
        )
      }, error=function(e) {
        rv$plot_err <- conditionMessage(e); NULL
      }),
      warning=function(w) invokeRestart("muffleWarning")
    )
  })

  plot_height <- reactive({
    if (is.null(rv$data)) return(400)
    n <- nrow(rv$data)
    switch(input$plot_type,
      traffic  = max(320, n*46+130),
      summary  = max(320, n*28+160),
      nos_star = max(320, n*44+100),
      forest   = max(380, n*44+160),
      400
    )
  })

  output$rob_plot <- renderPlot({
    p <- rob_plot_obj(); req(p); print(p)
  }, height=function() plot_height())

  output$plot_subtitle_ui <- renderUI({
    span(class="text-muted small",
      tags$span(class="badge bg-secondary me-1", .tool_label(input$tool)),
      switch(input$plot_type,
        traffic="Traffic-light plot", summary="Summary bar chart",
        nos_star="NOS star plot", forest="Forest + ROB plot", "")
    )
  })

  output$plot_error_ui <- renderUI({
    req(rv$plot_err)
    div(class="alert alert-warning mt-3 small",
      icon("triangle-exclamation")," ",
      tags$strong("Plot error: "), rv$plot_err
    )
  })

  # ---- Downloads -------------------------------------------------------------

  output$dl_plot <- downloadHandler(
    filename = function() paste0("robview_",input$plot_type,"_",Sys.Date(),".",input$dl_format),
    content  = function(file) {
      p <- rob_plot_obj(); req(p)
      # Use a temp file with correct extension so ggsave picks the right device
      tmp <- tempfile(fileext = paste0(".", input$dl_format))
      tryCatch({
        rob_save(p, tmp,
                 width  = input$dl_width,
                 height = input$dl_height,
                 dpi    = input$dl_dpi,
                 bg     = "white")
        file.copy(tmp, file, overwrite = TRUE)
      }, error = function(e) showNotification(e$message, type="error"))
    }
  )

  output$dl_data <- downloadHandler(
    filename = function() paste0("robview_data_",Sys.Date(),".csv"),
    content  = function(file) { req(rv$data); write.csv(rv$data, file, row.names=FALSE) }
  )

  output$dl_data_xlsx <- downloadHandler(
    filename = function() paste0("robview_data_",Sys.Date(),".xlsx"),
    content  = function(file) {
      req(rv$data)
      tryCatch(
        .write_xlsx(rv$data, file),
        error=function(e) showNotification(e$message, type="error")
      )
    }
  )

  output$dl_template <- downloadHandler(
    filename = function() paste0("robview_template_",input$tool,".csv"),
    content  = function(file) {
      df <- tryCatch(.make_template(input$tool), error=function(e) NULL)
      if (!is.null(df)) write.csv(df, file, row.names=FALSE)
    }
  )

  output$dl_report <- downloadHandler(
    filename = function() paste0("rob_report_",Sys.Date(),".",input$report_format),
    content  = function(file) {
      req(rv$data)
      # Shiny passes a temp file with no extension — use a named temp file
      tmp <- tempfile(fileext = paste0(".", input$report_format))
      tryCatch({
        rob_report(rv$data,
                   tool          = input$tool,
                   output_file   = tmp,
                   output_format = input$report_format,
                   title         = input$report_title,
                   author        = input$report_author,
                   quiet         = TRUE)
        file.copy(tmp, file, overwrite = TRUE)
      }, error = function(e) showNotification(e$message, type="error", duration=15))
    }
  )
}

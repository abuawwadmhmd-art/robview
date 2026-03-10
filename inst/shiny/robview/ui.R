library(shiny)
library(bslib)
library(DT)
library(shinycssloaders)

custom_css <- "
  body { font-family: 'Inter', sans-serif; }

  /* Force navbar to always show items horizontally, never collapse */
  .navbar-collapse { display: flex !important; }
  .navbar-toggler  { display: none !important; }
  .navbar-nav { flex-direction: row !important; }
  .navbar-nav .nav-link { padding: 0.5rem 0.9rem !important; white-space: nowrap; }

  /* Brand */
  .navbar-brand { font-size: 1.2rem; letter-spacing: -0.5px; padding-right: 1rem; }

  /* Hero */
  .hero-section {
    background: linear-gradient(135deg,#1a2a3a 0%,#2C3E50 50%,#34495e 100%);
    border-radius:12px; padding:3.5rem 2rem; color:white; margin-bottom:1.5rem;
  }
  .hero-section h1 { font-size:3rem; font-weight:800; letter-spacing:-1px; }
  .hero-section p  { font-size:1.15rem; opacity:0.85; }

  /* Feature cards */
  .feature-card {
    border:none !important; border-radius:10px;
    box-shadow:0 2px 12px rgba(0,0,0,.08);
    padding:1.8rem 1.2rem; text-align:center; height:100%;
    transition:transform .15s,box-shadow .15s; background:white;
  }
  .feature-card:hover { transform:translateY(-3px); box-shadow:0 6px 20px rgba(0,0,0,.12); }
  .feature-icon { font-size:2.4rem; margin-bottom:.75rem; }

  /* Sidebar control cards */
  .ctrl-card {
    border:none !important; border-radius:10px;
    box-shadow:0 2px 10px rgba(0,0,0,.07);
    padding:1rem; margin-bottom:.85rem; background:white;
  }
  .ctrl-card .section-label {
    font-size:.7rem; font-weight:700; letter-spacing:.08em;
    text-transform:uppercase; color:#7f8c8d; margin-bottom:.5rem; display:block;
  }

  /* Main content card */
  .main-card {
    border:none !important; border-radius:10px;
    box-shadow:0 2px 12px rgba(0,0,0,.07); overflow:hidden; background:white;
  }
  .main-card .card-header {
    background:white; border-bottom:1px solid #ecf0f1;
    padding:.75rem 1rem; display:flex; align-items:center;
    justify-content:space-between;
  }

  /* Step badge */
  .step-badge {
    display:inline-flex; align-items:center; justify-content:center;
    width:22px; height:22px; background:#2C3E50; color:white;
    border-radius:50%; font-size:.72rem; font-weight:700;
    margin-right:.35rem; flex-shrink:0;
  }

  /* Empty state */
  .no-data-placeholder { padding:3rem 1rem; text-align:center; color:#bdc3c7; }
  .no-data-placeholder i { font-size:3rem; display:block; margin-bottom:1rem; }

  /* About page */
  .about-card {
    border:none !important; border-radius:10px;
    box-shadow:0 2px 12px rgba(0,0,0,.07); padding:1.5rem; margin-bottom:1rem;
    background:white;
  }
  .citation-box {
    background:#f8f9fa; border-left:4px solid #2C3E50;
    padding:.75rem 1rem; font-family:monospace; font-size:.82rem;
    border-radius:0 6px 6px 0; margin:.5rem 0 1rem;
  }

  /* DT table */
  table.dataTable { font-size:.85rem; }
  table.dataTable td { vertical-align:middle !important; }
  .dataTables_wrapper .dataTables_info { font-size:.8rem; color:#95a5a6; }

  /* File input full width */
  .shiny-input-container { width:100% !important; }
  .form-group { margin-bottom:.5rem; }
"

tool_choices <- c(
  "RoB 2"                 = "ROB2",
  "RoB 2 (Cluster)"       = "ROB2-Cluster",
  "ROBINS-I"              = "ROBINS-I",
  "ROBINS-E"              = "ROBINS-E",
  "QUADAS-2"              = "QUADAS-2",
  "QUADAS-C"              = "QUADAS-C",
  "QUIPS"                 = "QUIPS",
  "ROBIS"                 = "ROBIS",
  "PROBAST"               = "PROBAST",
  "NOS - Cohort"          = "NOS-Cohort",
  "NOS - Case-Control"    = "NOS-CaseControl",
  "NOS - Cross-Sectional" = "NOS-CrossSectional",
  "GRADE"                 = "GRADE",
  "Generic"               = "Generic"
)

ui <- navbarPage(
  title = tags$span(
    tags$strong("robview"),
    tags$span(
      " \u2014 Risk-of-Bias Visualization",
      style = "font-weight:300; font-size:.85em; color:rgba(255,255,255,.65); margin-left:4px;"
    )
  ),
  id        = "navbar",
  collapsible = FALSE,
  fluid     = TRUE,
  header    = tags$head(
    tags$link(
      href = "https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700;800&display=swap",
      rel  = "stylesheet"
    ),
    tags$style(HTML(custom_css))
  ),
  theme = bs_theme(
    bootswatch   = "flatly",
    primary      = "#2C3E50",
    base_font    = font_google("Inter"),
    heading_font = font_google("Inter"),
    "navbar-bg"  = "#2C3E50"
  ),

  # HOME -----------------------------------------------------------------------
  tabPanel("Home", icon = icon("house"),
    div(class = "container-fluid py-4 px-4",

      div(class = "hero-section text-center",
        h1(tags$strong("robview")),
        p("Publication-quality risk-of-bias visualizations for systematic reviews"),
        tags$br(),
        actionButton("go_data", "Start visualizing",
          class = "btn btn-light btn-lg px-5 me-2",
          icon  = icon("chart-bar"), style = "font-weight:600;"
        ),
        tags$a(href="https://github.com/abuawwadmhmd-art/robview", target="_blank",
          class="btn btn-outline-light btn-lg px-4",
          icon("github"), " GitHub"
        )
      ),

      fluidRow(class="g-3 my-3",
        column(3, div(class="feature-card",
          div(class="feature-icon", style="color:#2C3E50;", icon("layer-group")),
          h6(tags$strong("14 Assessment Tools")),
          p(class="text-muted small mb-0",
            "RoB 2, ROBINS-I/E, QUADAS-2/C, QUIPS, ROBIS, PROBAST, NOS, GRADE, Generic")
        )),
        column(3, div(class="feature-card",
          div(class="feature-icon", style="color:#27AE60;", icon("circle-half-stroke")),
          h6(tags$strong("4 Plot Types")),
          p(class="text-muted small mb-0",
            "Traffic-light, summary bar, NOS star, forest + ROB")
        )),
        column(3, div(class="feature-card",
          div(class="feature-icon", style="color:#E67E22;", icon("pen-to-square")),
          h6(tags$strong("Inline Editing")),
          p(class="text-muted small mb-0",
            "Edit study names, judgements and weights directly in the browser")
        )),
        column(3, div(class="feature-card",
          div(class="feature-icon", style="color:#8E44AD;", icon("file-export")),
          h6(tags$strong("Export & Reports")),
          p(class="text-muted small mb-0",
            "PNG / SVG / PDF figures, plus formatted Word or PDF reports")
        ))
      ),

      div(class="about-card",
        h5(tags$strong("Quick start")),
        tags$hr(style="margin:.5rem 0 1rem;"),
        fluidRow(
          column(6,
            div(class="d-flex align-items-start mb-2",
              span(class="step-badge","A"),
              tags$strong("Upload your own data")
            ),
            tags$ol(class="small text-muted ps-4",
              tags$li("Open the ", tags$strong("Data"), " tab, select your tool"),
              tags$li("Upload a CSV or Excel file: col 1 = Study, remaining cols = domains"),
              tags$li("Optional: add an ", tags$code("Overall"), " and/or ", tags$code("Weight"), " column"),
              tags$li("Open the ", tags$strong("Plots"), " tab")
            ),
            div(class="alert alert-info small p-2 mt-2 mb-0",
              icon("circle-info"), " Download a pre-formatted CSV template from the Data tab."
            )
          ),
          column(6,
            div(class="d-flex align-items-start mb-2",
              span(class="step-badge","B"),
              tags$strong("Use example data")
            ),
            tags$ol(class="small text-muted ps-4",
              tags$li("Open the ", tags$strong("Data"), " tab"),
              tags$li("Select any assessment tool"),
              tags$li("Click ", tags$strong("Load example data")),
              tags$li("Click any cell to edit values or add/remove rows"),
              tags$li("Open the ", tags$strong("Plots"), " tab")
            )
          )
        )
      )
    )
  ),

  # DATA -----------------------------------------------------------------------
  tabPanel("Data", icon = icon("table"),
    div(class="container-fluid py-4 px-4",
      fluidRow(

        # Sidebar
        column(3,
          div(class="ctrl-card",
            span(class="section-label", span(class="step-badge","1"), " Select tool"),
            selectInput("tool", NULL, choices=tool_choices, selected="ROB2", width="100%"),
            uiOutput("tool_citation_ui")
          ),

          div(class="ctrl-card",
            span(class="section-label", span(class="step-badge","2"), " Load data"),
            fileInput("upload_file", NULL,
              accept      = c(".csv", "text/csv", ".xlsx", ".xls",
                              "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                              "application/vnd.ms-excel"),
              buttonLabel = list(icon("upload"), " Browse"),
              placeholder = "CSV or Excel file",
              width       = "100%"
            ),
            p(class="text-muted", style="font-size:.75rem; margin-top:-.25rem;",
              icon("info-circle"), " Accepts .csv, .xlsx, .xls"),
            div(class="text-center text-muted small my-1", "\u2014 or \u2014"),
            actionButton("load_example", "Load example data",
              class="btn btn-outline-secondary btn-sm w-100",
              icon=icon("database")
            ),
            tags$hr(style="margin:.75rem 0;"),
            downloadButton("dl_template", "Download CSV template",
              class="btn btn-outline-secondary btn-sm w-100",
              icon=icon("file-csv")
            )
          ),

          div(class="ctrl-card",
            span(class="section-label", span(class="step-badge","3"), " Edit data"),
            p(class="text-muted small mb-2",
              "Click any cell to edit. Use dropdowns for judgement fields."),
            actionButton("add_study", "Add new row",
              class="btn btn-outline-primary btn-sm w-100 mb-2",
              icon=icon("plus")
            ),
            actionButton("delete_study", "Delete selected row",
              class="btn btn-outline-danger btn-sm w-100",
              icon=icon("trash")
            )
          ),

          div(class="ctrl-card",
            span(class="section-label", span(class="step-badge","4"), " Export data"),
            downloadButton("dl_data", "Export as CSV",
              class="btn btn-outline-secondary btn-sm w-100 mb-2",
              icon=icon("download")
            ),
            downloadButton("dl_data_xlsx", "Export as Excel",
              class="btn btn-outline-secondary btn-sm w-100",
              icon=icon("file-excel")
            )
          )
        ),

        # Table
        column(9,
          div(class="main-card",
            div(class="card-header",
              div(tags$strong("Data table"), uiOutput("tool_info_inline")),
              uiOutput("data_header_badge")
            ),
            div(class="card-body p-0",
              uiOutput("data_empty_state"),
              conditionalPanel(
                condition="output.has_data",
                div(class="p-2", DTOutput("data_table", width="100%"))
              )
            )
          )
        )
      )
    )
  ),

  # PLOTS ----------------------------------------------------------------------
  tabPanel("Plots", icon = icon("chart-bar"),
    div(class="container-fluid py-4 px-4",
      uiOutput("plots_no_data_ui"),
      conditionalPanel(
        condition="output.has_data",
        fluidRow(

          column(3,
            div(class="ctrl-card",
              span(class="section-label", "Plot type"),
              radioButtons("plot_type", NULL,
                choices=c(
                  "Traffic light" = "traffic",
                  "Summary bar"   = "summary",
                  "NOS star"      = "nos_star",
                  "Forest + ROB"  = "forest"
                ),
                selected="traffic"
              )
            ),

            div(class="ctrl-card",
              span(class="section-label", "Appearance"),
              selectInput("colour_palette", "Colour palette",
                choices=c("Cochrane"="cochrane","Colourblind-safe"="colourblind"),
                selected="cochrane", width="100%"
              ),
              conditionalPanel(
                condition="input.plot_type !== 'nos_star'",
                checkboxInput("show_overall","Include Overall domain",value=TRUE)
              ),
              conditionalPanel(
                condition="input.plot_type === 'traffic'",
                checkboxInput("show_labels","Show judgement labels in symbols",value=FALSE)
              ),
              conditionalPanel(
                condition="input.plot_type === 'forest'",
                numericInput("null_value","Null value (x-intercept)",value=0,step=.1,width="100%"),
                textInput("x_lab","X-axis label",value="Effect size",width="100%")
              )
            ),

            div(class="ctrl-card",
              span(class="section-label", "Download figure"),
              selectInput("dl_format","Format",
                choices=c("PNG"="png","SVG"="svg","PDF"="pdf"),
                selected="png", width="100%"
              ),
              fluidRow(
                column(6, numericInput("dl_width","Width (in)",value=10,min=3,max=40,step=.5)),
                column(6, numericInput("dl_height","Height (in)",value=6,min=2,max=40,step=.5))
              ),
              numericInput("dl_dpi","DPI",value=300,min=72,max=600,step=50,width="100%"),
              downloadButton("dl_plot","Download figure",
                class="btn btn-primary btn-sm w-100 mt-1",icon=icon("download")
              )
            ),

            div(class="ctrl-card",
              span(class="section-label", "Export report"),
              selectInput("report_format","Format",
                choices=c("Word (.docx)"="docx","PDF (.pdf)"="pdf"),
                selected="docx", width="100%"
              ),
              textInput("report_title","Title",value="Risk-of-Bias Assessment",width="100%"),
              textInput("report_author","Author (optional)",value="",width="100%"),
              downloadButton("dl_report","Generate report",
                class="btn btn-success btn-sm w-100 mt-1",icon=icon("file-word")
              )
            )
          ),

          column(9,
            div(class="main-card",
              div(class="card-header",
                tags$strong("Plot preview"),
                uiOutput("plot_subtitle_ui")
              ),
              div(class="card-body p-3",
                withSpinner(
                  plotOutput("rob_plot", width="100%", height="auto"),
                  type=4, color="#2C3E50", size=.8
                ),
                uiOutput("plot_error_ui")
              )
            )
          )
        )
      )
    )
  ),

  # ABOUT ----------------------------------------------------------------------
  tabPanel("About", icon = icon("circle-info"),
    div(class="container py-4",
      fluidRow(
        column(8,
          div(class="about-card",
            h5(tags$strong("About robview")),
            tags$hr(style="margin:.5rem 0 1rem;"),
            p("robview is a ground-up redesign of the ",
              tags$a("robvis",href="https://github.com/mcguinlu/robvis",target="_blank"),
              " R package, fixing all known issues and extending support to 14 assessment tools."),
            h6(tags$strong("Bug fixes vs. robvis")),
            tags$ul(class="small",
              lapply(c(
                "Fixes >8-domain truncation (issue #131)",
                "Fixes colour aesthetic mismatch (issue #131)",
                "Adds \u2018Serious\u2019 judgement level (issue #151)",
                "Fixes single-study crash (issue #164)",
                "Corrects ROBINS-I domain order \u2013 Nov 2024 revision (issue #156)",
                "Adds QUADAS-2 applicability domains (A1\u2013A3)",
                "Enforces horizontal study labels (issue #81)"
              ), function(txt) tags$li(icon("check-circle",class="text-success")," ",txt))
            )
          ),
          div(class="about-card",
            h5(tags$strong("Citation")),
            tags$hr(style="margin:.5rem 0 1rem;"),
            p(class="small",tags$strong("Cite robview:")),
            div(class="citation-box",
              "Abuawwad MT (2025). robview: Comprehensive Visualization of Risk-of-Bias Assessments.",
              tags$br(),"R package version 0.1.0. ",
              tags$a("https://github.com/abuawwadmhmd-art/robview",
                href="https://github.com/abuawwadmhmd-art/robview",target="_blank")
            ),
            p(class="small",tags$strong("Also cite the original robvis paper:")),
            div(class="citation-box",
              "McGuinness LA, Higgins JPT (2021). Risk-of-bias VISualization (robvis).",
              tags$br(),"Research Synthesis Methods, 12(1), 55\u201361. ",
              tags$a("doi:10.1002/jrsm.1411",
                href="https://doi.org/10.1002/jrsm.1411",target="_blank")
            )
          )
        ),
        column(4,
          div(class="about-card",
            h6(tags$strong("Author")),
            div(class="d-flex align-items-center mb-3",
              div(class="d-flex align-items-center justify-content-center me-3 rounded-circle",
                style="width:44px;height:44px;background:#2C3E50;color:white;font-size:1.1rem;flex-shrink:0;",
                icon("user")
              ),
              div(
                div(tags$strong("Mohammad T. Abuawwad")),
                div(class="text-muted small","Data Science Dept., PSUT")
              )
            ),
            div(class="d-grid gap-2",
              tags$a(href="https://orcid.org/0000-0002-2703-0942",target="_blank",
                class="btn btn-outline-success btn-sm",
                icon("orcid")," ORCID: 0000-0002-2703-0942"
              ),
              tags$a(href="https://github.com/abuawwadmhmd-art/robview",target="_blank",
                class="btn btn-outline-dark btn-sm",
                icon("github")," GitHub Repository"
              )
            )
          ),
          div(class="about-card",
            h6(tags$strong("All supported tools")),
            tags$table(class="table table-sm table-borderless small mb-0",
              tags$tbody(
                lapply(names(tool_choices), function(nm) {
                  tags$tr(
                    tags$td(icon("check-circle",class="text-success"),style="width:22px;"),
                    tags$td(nm)
                  )
                })
              )
            )
          ),
          div(class="about-card",
            h6(tags$strong("Package info")),
            p(class="small text-muted mb-1","robview 0.1.0  |  License: MIT"),
            tags$a("Report issues on GitHub",
              href="https://github.com/abuawwadmhmd-art/robview/issues",
              class="small",target="_blank"
            )
          )
        )
      )
    )
  )
)

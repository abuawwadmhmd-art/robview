writeLines(
  '# robview Shiny application
# Shiny functions are only evaluated at runtime inside shinyApp(), never at parse/install time.

shinyApp(
  ui = local({
    custom_css <- "body { font-family: \'Inter\', sans-serif; }"
    tool_choices <- c(
      "RoB 2"="ROB2","RoB 2 (Cluster)"="ROB2-Cluster",
      "ROBINS-I"="ROBINS-I","ROBINS-E"="ROBINS-E",
      "QUADAS-2"="QUADAS-2","QUADAS-C"="QUADAS-C",
      "QUIPS"="QUIPS","ROBIS"="ROBIS","PROBAST"="PROBAST",
      "NOS - Cohort"="NOS-Cohort","NOS - Case-Control"="NOS-CaseControl",
      "NOS - Cross-Sectional"="NOS-CrossSectional",
      "GRADE"="GRADE","Generic"="Generic"
    )
    shiny::navbarPage(
      title = shiny::tags$span(shiny::tags$strong("robview")),
      id = "navbar", collapsible = FALSE,
      theme = bslib::bs_theme(bootswatch="flatly", primary="#2C3E50"),
      shiny::tabPanel("Home", icon=shiny::icon("house"),
        shiny::div(class="container-fluid py-4",
          shiny::h1("robview"),
          shiny::p("Risk-of-bias visualizations for systematic reviews"),
          shiny::actionButton("go_data","Start visualizing",class="btn btn-primary btn-lg")
        )
      ),
      shiny::tabPanel("Data", icon=shiny::icon("table"),
        shiny::div(class="container-fluid py-4",
          shiny::fluidRow(
            shiny::column(3,
              shiny::selectInput("tool","Assessment tool",choices=tool_choices,selected="ROB2",width="100%"),
              shiny::fileInput("upload_file",NULL,
                accept=c(".csv",".xlsx",".xls"),
                buttonLabel=list(shiny::icon("upload")," Browse"),
                placeholder="CSV or Excel file",width="100%"),
              shiny::actionButton("load_example","Load example data",class="btn btn-outline-secondary btn-sm w-100",icon=shiny::icon("database")),
              shiny::tags$hr(),
              shiny::downloadButton("dl_template","Download CSV template",class="btn btn-outline-secondary btn-sm w-100"),
              shiny::tags$hr(),
              shiny::actionButton("add_study","Add row",class="btn btn-outline-primary btn-sm w-100 mb-2",icon=shiny::icon("plus")),
              shiny::actionButton("delete_study","Delete selected row",class="btn btn-outline-danger btn-sm w-100",icon=shiny::icon("trash")),
              shiny::tags$hr(),
              shiny::downloadButton("dl_data","Export CSV",class="btn btn-outline-secondary btn-sm w-100 mb-2"),
              shiny::downloadButton("dl_data_xlsx","Export Excel",class="btn btn-outline-secondary btn-sm w-100")
            ),
            shiny::column(9,
              shiny::uiOutput("data_empty_state"),
              shiny::conditionalPanel("output.has_data",
                DT::DTOutput("data_table",width="100%"))
            )
          )
        )
      ),
      shiny::tabPanel("Plots", icon=shiny::icon("chart-bar"),
        shiny::div(class="container-fluid py-4",
          shiny::uiOutput("plots_no_data_ui"),
          shiny::conditionalPanel("output.has_data",
            shiny::fluidRow(
              shiny::column(3,
                shiny::radioButtons("plot_type","Plot type",
                  choices=c("Traffic light"="traffic","Summary bar"="summary","NOS star"="nos_star","Forest + ROB"="forest"),
                  selected="traffic"),
                shiny::selectInput("colour_palette","Colour palette",
                  choices=c("Cochrane"="cochrane","Colourblind-safe"="colourblind"),selected="cochrane",width="100%"),
                shiny::checkboxInput("show_overall","Include Overall domain",value=TRUE),
                shiny::checkboxInput("show_labels","Show judgement labels",value=FALSE),
                shiny::numericInput("null_value","Null value",value=0,step=.1,width="100%"),
                shiny::textInput("x_lab","X-axis label",value="Effect size",width="100%"),
                shiny::tags$hr(),
                shiny::selectInput("dl_format","Format",choices=c("PNG"="png","SVG"="svg","PDF"="pdf"),selected="png",width="100%"),
                shiny::numericInput("dl_width","Width (in)",value=10,min=3,max=40,step=.5),
                shiny::numericInput("dl_height","Height (in)",value=6,min=2,max=40,step=.5),
                shiny::numericInput("dl_dpi","DPI",value=300,min=72,max=600,step=50,width="100%"),
                shiny::downloadButton("dl_plot","Download figure",class="btn btn-primary btn-sm w-100 mt-1"),
                shiny::tags$hr(),
                shiny::selectInput("report_format","Report format",choices=c("Word (.docx)"="docx","PDF (.pdf)"="pdf"),selected="docx",width="100%"),
                shiny::textInput("report_title","Title",value="Risk-of-Bias Assessment",width="100%"),
                shiny::textInput("report_author","Author",value="",width="100%"),
                shiny::downloadButton("dl_report","Generate report",class="btn btn-success btn-sm w-100 mt-1")
              ),
              shiny::column(9,
                shinycssloaders::withSpinner(
                  shiny::plotOutput("rob_plot",width="100%",height="auto"),
                  type=4,color="#2C3E50",size=.8),
                shiny::uiOutput("plot_error_ui")
              )
            )
          )
        )
      ),
      shiny::tabPanel("About", icon=shiny::icon("circle-info"),
        shiny::div(class="container py-4",
          shiny::h4("About robview"),
          shiny::p("Ground-up redesign of robvis fixing all known issues, supporting 14 assessment tools."),
          shiny::h6("Author: Mohammad T. Abuawwad, Data Science Dept., PSUT"),
          shiny::tags$a("GitHub Repository",href="https://github.com/abuawwadmhmd-art/robview",target="_blank")
        )
      )
    )
  }),
  server = function(input, output, session) {
    .is_nos <- function(tool) tool %in% c("NOS-Cohort","NOS-CaseControl","NOS-CrossSectional")
    .tool_label <- function(tool) {
      lbl <- c(ROB2="RoB 2",`ROB2-Cluster`="RoB 2 (Cluster)",`ROBINS-I`="ROBINS-I",
        `ROBINS-E`="ROBINS-E",`QUADAS-2`="QUADAS-2",`QUADAS-C`="QUADAS-C",
        QUIPS="QUIPS",ROBIS="ROBIS",PROBAST="PROBAST",`NOS-Cohort`="NOS - Cohort",
        `NOS-CaseControl`="NOS - Case-Control",`NOS-CrossSectional`="NOS - Cross-Sectional",
        GRADE="GRADE",Generic="Generic")[[tool]]
      if (is.null(lbl)) tool else lbl
    }
    .example_key <- function(tool) switch(tool,
      ROB2="data_rob2",`ROB2-Cluster`="data_rob2",`ROBINS-I`="data_robins_i",
      `ROBINS-E`="data_robins_e",`QUADAS-2`="data_quadas2",`QUADAS-C`="data_quadas_c",
      QUIPS="data_quips",ROBIS="data_robis",PROBAST="data_probast",
      `NOS-Cohort`="data_nos_cohort",`NOS-CaseControl`="data_nos_cc",
      `NOS-CrossSectional`="data_nos_cs",GRADE="data_grade",Generic="data_rob2",NULL)
    .read_file <- function(path, ext) {
      if (tolower(ext)=="csv") utils::read.csv(path,stringsAsFactors=FALSE,check.names=FALSE)
      else if (tolower(ext) %in% c("xlsx","xls")) {
        if (!requireNamespace("readxl",quietly=TRUE)) stop("Install readxl to read Excel files.")
        as.data.frame(readxl::read_excel(path),stringsAsFactors=FALSE)
      } else stop("Unsupported file type: ",ext)
    }
    .write_xlsx <- function(df, path) {
      if (requireNamespace("openxlsx",quietly=TRUE)) openxlsx::write.xlsx(df,path)
      else if (requireNamespace("writexl",quietly=TRUE)) writexl::write_xlsx(df,path)
      else stop("Install openxlsx or writexl to export Excel files.")
    }
    rv <- shiny::reactiveValues(data=NULL,tool="ROB2",selected=NULL,plot_err=NULL)
    shiny::observeEvent(input$tool,{
      rv$data<-NULL; rv$selected<-NULL; rv$tool<-input$tool; rv$plot_err<-NULL
      if (.is_nos(input$tool)) shiny::updateRadioButtons(session,"plot_type",selected="nos_star")
      else if (input$plot_type=="nos_star") shiny::updateRadioButtons(session,"plot_type",selected="traffic")
    },ignoreInit=TRUE)
    shiny::observeEvent(input$go_data,shiny::updateTabsetPanel(session,"navbar",selected="Data"))
    shiny::observeEvent(input$load_example,{
      key <- .example_key(input$tool)
      if (is.null(key)){shiny::showNotification("No example data for this tool.",type="warning");return()}
      df <- tryCatch(as.data.frame(robview::rob_example_data(key),stringsAsFactors=FALSE),
        error=function(e){shiny::showNotification(e$message,type="error");NULL})
      if (!is.null(df)){rv$data<-df;rv$selected<-NULL
        shiny::showNotification(paste0("Loaded ",nrow(df)," studies for ",.tool_label(input$tool)),type="message",duration=3)}
    })
    shiny::observeEvent(input$upload_file,{
      shiny::req(input$upload_file)
      df <- tryCatch(.read_file(input$upload_file$datapath,tools::file_ext(input$upload_file$name)),
        error=function(e){shiny::showNotification(paste("Read error:",e$message),type="error");NULL})
      if (!is.null(df)){rv$data<-df;rv$selected<-NULL
        shiny::showNotification(paste0("Loaded ",nrow(df)," rows from ",input$upload_file$name),type="message",duration=3)}
    })
    shiny::observeEvent(input$add_study,{
      shiny::req(rv$data)
      new_row <- rv$data[1,,drop=FALSE]
      default <- if(.is_nos(rv$tool)) "0" else "Low"
      for(j in seq_along(new_row)) new_row[1,j]<-default
      new_row[[1]]<-paste0("Study ",nrow(rv$data)+1)
      rv$data<-rbind(rv$data,new_row); rownames(rv$data)<-NULL
    })
    shiny::observeEvent(input$delete_study,{
      shiny::req(rv$data)
      if(length(rv$selected)==0){shiny::showNotification("Select a row first.",type="warning");return()}
      idx<-rv$selected[rv$selected>=1 & rv$selected<=nrow(rv$data)]
      if(length(idx)>0){rv$data<-rv$data[-idx,,drop=FALSE];rownames(rv$data)<-NULL;rv$selected<-NULL}
    })
    shiny::observeEvent(input$data_table_rows_selected,{rv$selected<-input$data_table_rows_selected})
    shiny::observeEvent(input$data_table_cell_edit,{
      info<-input$data_table_cell_edit; row<-info$row; col<-info$col+1; val<-as.character(info$value)
      if(row>=1&&row<=nrow(rv$data)&&col>=1&&col<=ncol(rv$data)) rv$data[row,col]<-val
    })
    output$has_data <- shiny::reactive({!is.null(rv$data)&&nrow(rv$data)>0})
    shiny::outputOptions(output,"has_data",suspendWhenHidden=FALSE)
    output$data_empty_state <- shiny::renderUI({
      if(is.null(rv$data)||nrow(rv$data)==0)
        shiny::div(class="text-center text-muted py-5",
          shiny::icon("table",style="font-size:3rem;"),
          shiny::p(shiny::tags$strong("No data loaded yet.")),
          shiny::p(class="small","Upload a CSV/Excel file or click Load example data."))
    })
    output$plots_no_data_ui <- shiny::renderUI({
      if(is.null(rv$data)||nrow(rv$data)==0)
        shiny::div(class="alert alert-warning text-center mt-2",
          shiny::icon("triangle-exclamation")," ",
          shiny::tags$strong("No data loaded.")," Go to the Data tab first.")
    })
    output$data_table <- DT::renderDT({
      shiny::req(rv$data)
      DT::datatable(rv$data,selection="single",editable=list(target="cell"),rownames=FALSE,
        class="table table-hover table-sm table-bordered",
        options=list(pageLength=25,scrollX=TRUE,dom="tip"))
    })
    rob_plot_obj <- shiny::reactive({
      shiny::req(rv$data,nrow(rv$data)>0); rv$plot_err<-NULL
      withCallingHandlers(tryCatch(switch(input$plot_type,
        traffic  = robview::rob_traffic_light(rv$data,tool=input$tool,colour=input$colour_palette,overall=isTRUE(input$show_overall),label=isTRUE(input$show_labels),quiet=TRUE),
        summary  = robview::rob_summary(rv$data,tool=input$tool,colour=input$colour_palette,overall=isTRUE(input$show_overall),quiet=TRUE),
        nos_star = {if(!.is_nos(input$tool))stop("NOS star only for NOS tools.");robview::rob_nos_star(rv$data,tool=input$tool,quiet=TRUE)},
        forest   = {if(!"Effect"%in%names(rv$data))stop("Forest+ROB requires an Effect column.");robview::rob_forest(rv$data,tool=input$tool,null_value=input$null_value,colour=input$colour_palette,quiet=TRUE)},
        stop("Unknown plot type.")),
        error=function(e){rv$plot_err<-conditionMessage(e);NULL}),
        warning=function(w)invokeRestart("muffleWarning"))
    })
    plot_height <- shiny::reactive({
      if(is.null(rv$data)) return(400)
      n<-nrow(rv$data)
      switch(input$plot_type,traffic=max(320,n*46+130),summary=max(320,n*28+160),
        nos_star=max(320,n*44+100),forest=max(380,n*44+160),400)
    })
    output$rob_plot <- shiny::renderPlot({p<-rob_plot_obj();shiny::req(p);print(p)},height=function()plot_height())
    output$plot_error_ui <- shiny::renderUI({
      shiny::req(rv$plot_err)
      shiny::div(class="alert alert-warning mt-3 small",
        shiny::icon("triangle-exclamation")," ",shiny::tags$strong("Plot error: "),rv$plot_err)
    })
    output$dl_plot <- shiny::downloadHandler(
      filename=function()paste0("robview_",input$plot_type,"_",Sys.Date(),".",input$dl_format),
      content=function(file){p<-rob_plot_obj();shiny::req(p)
        tmp<-tempfile(fileext=paste0(".",input$dl_format))
        tryCatch({robview::rob_save(p,tmp,width=input$dl_width,height=input$dl_height,dpi=input$dl_dpi,bg="white");file.copy(tmp,file,overwrite=TRUE)},
          error=function(e)shiny::showNotification(e$message,type="error"))})
    output$dl_data <- shiny::downloadHandler(
      filename=function()paste0("robview_data_",Sys.Date(),".csv"),
      content=function(file){shiny::req(rv$data);utils::write.csv(rv$data,file,row.names=FALSE)})
    output$dl_data_xlsx <- shiny::downloadHandler(
      filename=function()paste0("robview_data_",Sys.Date(),".xlsx"),
      content=function(file){shiny::req(rv$data)
        tryCatch(.write_xlsx(rv$data,file),error=function(e)shiny::showNotification(e$message,type="error"))})
    output$dl_template <- shiny::downloadHandler(
      filename=function()paste0("robview_template_",input$tool,".csv"),
      content=function(file){
        rv_tools<-tryCatch(utils::getFromNamespace(".rv_tools","robview"),error=function(e)NULL)
        if(is.null(rv_tools)||is.null(rv_tools[[input$tool]])){utils::write.csv(data.frame(Study=character()),file,row.names=FALSE);return()}
        domains<-rv_tools[[input$tool]]$domains; domains<-domains[domains!="Overall"]
        df<-as.data.frame(matrix(NA_character_,nrow=3,ncol=length(domains)+1),stringsAsFactors=FALSE)
        colnames(df)<-c("Study",domains); df$Study<-paste0("Study ",seq_len(3))
        default<-if(.is_nos(input$tool))"0" else "Low"
        for(j in seq_along(domains))df[[j+1]]<-default
        utils::write.csv(df,file,row.names=FALSE)})
    output$dl_report <- shiny::downloadHandler(
      filename=function()paste0("rob_report_",Sys.Date(),".",input$report_format),
      content=function(file){shiny::req(rv$data)
        tmp<-tempfile(fileext=paste0(".",input$report_format))
        tryCatch({robview::rob_report(rv$data,tool=input$tool,output_file=tmp,
          output_format=input$report_format,title=input$report_title,author=input$report_author,quiet=TRUE)
          file.copy(tmp,file,overwrite=TRUE)},
          error=function(e)shiny::showNotification(e$message,type="error",duration=15))})
  }
)
',
"inst/shiny/robview/app.R")

# Verify
cat("Line 1:", readLines("inst/shiny/robview/app.R", n=1), "\n")
cat("Line 3:", readLines("inst/shiny/robview/app.R", n=3)[3], "\n")
cat("Total lines:", length(readLines("inst/shiny/robview/app.R")), "\n")
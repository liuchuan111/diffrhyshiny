library(shiny)
library(shinydashboard)
library(DT)
library(shinycssloaders)
library(shinyWidgets)
library(fresh) 
library(plotly)


source("On-Off_SwitchButton/Rsource/SwitchButton.R", local = TRUE)
source("methods/batch_runner.R", local = TRUE)
source("methods/analysis_file.R", local = TRUE)
source("tutorial_ui.R", local = TRUE)

options(shiny.maxRequestSize = analysis_file_limit)

#--------自定义主题-----------
DRtheme <- create_theme(
  adminlte_color(
    light_blue = "#2c3e50",
    blue = "#3498db",
    green = "#27ae60",
    red = "#e74c3c",
    yellow = "#f39c12",
    purple = "#8e44ad",
    teal = "#16a085"
  ),
  adminlte_sidebar(
    width = "400px",
    dark_bg = "#2c3e50",
    dark_hover_bg = "#34495e",
    dark_color = "#ecf0f1"
  ),
  adminlte_global(
    content_bg = "#f8f9fa",
    box_bg = "#ffffff",
    info_box_bg = "#ffffff"
  )
)


ui <- tagList(
  tags$head(tags$title("Welcome to DiffRhyShiny")),#为浏览器添加标签页名
  
  dashboardPage(
    skin = "blue",
    #--------Header(标题栏)-----
    dashboardHeader(
      title = div(
        style = "display: flex; align-items: center; margin-left: 30px;", 
        icon("clock", style = "margin-right: 8px;"),
        "DiffRhyShiny"
      ),
      titleWidth = 350,
      tags$li(
        class = "dropdown",
        tags$style(HTML("
      .main-header .logo {
        height: 50px;
        line-height: 50px;
        padding: 0 15px;
      }
      .main-header .logo a {
        font-size: 18px !important;
      }
    "))
      )
    ),
    
    #--------Sidebar(侧边栏)----
    dashboardSidebar(
      width = 400,
      sidebarMenu(
        id = "sidebar",
        style = "font-size: 17px;",
        
        div(style = "margin-top: 15px;"),
        menuItem("Introduction", tabName = "Introduction", icon = icon("home")),
        menuItem("Tutorial", tabName = "Tutorial", icon = icon("book-open")),
        menuItem("Data Upload", tabName = "Data_Upload", icon = icon("upload")),
        menuItem("Run Multiple Methods", tabName = "Run_Selected", icon = icon("play-circle")),
        
        div(style = "padding: 12px 15px 5px 15px; margin: 3px 10px;",
            h4("Run Individual Method", style = "font-weight: 900; margin-bottom: 0px;")),
        menuItem("dryR", tabName = "dryR", icon = icon("chart-bar")),
        menuItem("compareRhythms", tabName = "compareRhythms", icon = icon("sitemap")),
        menuItem("DiffCircaPipeline", tabName = "DiffcircaPipeline", icon = icon("project-diagram")),
        menuItem("diffCircadian", tabName = "diffCircadian", icon = icon("cogs")),
        menuItem("LimoRhyde", tabName = "LimoRhyde",icon = icon("ruler-combined")),
        menuItem("DODR", tabName = "DODR",icon = icon("calculator")),
        menuItem("CircaCompare", tabName = "CircaCompare", icon = icon("exchange-alt")),
        hr(class="sidebarsplitter"), #界限
        menuItem("Summary", tabName = "Summary",icon = icon("chart-pie")),
        hr(class="sidebarsplitter"),
        
        tags$div(
          style = "max-width: 300px; word-wrap: break-word; word-break: break-word; white-space: normal; overflow-x: hidden;",
          tableOutput("summaryTable")
        )
      )
    ),
    
    #--------Body(展示栏)------
    dashboardBody(
      use_theme(DRtheme),  # 应用自定义主题
      
      tags$head(
        tags$link(rel = "stylesheet", type = "text/css", href = "button.css"),
        tags$link(rel = "stylesheet", type = "text/css", href = "interface.css"),
        tags$script(src = paste0("analysis-file.js?v=", tools::md5sum("www/analysis-file.js"))),
        tags$style(HTML("
        /* 全局样式优化 */
        body {
          font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
          font-size: 17px;
        }
        
        /* 盒子样式 */
        .box {
          border-radius: 10px;
          box-shadow: 0 2px 10px rgba(0,0,0,0.08);
          border: 1px solid #e0e0e0;
        }
        
        .box-header {
          border-top-left-radius: 10px !important;
          border-top-right-radius: 10px !important;
          padding: 15px;
        }
        
        .box-title {
          font-weight: 600;
          font-size: 18px;
        }
        
        /* 表格样式优化 */
        .dataTables_wrapper {
          font-size: 16px;
        }
        
        table.dataTable {
          border-collapse: separate;
          border-spacing: 0;
        }
        
        table.dataTable thead th {
          background-color: #f8f9fa;
          border-bottom: 2px solid #dee2e6;
          font-weight: 600;
          padding: 12px 10px;
        }
        
        table.dataTable tbody td {
          padding: 10px;
          border-top: 1px solid #f0f0f0;
        }
        
        table.dataTable tbody tr:hover {
          background-color: #f5f9ff !important;
        }
        
        /* 按钮样式优化 */
        .btn {
          border-radius: 6px;
          font-weight: 500;
          padding: 8px 20px;
          transition: all 0.3s ease;
        }
        
        .btn:hover {
          transform: translateY(-1px);
          box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        }
        
        .btn-primary {
          background-color: #3498db;
          border-color: #3498db;
        }
        
        .btn-success {
          background-color: #27ae60;
          border-color: #27ae60;
        }
        
        .btn-info {
          background-color: #17a2b8;
          border-color: #17a2b8;
        }
        
        /* 输入控件样式 */
        .form-control, .selectize-input {
          border-radius: 6px;
          border: 1px solid #ced4da;
          padding: 8px 12px;
        }
        
        .form-control:focus, .selectize-input.focus {
          border-color: #3498db;
          box-shadow: 0 0 0 0.2rem rgba(52, 152, 219, 0.25);
        }
        
        /* 标签样式 */
        .control-label {
          font-weight: 600;
          color: #495057;
          margin-bottom: 5px;
        }
        
        /* 侧边栏优化 */
        /* 只固定侧边栏：向下滚动时侧边栏悬挂在左上角，不随内容一起滚动 */
        .main-sidebar {
          position: fixed;
          height: 100%;
          left: 0;
          overflow-y: auto;
        }
        
        .sidebar-menu li a {
          border-radius: 5px;
          margin: 3px 10px;
          padding: 12px 15px !important;
        }
        
        .sidebar-menu li.active > a {
          background-color: #3498db !important;
          color: white !important;
          box-shadow: 0 2px 8px rgba(52, 152, 219, 0.3);
        }
        
        .sidebar-menu li a:hover {
          background-color: #f8f9fa;
        }
        
        /* 进度条和加载动画 */
        .shiny-spinner-output-container .load-container {
          margin-top: 30px;
        }
        
        /* 标签页样式 */
        .nav-tabs-custom .nav-tabs li.active a {
          border-top-color: #3498db;
          color: #3498db;
          font-weight: 600;
        }
        
        /* 卡片样式 */
        .card {
          border-radius: 10px;
          border: none;
          box-shadow: 0 2px 10px rgba(0,0,0,0.08);
        }
        
        /* 提示框样式 */
        .alert {
          border-radius: 8px;
          border: none;
        }
      "))
      ),
      tags$style(HTML(" #调整上传数据的上传按钮和文本宽度一致
    /* 对齐fileInput的按钮和文本框 */
    .btn-file {
      height: 38px;
      line-height: 24px;
    }
  
    /* 调整文本框高度 */
    .form-control {
      height: 38px;
    }
  
    /* 确保整个fileInput容器内元素对齐 */
    .shiny-input-container {
      margin-top: 5px;
    }
  ")),
      
      tabItems(
        # 在UI部分的tabItems中添加Introduction展示栏
        # 放在tabItems的第一个位置
        
        #---------"Introduction"展示栏-----
        tabItem(tabName = "Introduction",
                # 主标题区域
                div(
                  style = "text-align: center; padding: 30px 20px; background: linear-gradient(135deg, #3c8dbc 0%, #2c3e50 100%); color: white; border-radius: 10px; margin-bottom: 30px;",
                  h1("Differential Rhythmicity Analysis Platform", style = "font-size: 36px; font-weight: bold; margin-bottom: 15px;"),
                  p("Integrated analysis tool with seven mainstream methods", style = "font-size: 18px; margin-top: 10px;")
                ),
                
                # 平台介绍卡片
                fluidRow(
                  column(
                    width = 12,
                    box(
                      title = tagList(icon("info-circle"), "Platform Introduction"),
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = FALSE,
                      style = "border-top: 3px solid #3c8dbc; margin-bottom: 25px;",
                      div(
                        style = "font-size: 17px; line-height: 1.7; padding: 20px 25px;",
                        tags$p(HTML("<strong style='color: #3c8dbc;'>Welcome to the Differential Rhythmicity Analysis Platform!</strong>")),
                        p("This platform is an interactive web tool that integrates seven mainstream differential rhythmicity analysis methods, designed specifically for biological rhythm researchers."),
                        p("With this platform, you can:"),
                        tags$ul(
                          style = "padding-left: 22px; margin-bottom: 25px;",
                          tags$li("Upload your own time-series expression data (e.g., gene expression, protein expression, etc.)"),
                          tags$li("Select the most suitable analysis method based on your data characteristics"),
                          tags$li("Run multiple analysis methods in one-stop and compare results"),
                          tags$li("Visualize analysis results and export high-quality charts and data")
                        ),
                        hr(style = "border-color: #e0e0e0; margin: 25px 0;"),
                        h4("Main Features", style = "color: #3c8dbc; margin-top: 0; font-weight: 600;"),
                        tags$ul(
                          style = "padding-left: 22px; margin-bottom: 0;",
                          tags$li(strong("Comprehensive Method Coverage:"), "Integrates seven mainstream differential rhythmicity analysis methods"),
                          tags$li(strong("User-Friendly Interface:"), "No programming experience required, click to complete analysis"),
                          tags$li(strong("Real-time Results Display:"), "Interactive tables and graphical results display"),
                          tags$li(strong("Batch Data Processing:"), "Supports simultaneous analysis of thousands of genes/proteins"),
                          tags$li(strong("Flexible Parameter Adjustment:"), "Adjust analysis parameters according to experimental design"),
                          tags$li(strong("One-click Export Function:"), "Easily export analysis results and charts")
                        )
                      )
                    )
                  )
                ),
                
                # 方法特性对比表格部分 
                fluidRow(
                  column(
                    width = 12,
                    box(
                      title = tagList(icon("flask"), "Method Feature Comparison Overview"),
                      status = "success",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      collapsed = FALSE,
                      style = "margin-bottom: 25px;",
                      div(
                        style = "font-size: 17px; padding: 0 10px;",
                        
                        # 方法对比表格
                        h5("Comparison of Seven Differential Rhythmicity Analysis Methods", style = "color: #2c3e50; margin-bottom: 15px; font-weight: 600;"),
                        
                        # 使用DT创建交互式表格
                        DTOutput("methods_comparison_table"),
                        
                        # 表格说明
                        div(
                          style = "background-color: #f8f9fa; padding: 15px; border-radius: 8px; margin-top: 20px; border-left: 4px solid #5cb85c;",
                          h6(icon("info-circle"), "Table Explanation:", style = "color: #5cb85c; margin-top: 0; font-weight: 600;"),
                          tags$ul(
                            style = "padding-left: 20px; margin-bottom: 5px; font-size: 16px;",
                            tags$li(strong("Differential A/Phase/M:"), "Denotes differential analysis of amplitude, phase, and mesor (mean level), respectively."),
                            tags$li(strong("Differential Fit:"), "Assessment of differences in model goodness-of-fit."),
                            tags$li(strong("Overall Rhythmicity Difference:"), "Statistical test for overall differences in rhythmic patterns."),
                            tags$li(strong("Rhythm Classification:"), "Categorization of genes into specific rhythmic patterns (e.g., RhyI, RhyII, RhyBoth, Arrhy, etc.)."),
                            tags$li(strong("√:"), "Indicates that the method supports this specific function or provides the corresponding parameter."),
                            tags$li(strong("Normalized:"), "Continuous data adjusted for technical variations (TPM, CPM, FPKM, etc.)."),
                            tags$li(strong("Raw Counts:"), "Unprocessed integer read counts.")
                          )
                        )
                      )
                    )
                  )
                ),
                
                # 三个并列的Box: 数据准备提示、方法选择建议、快速开始
                fluidRow(
                  # 数据准备提示 Box
                  column(
                    width = 4,
                    box(
                      title = tagList(icon("database"), "Data Preparation Tips"),
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      style = "height: 100%; border-top: 3px solid #3c8dbc;",
                      div(
                        style = "font-size: 17px; line-height: 1.7; padding: 15px;",
                        p("All methods accept normalized data.", style = "font-weight: 600;"),
                        h5("Recommended data preprocessing:", style = "color: #3c8dbc; font-weight: 600; margin-top: 5px;"),
                        tags$ul(
                          style = "padding-left: 20px; margin-bottom: 5px;",
                          tags$li("Principal component analysis (PCA) to check for batch effects"),
                          tags$li("Filter low-quality or low-expression genes"),
                          tags$li("Data normalization/standardization processing")
                        )
                      )
                    )
                  ),
                  
                  # 方法选择建议 Box
                  column(
                    width = 4,
                    box(
                      title = tagList(icon("lightbulb"), "Method Selection Recommendations"),
                      status = "warning",
                      solidHeader = TRUE,
                      width = 12,
                      style = "height: 100%; border-top: 3px solid #f39c12;",
                      div(
                        style = "font-size: 17px; line-height: 1.7; padding: 15px;",
                        h5("Select based on analysis needs:", style = "color: #f39c12; font-weight: 600; margin-top: 5px;"),
                        tags$ul(
                          style = "padding-left: 20px; margin-bottom: 20px; line-height: 1.6;",
                          
                          tags$li(
                            strong("Handling missing data:"), "DiffCircaPipeline",
                            tags$br(),
                            tags$small(style = "color: #666;", "Optimized for irregular sampling or missing observations.")
                          ),
                          
                          tags$li(
                            style = "margin-top: 10px;",
                            strong("Detailed parametric characterization:"), "DiffCircaPipeline, diffCircadian, CircaCompare",
                            tags$br(),
                            tags$small(style = "color: #666;", "Quantifies specific changes in Amplitude, Phase, and Mesor.")
                          ),
                          
                          tags$li(
                            style = "margin-top: 10px;",
                            strong("Rhythmicity pattern categorization:"), "DiffCircaPipeline, compareRhythms, dryR",
                            tags$br(),
                            tags$small(style = "color: #666;", "Classifies genes into biological categories like gain or loss of rhythm.")
                          ),
                          
                          tags$li(
                            style = "margin-top: 10px;",
                            strong("Multiple group comparisons:"), "dryR",
                            tags$br(),
                            tags$small(style = "color: #666;", "Designed for complex setups involving three or more experimental conditions.")
                          ),
                          
                          tags$li(
                            style = "margin-top: 10px;",
                            strong("Resilience to noise:"), "DODR, LimoRhyde",
                            tags$br(),
                            tags$small(style = "color: #666;", "Robust detection for datasets with high variability or outliers.")
                          ),
                          
                          tags$li(
                            style = "margin-top: 10px;",
                            strong("Longitudinal & repeated measures:"), "compareRhythms",
                            tags$br(),
                            tags$small(style = "color: #666;", "Designed to accommodate studies where individuals are sampled repeatedly over time.")
                          )
                        )
                        # tags$ul(
                        #   style = "padding-left: 20px; margin-bottom: 20px;",
                        #   tags$li(strong("Handling missing data:"), "DiffCircaPipeline"),
                        #   tags$li(strong("Detailed parametric characterization:"), "DiffCircaPipeline, diffCircadian, CircaCompare"),
                        #   tags$li(strong("Rhythmicity pattern categorization:"), "DiffCircaPipeline, compareRhythms, dryR"),
                        #   tags$li(strong("Multiple group comparisons:"), "dryR"),
                        #   tags$li(strong("Resilience to noise:"), "DODR, LimoRhyde"),
                        #   tags$li(strong("Longitudinal & repeated measures:"), "compareRhythms")
                        # )
                      )
                    )
                  ),
                  
                  # 快速开始 Box
                  column(
                    width = 4,
                    box(
                      title = tagList(icon("play-circle"), "Quick Start"),
                      status = "info",
                      solidHeader = TRUE,
                      width = 12,
                      style = "height: 100%; border-top: 3px solid #17a2b8;",
                      div(
                        style = "font-size: 17px; line-height: 1.7; padding: 15px;",
                        h5("Three steps to complete your analysis:", style = "color: #17a2b8; font-weight: 600; margin-top: 5px; margin-bottom: 15px;"),
                        tags$ol(
                          style = "padding-left: 22px; margin-bottom: 20px;",
                          tags$li(strong("Data Upload:"), "Upload CSV-formatted time-series files on the", tags$code("Data Upload"), "page."),
                          tags$li(strong("Run Methods."), "Use", tags$code("Run Multiple Methods"), "to run methods sequentially, or choose a method under", tags$code("Run Individual Method"), "to configure and run it on its own."),
                          tags$li(strong("View and Download Results."), "Download batch results from Run Status. For an individual run, view and download results on the method page.")
                        ),
                        div(
                          style = "margin-top: 15px; padding-top: 10px; border-top: 1px dashed #ddd;",
                          tags$span(style = "color: #17a2b8; margin-right: 5px;", icon("info-circle")),
                          strong("Comprehensive Comparison:"), 
                          "If multiple methods are selected, visit the", tags$code("Summary"), "page to compare results across different algorithms."
                        )
                      )
                    )
                  )
                ),
                
                # 技术支持部分
                fluidRow(
                  column(
                    width = 12,
                    div(
                      style = "text-align: center; padding: 25px; background-color: #f8f9fa; border-radius: 6px; margin-top: 30px; border-top: 1px solid #e9ecef; color: #6c757d; font-size: 16px;",
                      p(style = "margin-bottom: 8px;",
                        "For any questions or suggestions, please contact:",
                        tags$strong("liuchuan@cqupt.edu.cn")
                      ),
                      hr(style = "width: 100px; margin: 15px auto; border-color: #dee2e6;"),
                      p("© 2026 Differential Rhythmicity Analysis Platform | Version 1.0.1",
                        style = "margin-top: 10px; font-size: 16px; color: #adb5bd;")
                    )
                  )
                )
        ),
        
        #---------"Tutorial"展示栏-----
        tutorial_tab,
        #---------"Data_Upload"的展示栏-----
        tabItem(tabName = "Data_Upload",
                fluidRow( 
                  column(  #放在左侧
                    width = 5,
                    box(
                      title = tagList(icon("lightbulb"), "Data Requirements"),  # 数据要求+图标
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      style = "background-color: #f9fbfd; border-radius: 10px; border: 1px solid #dce3eb;",
                      div(
                        style = "font-size: 17px; line-height: 1.8; padding: 20px;",
                        h5("File Format:", style = "color: #3498db; margin-top: 0;"),
                        tags$ul(
                          style = "list-style-type: none; padding-left: 0;",
                          tags$li(icon("file-csv", style = "color: #27ae60;"), strong(" Format:"), " CSV file"),
                          tags$li(icon("dna", style = "color: #27ae60;"), strong(" First column:"), " Gene names"),
                          tags$li(icon("columns", style = "color: #27ae60;"), strong(" Column format:"), " group_time_rep (e.g., control_CT4_rep1)")
                        ),
                        hr(),
                        h5("Example Data Structure:", style = "color: #3498db;"),
                        pre("Gene,control_CT0,control_CT4,control_CT8
                      Gene1,10.2,15.6,12.3
                      Gene2,8.5,9.2,7.8
                      Gene3,12.1,14.5,13.2"),
                        downloadLink(
                          "downloadData",
                          tagList(icon("download"), " Download Example Data"),
                          style = "display: inline-block; margin-top: 15px; padding: 8px 16px; background-color: #3498db; color: white; border-radius: 6px; text-decoration: none;"
                        )
                      )
                    )
                  ),
                  column( #上传数据：放在右侧
                    width = 7,
                    box(
                      title = tagList(icon("upload"), "Upload Data"),
                      status = "success",
                      solidHeader = TRUE,
                      width = 12,
                      div(
                        style = "padding: 20px;", 
                        fileInput("upload", "Choose CSV File",
                                  accept = ".csv",
                                  width = "100%",
                                  buttonLabel = "Browse...",
                                  placeholder = "No file selected") %>%
                          tagAppendAttributes(style = "margin-top: 10px;"),
                        fluidRow(
                          column(
                            width = 12,
                            numericInput("Period",  #设置周期
                                         tagList(icon("clock"), "Period"),
                                         value = 24, 
                                         min = 1,
                                         max = 30,
                                         step = 1,
                                         width = "100%")
                          )
                        ),
                        # 清空计算结果按钮
                        fluidRow(
                          column(
                            width = 12,
                            div(
                              style = "margin-top: 15px; padding-top: 15px; border-top: 1px solid #dee2e6;",
                              div(
                                style = "display: flex; align-items: center; justify-content: space-between;",
                                div(
                                  style = "flex: 1;",
                                  p("Clear all calculation results and start fresh with new data analysis.", 
                                    style = "margin: 0; color: #6c757d; font-size: 16px;")
                                ),
                                actionButton("clearResults", 
                                            tagList(icon("trash"), "Clear All Results"),
                                            style = "background: linear-gradient(135deg, #e74c3c 0%, #c0392b 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px; font-size: 16px;")
                              )
                            )
                          )
                        )
                      )
                    ),
                    
                    box(
                      title = tagList(icon("folder-open"), "Load Saved Analysis"),
                      status = "primary", solidHeader = TRUE, width = 12,
                      p("To reopen a previous analysis, choose the combined .diffrhy.json file downloaded from Run Multiple Methods. No separate CSV or rerun is needed. Loading the file replaces the current data and results."),
                      fileInput("analysis_file", "Choose saved analysis file (up to 50 MB)", accept = ".json", width = "100%"),
                      actionButton("load_analysis_file", "Load Saved Analysis", class = "btn-primary"),
                      div(role = "status", textOutput("analysisFileStatus"))
                    ),
                    # 数据预览
                    box(
                      title = tagList(icon("table"), "Data Preview"),
                      status = "info",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      collapsed = FALSE,
                      div(
                        style = "padding: 15px;",
                        withSpinner(DT::dataTableOutput("preview"), type = 4, color = "#3498db")
                      )
                    )
                  )
                )
        ),
        #---------"Run Multiple Methods"的展示栏---------
        tabItem(tabName = "Run_Selected",
                fluidRow(
                  column(
                    width = 12,
                    box(
                      title = tagList(icon("play-circle"), "Run Multiple Methods"),
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      div(
                        style = "padding: 20px;",
                        p("Select one or more methods to run sequentially using the current settings. Download each completed method's results from Run Status and open Summary to visualize and compare results.",
                          style = "color: #6c757d; font-size: 17px; margin-bottom: 20px;"),
                        checkboxGroupInput(
                          "batch_methods",
                          label = tagList(icon("tasks"), "Methods to run"),
                          choices = c(
                            "dryR" = "dryR",
                            "compareRhythms" = "compareRhythms",
                            "DiffCircaPipeline" = "DiffcircaPipeline",
                            "diffCircadian" = "diffcircadian",
                            "LimoRhyde" = "LimoRhyde",
                            "DODR" = "DODR",
                            "CircaCompare" = "circacompare"
                          ),
                          width = "100%"
                        ),
                        div(
                          style = "margin-top: 15px;",
                          actionButton("select_all_methods", tagList(icon("check-double"), "Select All"),
                                       style = "margin-right: 10px;"),
                          actionButton("clear_all_methods", tagList(icon("times"), "Clear"),
                                       style = "margin-right: 10px;"),
                          uiOutput("batchRunActionButton")
                        ),
                        hr(),
                        h5(tagList(icon("info-circle"), "Run Status"), style = "color: #3498db;"),
                        uiOutput("batchRunCurrentStatus"),
                        div(
                          class = "analysis-file-card",
                          h5(tagList(icon("download"), "Save Combined Analysis")),
                          p("Save the current dataset and all completed method results in one file. Reopen it later in Data Upload → Load Saved Analysis. The file includes your original expression data; keep it private."),
                          checkboxInput("auto_download_analysis", "Download automatically when the batch finishes", value = TRUE, width = "100%"),
                          conditionalPanel("output.analysisFileAvailable",
                            downloadButton("download_analysis_file", "Download Combined Analysis")),
                          p("If your browser blocks automatic downloads, use the download button before leaving this page.", class = "text-muted")
                        ),
                        withSpinner(DTOutput("batchRunStatusTable"), type = 4, color = "#3498db"),
                        uiOutput("batchResultsDiagnostic")
                      )
                    )
                  )
                )
        ),
        #---------"DODR"的展示栏---------
        tabItem(tabName = "DODR",
                uiOutput("dodr_text"),
                
                fluidRow(
                  # 左侧参数设置
                  column(
                    width = 4,
                    box(
                      title = tagList(icon("cogs"), "Analysis Settings"),
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      div(
                        style = "padding: 20px;",
                        # DODR方法选择
                        pickerInput("dodr_method",
                                    tagList(icon("project-diagram"), "Select DODR Method(s)"),
                                    choices = c("Robust" = "robust", 
                                                "Least square" = "lsq", 
                                                "ANOVA" = "ANOVA", 
                                                "ScaleTest" = "scaleTest", 
                                                "HarmNoisePred" = "HarmNoisePred", 
                                                "All methods" = "all"),
                                    selected = "robust",
                                    options = pickerOptions(
                                      container = "body",
                                      actionsBox = TRUE,
                                      selectedTextFormat = "count > 2",
                                      style = "btn-primary"
                                    ),
                                    multiple = FALSE,#单选
                                    width = "100%"),
                        
                        # 方法说明
                        hr(),
                        div(
                          style = "background-color: #f8f9fa; padding: 15px; border-radius: 6px;",
                          h5(icon("lightbulb"), "Method Guidance:", style = "color: #3498db; margin-top: 0;"),
                          tags$ul(
                            style = "padding-left: 20px; margin-bottom: 0;",
                            tags$li(strong("Robust:"), "For data containing outliers"),
                            tags$li(strong("Least square:"), "For clean, normally distributed data"),
                            tags$li(strong("ANOVA:"), "Tests differences in phase and amplitude"),
                            tags$li(strong("ScaleTest:"), "Tests differences in noise levels"),
                            tags$li(strong("HarmNoisePred:"), "Combined scaleTest methods"),
                            tags$li(strong("All methods:"), "Run all available methods")
                          )
                        ),
                        
                        # 运行按钮
                        div(
                          style = "text-align: center; margin-top: 20px;",
                          actionButton("run_dodr",
                                       tagList(icon("play-circle"), "Run DODR Analysis"),
                                       style = "width: 100%; padding: 12px; background: linear-gradient(135deg, #3498db 0%, #2980b9 100%); color: white; border: none; border-radius: 6px;")
                        )
                      )
                    )
                  ),
                  
                  # 右侧结果展示
                  column(
                    width = 8,
                    # 运行按钮响应区域
                    div(
                      style = "text-align: center; margin: 20px 0;",
                      conditionalPanel(
                        condition = "!output.hasIndividual_DODR",
                        div(
                          style = "padding: 50px; background-color: #f8f9fa; border-radius: 8px; border: 2px dashed #dee2e6;",
                          icon("play-circle", "fa-3x", style = "color: #adb5bd; margin-bottom: 15px;"),
                          h4("Ready to Analyze", style = "color: #6c757d;"),
                          p("Click the 'Run DODR Analysis' button to start", style = "color: #6c757d;")
                        )
                      )
                    ),
                    
                    conditionalPanel(
                      condition = "output.hasIndividual_DODR",
                      box(
                        title = tagList(icon("table"), "Analysis Results"),
                        status = "success",
                        solidHeader = TRUE,
                        width = 12,
                        collapsible = TRUE,
                        collapsed = FALSE,
                        div(
                          style = "padding: 20px;",
                          div(
                            style = "text-align: right; margin-bottom: 15px;",
                            downloadButton("download_dodr",
                                           "Download Results",
                                           style = "background: linear-gradient(135deg, #27ae60 0%, #219653 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px;")
                          ),
                          withSpinner(DTOutput("dodr_result"), type = 4, color = "#3498db")
                        )
                      )
                    )
                  )
                )
        ),
        
        #---------"LimoRhyde"的展示栏--------
        tabItem(tabName = "LimoRhyde",
                uiOutput("limorhyde_text"),
                
                fluidRow(
                  # 左侧参数设置
                  column(
                    width = 4,
                    box(
                      title = tagList(icon("cogs"), "Analysis Settings"),
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      collapsed = FALSE,
                      div(
                        style = "padding: 20px;",
                        # nKnots设置
                        sliderInput("nKnots",
                                    tagList(icon("link"), "Number of Knots"),
                                    min = 2, 
                                    max = 6, 
                                    value = 3, 
                                    step = 1,
                                    width = "100%",
                                    post = " knots"),
                        
                        # 参数说明
                        hr(),
                        div(
                          style = "background-color: #f8f9fa; padding: 15px; border-radius: 6px; margin-top: 20px;",
                          h5(icon("info-circle"), "Parameter Guidance:", style = "color: #3498db; margin-top: 0;"),
                          tags$ul(
                            style = "padding-left: 20px; margin-bottom: 0;",
                            tags$li("Number of internal knots for the periodic spline for the time variable."),
                            tags$li("Higher values fit more complex and flexible curves"),
                            tags$li("Lower values produce smoother, less flexible curves"),
                            tags$li("Default value (3) is suitable for most circadian datasets")
                          )
                        ),
                        
                        # 运行按钮
                        div(
                          style = "text-align: center; margin-top: 20px;",
                          actionButton("run_limorhyde",
                                       tagList(icon("play-circle"), "Run LimoRhyde Analysis"),
                                       style = "width: 100%; padding: 12px; background: linear-gradient(135deg, #3498db 0%, #2980b9 100%); color: white; border: none; border-radius: 6px;")
                        )
                      )
                    )
                  ),
                  
                  # 右侧结果展示
                  column(
                    width = 8,
                    # 运行按钮响应区域
                    div(
                      style = "text-align: center; margin: 20px 0;",
                      conditionalPanel(
                        condition = "!output.hasIndividual_LimoRhyde",
                        div(
                          style = "padding: 50px; background-color: #f8f9fa; border-radius: 8px; border: 2px dashed #dee2e6;",
                          icon("play-circle", "fa-3x", style = "color: #adb5bd; margin-bottom: 15px;"),
                          h4("Ready to Analyze", style = "color: #6c757d;"),
                          p("Click the 'Run LimoRhyde Analysis' button to start", style = "color: #6c757d;")
                        )
                      )
                    ),
                    #结果展示
                    conditionalPanel(
                      condition = "output.hasIndividual_LimoRhyde",
                      box(
                        title = tagList(icon("table"), "Analysis Results"),
                        status = "success",
                        solidHeader = TRUE,
                        width = 12,
                        collapsible = TRUE,
                        collapsed = FALSE,
                        div(
                          style = "padding: 20px;",
                          div(
                            style = "text-align: right; margin-bottom: 15px;",
                            downloadButton("download_limorhyde",
                                           "Download Results",
                                           style = "background: linear-gradient(135deg, #27ae60 0%, #219653 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px;")
                          ),
                          withSpinner(DTOutput("limorhyde_result"), type = 4, color = "#3498db")
                        )
                      )
                    )
                  )
                )
        ),
        #---------"circacompre"的展示栏----------
        tabItem(tabName = "CircaCompare",
                uiOutput("circacompare_text"), #文字介绍
                
                # 运行按钮
                div(
                  style = "text-align: center; margin: 20px 0;",
                  actionButton("run_circacompare",
                               tagList(icon("play-circle"), "Run CircaCompare Analysis"),
                               style = "font-size: 16px; padding: 12px 30px; background: linear-gradient(135deg, #3498db 0%, #2980b9 100%); color: white; border: none; border-radius: 6px;")
                ),
                
                # 右侧结果展示
                column(
                  width = 12,
                  # 运行按钮响应区域
                  div(
                    style = "text-align: center; margin: 20px 0;",
                    conditionalPanel(
                      condition = "!output.hasIndividual_circacompare",
                      div(
                        style = "padding: 50px; background-color: #f8f9fa; border-radius: 8px; border: 2px dashed #dee2e6;",
                        icon("play-circle", "fa-3x", style = "color: #adb5bd; margin-bottom: 15px;"),
                        h4("Ready to Analyze", style = "color: #6c757d;"),
                        p("Click the 'Run CircaCompare Analysis' button to start", style = "color: #6c757d;")
                      )
                    )
                  ),
                  
                  # 结果展示
                  conditionalPanel(
                    condition = "output.hasIndividual_circacompare",
                    box(
                      title = tagList(icon("table"), "Analysis Results"),
                      status = "success",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      collapsed = FALSE,
                      div(
                        style = "padding: 20px;",
                        div(
                          style = "text-align: right; margin-bottom: 15px;",
                          downloadButton("download_circacompare",
                                         "Download Results",
                                         style = "background: linear-gradient(135deg, #27ae60 0%, #219653 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px;")
                        ),
                        withSpinner(DTOutput("circacompare_result"), type = 4, color =  "#3498db")
                      )
                    )
                  )
                )
        ),
        #---------"diffcircadian"的展示栏---------
        tabItem(tabName = "diffCircadian",
                uiOutput("diffcircadian_text"), #文字介绍
                
                fluidRow(
                  # 左侧参数设置
                  column(
                    width = 4,
                    box(
                      title = tagList(icon("cogs"), "Analysis Settings"),
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      div(
                        style = "padding: 20px;",
                        # 方法选择
                        pickerInput("diffcircadian_method", 
                                    tagList(icon("project-diagram"), "Statistical Method"),
                                    choices = c("LR" = "LR", "Wald" = "Wald"),
                                    selected = "LR",
                                    options = pickerOptions(
                                      container = "body",
                                      style = "btn-primary"
                                    ),
                                    width = "100%"),
                        
                        # 参数选择
                        pickerInput("type",
                                    tagList(icon("calculator"), "Parameters to Test"),
                                    choices = c("Amplitude" = "amplitude", 
                                                "Phase" = "phase", 
                                                "Mesor" = "basal", 
                                                "Fit" = "fit", 
                                                "All Parameters" = "all"),
                                    selected = "all",
                                    options = pickerOptions(
                                      container = "body",
                                      actionsBox = TRUE,
                                      selectedTextFormat = "count > 2"
                                    ),
                                    multiple = FALSE,
                                    width = "100%"),
                        
                        # 方法说明
                        hr(),
                        div(
                          style = "background-color: #f8f9fa; padding: 15px; border-radius: 6px;",
                          h5(icon("lightbulb"), "Method Guidance:", style = "color: #3498db; margin-top: 0;"),
                          p(strong("LR:"), "Likelihood Ratio test", style = "font-size: 16px;"),
                          p(strong("Wald:"), "Wald test", style = "font-size: 16px;"),
                          p("Choose 'All Parameters' for comprehensive analysis", style = "font-size: 16px;")
                        ),
                        
                        # 运行按钮
                        div(
                          style = "text-align: center; margin-top: 20px;",
                          actionButton("run_diffcircadian",
                                       tagList(icon("play-circle"), "Run diffCircadian Analysis"),
                                       style = "width: 100%; padding: 12px; background: linear-gradient(135deg, #3498db 0%, #2980b9 100%); color: white; border: none;")
                        )
                      )
                    )
                  ),
                  
                  # 右侧结果展示
                  column(
                    width = 8,
                    # 运行按钮响应区域
                    div(
                      style = "text-align: center; margin: 20px 0;",
                      conditionalPanel(
                        condition = "!output.hasIndividual_diffcircadian",
                        div(
                          style = "padding: 50px; background-color: #f8f9fa; border-radius: 8px; border: 2px dashed #dee2e6;",
                          icon("play-circle", "fa-3x", style = "color: #adb5bd; margin-bottom: 15px;"),
                          h4("Ready to Analyze", style = "color: #6c757d;"),
                          p("Click the 'Run diffCircadian Analysis' button to start", style = "color: #6c757d;")
                        )
                      )
                    ),
                    
                    # 右侧结果展示
                    conditionalPanel(
                      condition = "output.hasIndividual_diffcircadian",
                      box(
                        title = tagList(icon("table"), "Analysis Results"),
                        status = "success",
                        solidHeader = TRUE,
                        width = 12,
                        collapsible = FALSE,
                        div(
                          style = "padding: 20px;",
                          fluidRow(
                            column(
                              width = 12,
                              div(
                                style = "text-align: right; margin-bottom: 15px;",
                                downloadButton("download_diffcircadian",
                                               "Download Results",
                                               style = "background: linear-gradient(135deg, #27ae60 0%, #219653 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px;")
                              ),
                              withSpinner(DTOutput("diffcircadian_result"), type = 4, color = "#3498db")
                            )
                          )
                        )
                      )
                    )
                  )
                )
        ),
        
        #---------"DiffCircaPipeline"的展示栏----------
        tabItem(tabName = "DiffcircaPipeline",
                uiOutput("DiffcircaPipeline_text"),
                
                fluidRow(
                  # 左侧参数设置
                  column(
                    width = 4,
                    box(
                      title = tagList(icon("cogs"), "Analysis Settings"),
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      collapsed = FALSE,
                      div(
                        style = "padding: 20px;",
                        
                        # 方法选择
                        pickerInput("DiffcircaPipeline_method",
                                    tagList(icon("project-diagram"), "Statistical Method"),
                                    choices = c("Sidak_FS" = "Sidak_FS", 
                                                "Sidak_BS" = "Sidak_BS", 
                                                "VDA" = "VDA",
                                                "AWFisher" = "AWFisher"),
                                    selected = "Sidak_FS",
                                    options = pickerOptions(
                                      container = "body",
                                      style = "btn-primary"
                                    ),
                                    width = "100%"),
                        
                        # # 振幅阈值
                        # numericInput("amp.cutoff", 
                        #              tagList(icon("chart-line"), "Minimum Amplitude (log₂)"),
                        #              value = 0, 
                        #              min = 0,
                        #              width = "100%"),
                        
                        # 显著性水平
                        fluidRow(
                          column(
                            width = 6,
                            sliderInput("alpha",#判断单组节律，从而决定TOJR的结果
                                        tagList(icon("balance-scale"), "TOJR Threshold"),
                                        min = 0, max = 1, value = 0.05, step = 0.01,
                                        width = "100%")
                          ),
                          column(
                            width = 6,
                            sliderInput("alpha.FDR",##判断单组节律，从而决定TOJR.FDR的结果
                                        tagList(icon("filter"), "TOJR.FDR Threshold"),
                                        min = 0, max = 1, value = 0.05, step = 0.01,
                                        width = "100%")
                          )
                        ),
                        
                        # 参数选择
                        pickerInput("Par",
                                    tagList(icon("calculator"), "Parameters to Calculate"),
                                    choices = c("Amplitude" = "A", 
                                                "Phase" = "phase", 
                                                "Mesor" = "M",
                                                "Amplitude & Phase" = "A&phase",
                                                "Amplitude & phase & M" = "A&phase&M"),
                                    selected = "A&phase&M",
                                    options = pickerOptions(
                                      container = "body",
                                      actionsBox = TRUE,
                                      selectedTextFormat = "count > 2"
                                    ),
                                    multiple = FALSE,#单选
                                    width = "100%"),
                        
                        # 分类类型选择
                        pickerInput("TOJR",
                                    tagList(icon("sitemap"), "Classification Type"),
                                    choices = c(
                                      "Raw Classification (TOJR)" = "DCP_result$rhythm.joint$TOJR",
                                      "FDR-adjusted Classification (TOJR.FDR)" = "DCP_result$rhythm.joint$TOJR.FDR"),
                                    selected = "DCP_result$rhythm.joint$TOJR",
                                    options = pickerOptions(
                                      container = "body",
                                      style = "btn-primary"
                                    ),
                                    width = "100%"),
                        
                        # 参数说明
                        hr(),
                        div(
                          style = "background-color: #f8f9fa; padding: 15px; border-radius: 6px; margin-top: 15px;",
                          h5(icon("lightbulb"), "Parameter Guidance:", style = "color: #3498db; margin-top: 0;"),
                          tags$ul(
                            style = "padding-left: 20px; margin-bottom: 0;",
                            tags$li(strong("Sidak_FS/BS:"), "Selective sequential model selection with Sidak-adjusted p-values, offering improved Type I error control compared to other methods."),
                            tags$li(strong("VDA:"), "Venn Diagram Analysis."),
                            tags$li(strong("AWFisher:"), "Adaptively Weighted Fisher's method."),
                            tags$li(strong("TOJR Threshold (α):"), "Unadjusted p-value threshold for determining rhythmicity in each group, which is used to classify genes into TOJR (unadjusted)."),
                            tags$li(strong("TOJR.FDR Threshold (αFDR):"), "FDR-adjusted p-value threshold for determining rhythmicity in each group, which is used to classify genes into TOJR.FDR (FDR-adjusted)."),
                            tags$li(strong("Classification Type:"), "The classification of genes into four types of joint rhythmicity (TOJR/TOJR.FDR). This classification determines which biomarkers will undergo Fitness Test and Parameter Test.")
                          )
                        ),
                        
                        # 运行按钮
                        div(
                          style = "text-align: center; margin-top: 20px;",
                          actionButton("run_DiffcircaPipeline",
                                       tagList(icon("play-circle"), "Run DiffCircaPipeline Analysis"),
                                       style = "width: 100%; padding: 12px; background: linear-gradient(135deg, #3498db 0%, #2980b9 100%); color: white; border: none; border-radius: 6px;")
                        )
                      )
                    )
                  ),
                  
                  # 右侧结果展示
                  column(
                    width = 8,
                    # 运行按钮响应区域
                    div(
                      style = "text-align: center; margin: 20px 0;",
                      conditionalPanel(
                        condition = "!output.hasIndividual_DiffcircaPipeline",
                        div(
                          style = "padding: 50px; background-color: #f8f9fa; border-radius: 8px; border: 2px dashed #dee2e6;",
                          icon("play-circle", "fa-3x", style = "color: #adb5bd; margin-bottom: 15px;"),
                          h4("Ready to Analyze", style = "color: #6c757d;"),
                          p("Click the 'Run DiffCircaPipeline Analysis' button to start", style = "color: #6c757d;")
                        )
                      )
                    ),
                    
                    conditionalPanel(
                      condition = "output.hasIndividual_DiffcircaPipeline",
                      # 主要结果表格
                      box(
                        title = tagList(icon("table"), "Analysis Results"),
                        status = "success",
                        solidHeader = TRUE,
                        width = 12,
                        collapsible = TRUE,
                        collapsed = FALSE,
                        div(
                          style = "padding: 20px;",
                          div(
                            style = "text-align: right; margin-bottom: 15px;",
                            downloadButton("download_DiffcircaPipeline",
                                           "Download Results",
                                           style = "background: linear-gradient(135deg, #27ae60 0%, #219653 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px;")
                          ),
                          withSpinner(DTOutput("DiffcircaPipeline_result"), type = 4, color = "#3498db")
                        )
                      ),
                      
                      # 分类统计和可视化
                      box(
                        title = tagList(icon("chart-pie"), "Classification Summary"),
                        status = "warning",
                        solidHeader = TRUE,
                        width = 12,
                        collapsible = TRUE,
                        collapsed = FALSE,
                        style = "margin-top: 20px;",
                        tabsetPanel(
                          type = "tabs",
                          tabPanel(
                            tagList(icon("table"), "Summary Table"),
                            div(
                              style = "padding: 20px;",
                              withSpinner(tableOutput("DiffcircaPipeline_category"), type = 4, color = "#3498db")
                            )
                          ),
                          tabPanel(
                            tagList(icon("chart-pie"), "Pie Chart"),
                            div(
                              style = "padding: 20px; text-align: center;",
                              withSpinner(plotlyOutput("DiffcircaPipeline_pie_chart"), type = 4, color = "#3498db")
                            )
                          ),
                          tabPanel(
                            tagList(icon("chart-bar"), "Bar Plot"),
                            div(
                              style = "padding: 20px;",
                              withSpinner(plotlyOutput("DiffcircaPipeline_bar_plot"), type = 4, color = "#3498db")
                            )
                          )
                        )
                      )
                    )
                  )
                )
        ),
        #---------"comapreRhythms"的展示栏-----------
        tabItem(tabName = "compareRhythms",
                uiOutput("compareRhythms_text"),
                
                fluidRow(
                  # 左侧参数设置
                  column(
                    width = 4,
                    box(
                      title = tagList(icon("cogs"), "Analysis Settings"),
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      collapsed = FALSE,
                      div(
                        style = "padding: 20px;",
                        
                        # 方法选择
                        pickerInput("compareRhythms_method",
                                    tagList(icon("project-diagram"), "Analysis Method"),
                                    choices = c(
                                      "Model Selection" = "mod_sel",
                                      "DODR" = "dodr",
                                      "Limma" = "limma",
                                      "Voom" = "voom",
                                      "DESeq2" = "deseq2",
                                      "EdgeR" = "edger",
                                      "Cosinor" = "cosinor"
                                    ),
                                    selected = "mod_sel",
                                    options = pickerOptions(
                                      container = "body",
                                      style = "btn-primary"
                                    ),
                                    width = "100%"),
                        
                        # 分类开关
                        div(
                          style = "margin: 15px 0;",
                          switchButton("just_classify", 
                                       "Classification Only (No Parameter Fitting)", 
                                       value = FALSE, 
                                       col = "GB", 
                                       type = "YN")
                        ),
                        
                        # 模型选择参数（仅当选择mod_sel时显示）
                        conditionalPanel(
                          condition = "input.compareRhythms_method == 'mod_sel'",
                          hr(),
                          h5(icon("sliders-h"), "Model Selection Parameters:", style = "color: #3498db; margin-top: 10px;"),
                          pickerInput("criterion",
                                      tagList(icon("check-circle"), "Selection Criterion"),
                                      choices = c("BIC" = "bic", "AIC" = "aic"),
                                      selected = "bic",
                                      width = "100%"),
                          sliderInput("schwarz_wt_cutoff", 
                                      tagList(icon("weight"), "Model Confidence Cutoff"),
                                      min = 0, max = 1, value = 0, step = 0.05,
                                      width = "100%")
                        ),
                        
                        # 假设检验参数（其他方法时显示）
                        conditionalPanel(
                          condition = "['dodr','limma','voom','deseq2','edger','cosinor'].includes(input.compareRhythms_method)",
                          hr(),
                          h5(icon("flask"), "Hypothesis Testing Parameters:", style = "color: #3498db; margin-top: 10px;"),
                          fluidRow(
                            column(
                              width = 6,
                              sliderInput("rhythm_fdr", 
                                          tagList(icon("wave-square"), "Rhythm FDR"),
                                          min = 0, max = 1, value = 0.05, step = 0.01,
                                          width = "100%")
                            ),
                            column(
                              width = 6,
                              sliderInput("compare_fdr", 
                                          tagList(icon("exchange-alt"), "Comparison FDR"),
                                          min = 0, max = 1, value = 0.05, step = 0.01,
                                          width = "100%")
                            )
                          )
                        ),
                        
                        # 额外参数（特定方法时显示）
                        conditionalPanel(
                          condition = "['limma','voom','deseq2','edger'].includes(input.compareRhythms_method)",
                          div(
                            style = "margin: 15px 0;",
                            switchButton("just_rhythms", 
                                         "Analyze Rhythms Only (No Expression)", 
                                         value = FALSE, 
                                         col = "GB", 
                                         type = "YN")
                          )
                        ),
                        
                        conditionalPanel(
                          condition = "input.compareRhythms_method == 'voom'",
                          div(
                            style = "margin: 15px 0;",
                            switchButton("outliers", 
                                         "Outliers Removed", 
                                         value = FALSE, 
                                         col = "GB", 
                                         type = "YN")
                          )
                        ),
                        
                        conditionalPanel(
                          condition = "input.compareRhythms_method == 'cosinor'",
                          div(
                            style = "margin: 15px 0;",
                            switchButton("longitudinal", 
                                         "Repeated Measures", 
                                         value = FALSE, 
                                         col = "GB", 
                                         type = "YN")
                          )
                        ),
                        
                        # 方法说明
                        hr(),
                        div(
                          style = "background-color: #f8f9fa; padding: 15px; border-radius: 6px; margin-top: 15px;",
                          h5(icon("lightbulb"), "Method Guidance:", style = "color: #3498db; margin-top: 0;"),
                          tags$ul(
                            style = "padding-left: 20px; margin-bottom: 0;",
                            tags$li(strong("Model Selection:"), "Flexible model comparison approach"),
                            tags$li(strong("DODR/Limma:"), "For microarray/normalized data"),
                            tags$li(strong("Voom/DESeq2/EdgeR:"), "For RNA-seq count data"),
                            tags$li(strong("Cosinor:"), "Traditional cosine fitting approach")
                          )
                        ),
                        
                        # 运行按钮
                        div(
                          style = "text-align: center; margin-top: 20px;",
                          actionButton("run_compareRhythms",
                                       tagList(icon("play-circle"), "Run compareRhythms Analysis"),
                                       style = "width: 100%; padding: 12px; background: linear-gradient(135deg, #3498db 0%, #2980b9 100%); color: white; border: none; border-radius: 6px;")
                        )
                      )
                    )
                  ),
                  
                  # 右侧结果展示
                  column(
                    width = 8,
                    # 运行按钮响应区域
                    div(
                      style = "text-align: center; margin: 20px 0;",
                      conditionalPanel(
                        condition = "!output.hasIndividual_compareRhythms",
                        div(
                          style = "padding: 50px; background-color: #f8f9fa; border-radius: 8px; border: 2px dashed #dee2e6;",
                          icon("play-circle", "fa-3x", style = "color: #adb5bd; margin-bottom: 15px;"),
                          h4("Ready to Analyze", style = "color: #6c757d;"),
                          p("Click the 'Run compareRhythms Analysis' button to start", style = "color: #6c757d;")
                        )
                      )
                    ),
                    
                    conditionalPanel(
                      condition = "output.hasIndividual_compareRhythms",
                      # 主要结果表格
                      box(
                        title = tagList(icon("table"), "Analysis Results"),
                        status = "success",
                        solidHeader = TRUE,
                        width = 12,
                        collapsible = TRUE,
                        collapsed = FALSE,
                        div(
                          style = "padding: 20px;",
                          div(
                            style = "text-align: right; margin-bottom: 15px;",  # 修改后的部分
                            downloadButton("download_compareRhythms",
                                           "Download Results",
                                           style = "background: linear-gradient(135deg, #27ae60 0%, #219653 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px;")
                          ),
                          withSpinner(DTOutput("compareRhythms_result"), type = 4, color = "#3498db")
                        )
                      ),
                      
                      # 分类统计和可视化
                      box(
                        title = tagList(icon("chart-pie"), "Classification Summary"),
                        status = "warning",
                        solidHeader = TRUE,
                        width = 12,
                        collapsible = TRUE,
                        collapsed = FALSE,
                        style = "margin-top: 20px;",
                        tabsetPanel(
                          type = "tabs",
                          tabPanel(
                            tagList(icon("table"), "Summary Table"),
                            div(
                              style = "padding: 20px;",
                              withSpinner(tableOutput("compareRhythms_category"), type = 4, color = "#3498db")
                            )
                          ),
                          tabPanel(
                            tagList(icon("chart-pie"), "Pie Chart"),
                            div(
                              style = "padding: 20px; text-align: center;",
                              withSpinner(plotlyOutput("category_pie_chart"), type = 4, color = "#3498db")
                            )
                          ),
                          tabPanel(
                            tagList(icon("chart-bar"), "Bar Plot"),
                            div(
                              style = "padding: 20px;",
                              withSpinner(plotlyOutput("category_bar_plot"), type = 4, color = "#3498db")
                            )
                          )
                        )
                      )
                    )
                  )
                )
        ),
        #----------"dryR"的展示栏---------
        tabItem(tabName = "dryR",
                uiOutput("dryR_text"),
                
                fluidRow(
                  # 左侧参数设置
                  column(
                    width = 4,
                    box(
                      title = tagList(icon("cogs"), "Analysis Settings"),
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      collapsed = FALSE,
                      div(
                        style = "padding: 20px;",
                        
                        # 数据类型选择
                        pickerInput("data_type",
                                    tagList(icon("database"), "Data Type"),
                                    choices = c(
                                      "Count Data" = "count",
                                      "Normal Distribution" = "normal"
                                    ),
                                    selected = "normal",
                                    options = pickerOptions(
                                      container = "body",
                                      style = "btn-primary"
                                    ),
                                    width = "100%"),
                        
                        # 运行按钮
                        div(
                          style = "text-align: center; margin-top: 20px;",
                          actionButton("run_dryR",
                                       tagList(icon("play-circle"), "Run dryR Analysis"),
                                       style = "width: 100%; padding: 12px; background: linear-gradient(135deg, #3498db 0%, #2980b9 100%); color: white; border: none; border-radius: 6px;")
                        )
                      )
                    )
                  ),
                  
                  # 右侧结果展示
                  column(
                    width = 8,
                    # 运行按钮响应区域
                    div(
                      style = "text-align: center; margin: 20px 0;",
                      conditionalPanel(
                        condition = "!output.hasIndividual_dryR",
                        div(
                          style = "padding: 50px; background-color: #f8f9fa; border-radius: 8px; border: 2px dashed #dee2e6;",
                          icon("play-circle", "fa-3x", style = "color: #adb5bd; margin-bottom: 15px;"),
                          h4("Ready to Analyze", style = "color: #6c757d;"),
                          p("Click the 'Run dryR Analysis' button to start", style = "color: #6c757d;")
                        )
                      )
                    ),
                    
                    conditionalPanel(
                      condition = "output.hasIndividual_dryR",
                      box(
                        title = tagList(icon("chart-bar"), "Analysis Results"),
                        status = "success",
                        solidHeader = TRUE,
                        width = 12,
                        collapsible = TRUE,
                        collapsed = FALSE,
                        div(
                          style = "padding: 20px;",
                          div(
                            style = "text-align: right; margin-bottom: 15px;",
                            downloadButton("download_dryR",
                                           "Download Results",
                                           style = "background: linear-gradient(135deg, #27ae60 0%, #219653 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px;")
                          ),
                          withSpinner(DTOutput("dryR_result"), type = 4, color = "#3498db")
                        )
                      ),
                      # 分类统计和可视化
                      box(
                        title = tagList(icon("chart-pie"), "Classification Summary"),
                        status = "warning",
                        solidHeader = TRUE,
                        width = 12,
                        collapsible = TRUE,
                        collapsed = FALSE,
                        style = "margin-top: 20px;",
                        tabsetPanel(
                          type = "tabs",
                          tabPanel(
                            tagList(icon("table"), "Summary Table"),
                            div(
                              style = "padding: 20px;",
                              withSpinner(tableOutput("dryR_category"), type = 4, color = "#3498db")
                            )
                          ),
                          tabPanel(
                            tagList(icon("chart-pie"), "Pie Chart"),
                            div(
                              style = "padding: 20px; text-align: center;",
                              withSpinner(plotlyOutput("dryR_pie_chart"), type = 4, color = "#3498db")
                            )
                          ),
                          tabPanel(
                            tagList(icon("chart-bar"), "Bar Plot"),
                            div(
                              style = "padding: 20px;",
                              withSpinner(plotlyOutput("dryR_bar_plot"), type = 4, color = "#3498db")
                            )
                          )
                        )
                      )
                    )
                  )
                )
        ),
        #--------"Summary"的展示栏----------
        tabItem(tabName = "Summary",
                fluidRow(
                  ###=====左侧 基因列表======
                  column(
                    width = 3,
                    #背景
                    box(
                      title = tagList(icon("list"), "Gene List"),
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      height = "920px",
                      div(
                        style = "padding: 15px;",
                        h4(textOutput("geneListTitle"), style = "margin-top: 0; margin-bottom: 15px; color: #2c3e50;"),# 动态标题
                        
                        div(
                          style = "margin-bottom: 15px;",
                          div(
                            style = "display: flex; width: 100%;",
                            tags$span(
                              style = "display: flex; align-items: center; justify-content: center; width: 40px; background-color: #e9ecef; border: 1px solid #ced4da; border-right: none; border-top-left-radius: 6px; border-bottom-left-radius: 6px;",
                              icon("search", style = "color: #6c757d;")
                            ),
                            tags$input(
                              id = "Search",
                              type = "text",
                              class = "form-control",
                              placeholder = "Search genes...",
                              style = "border-top-left-radius: 0; border-bottom-left-radius: 0; border-left: none;"
                            )
                          )
                        ),
                        
                        
                        div(
                          style = "height: 750px; overflow-y: auto; position: relative;",
                          # 当没有数据时显示提示信息
                          conditionalPanel(
                            condition = "!output.dataUploaded",
                            div(
                              style = "position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); text-align: center; color: #6c757d; width: 100%;",
                              icon("upload", "fa-3x", style = "color: #adb5bd; margin-bottom: 15px;"),
                              h4("No Data Available", style = "color: #6c757d; margin-bottom: 10px;"),
                              p("Please upload data in the 'Data Upload' page", style = "color: #6c757d; font-size: 16px;")
                            )
                          ),
                          # 当有数据时显示表格
                          conditionalPanel(
                            condition = "output.dataUploaded",
                            withSpinner(DTOutput("geneListTable"), type = 4, color = "#3498db")# 基因列表表格输出
                          )
                        )
                      )
                    )
                  ),
                  
                  ###=====右侧 各个方法结果输出逻辑=======
                  column(
                    width = 9,
                    #方法运行状态和结果汇总
                    # 方法运行状态 Box
                    box(
                      title = tagList(icon("check-circle"), "Method Run Status"),
                      status = "info",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      div(
                        style = "padding: 15px;",
                        DTOutput("methodStatusTable")
                      )
                    ),
                    #绘制图
                    box(
                      title = tagList(icon("chart-line"), "Gene Expression Analysis"),
                      status = "success",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      tabsetPanel(
                        type = "tabs",
                        id = "plotTabs",
                        #第一页：折线图
                        tabPanel( 
                          tagList("Line Plot"),
                          div(
                            style = "padding: 20px;",
                            # 下载按钮区域
                            conditionalPanel(
                              condition = "output.geneSelected",
                              div(
                                style = "text-align: right; margin-bottom: 15px;",
                                downloadButton("download_line_plot", 
                                               " Download Plot",
                                               style = "background: linear-gradient(135deg, #27ae60 0%, #219653 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px;")
                              )
                            ),
                            # 图表区域
                            div(
                              style = "text-align: center;",
                              conditionalPanel(
                                condition = "output.geneSelected",
                                plotOutput("linePlot", height = "500px")
                              ),
                              conditionalPanel(
                                condition = "!output.geneSelected",
                                div(
                                  style = "padding: 100px 20px; color: #6c757d;",
                                  icon("mouse-pointer", "fa-3x"),
                                  h4("Select a gene to view expression plot"),
                                  p("Choose a gene from the list on the left")
                                )
                              )
                            )
                          )
                        ),
                        #第二页：曲线图
                        tabPanel(
                          tagList("Curve Plot"),
                          div(
                            style = "padding: 20px;",
                            # 下载按钮区域
                            conditionalPanel(
                              condition = "output.geneSelected",
                              div(
                                style = "text-align: right; margin-bottom: 15px;",
                                downloadButton("download_curve_plot", 
                                               " Download Plot",
                                               style = "background: linear-gradient(135deg, #27ae60 0%, #219653 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px;")
                              )
                            ),
                            # 图表区域
                            div(
                              style = "text-align: center;",
                              conditionalPanel(
                                condition = "output.geneSelected",
                                plotOutput("curvePlot", height = "500px")
                              ),
                              conditionalPanel(
                                condition = "!output.geneSelected",
                                div(
                                  style = "padding: 100px 20px; color: #6c757d;",
                                  icon("mouse-pointer", "fa-3x"),
                                  h4("Select a gene to view curve fitting"),
                                  p("Choose a gene from the list on the left")
                                )
                              )
                            )
                          )
                        )
                      )
                    ),
                    
                    # 基因结果
                    box(
                      title = tagList(icon("file-alt"), "Gene Results"),
                      status = "primary",
                      solidHeader = TRUE,
                      width = 12,
                      collapsible = TRUE,
                      div(
                        style = "padding: 20px; position: relative;",  # 添加 position: relative
                        # 结果输出表格
                        conditionalPanel(
                          condition = "output.geneSelected",
                          h4(textOutput("selectedGeneTitle"), style = "color: #2c3e50; margin-bottom: 20px;"),
                          # 假设检验方法表格
                          h5(tagList("Hypothesis Test Methods"), style = "color: #f39c12; margin-top: 20px;"),
                          DTOutput("hypothesisTestTable"),
                          # Meta-analysis结果 - 直接显示（如果已计算所有基因的meta p-value）
                          conditionalPanel(
                            condition = "output.metaPAllResultsAvailable",
                            div(
                              style = "margin-top: 20px; display: flex; align-items: center; gap: 15px;",
                              h5(tagList("Meta p-value (multiple methods combined):"), 
                                 style = "color: #f39c12; margin: 0;"),
                              div(
                                style = "font-size: 18px; font-weight: 600; color: #e74c3c;",
                                textOutput("metaPvalueDisplay")
                              )
                            )
                          ),
                          # Mesor meta-analysis结果 - 直接显示（如果已计算所有基因的mesor meta p-value）
                          conditionalPanel(
                            condition = "output.metaPAllMesorResultsAvailable",
                            div(
                              style = "margin-top: 15px; display: flex; align-items: center; gap: 15px;",
                              h5(tagList("Meta p-value for mesor (multiple methods combined):"), 
                                 style = "color: #f39c12; margin: 0;"),
                              div(
                                style = "font-size: 18px; font-weight: 600; color: #e74c3c;",
                                textOutput("metaPvalueMesorDisplay")
                              )
                            )
                          ),
                          # 模型选择方法表格
                          h5(tagList("Model Selection Methods"), style = "color: #3498db; margin-top: 30px;"),
                          DTOutput("modelSelectionTable")
                        ),
                        conditionalPanel(
                          condition = "!output.geneSelected",
                          div(
                            style = "text-align: center; padding: 50px 20px; color: #6c757d;",
                            icon("dna", "fa-3x"),
                            h4("No gene selected"),
                            p("Please select a gene from the list to view detailed results")
                          )))),
                    # 批量 meta-pvalue 计算和下载 Box（放在整个页面最底部）
                    conditionalPanel(
                      condition = "output.metaPvalueCalculationAvailable",
                      box(
                        title = tagList(icon("calculator"), "Meta p-value Analysis"),
                        status = "info",
                        solidHeader = TRUE,
                        width = 12,
                        collapsible = TRUE,
                        div(
                          style = "padding: 15px;",
                          p("Calculate and download meta p-values for rhythm and mesor differences across all genes using multiple methods.",
                            style = "color: #6c757d; margin-bottom: 15px;"),
                          
                          # 计算按钮区域
                          conditionalPanel(
                            condition = "!output.metaPAllResultsAvailable && !output.metaPAllMesorResultsAvailable",
                            div(
                              style = "text-align: center; margin-bottom: 15px;",
                              actionButton("calculateAllMetaP", 
                                          "Calculate All Meta p-values",
                                          style = "background: linear-gradient(135deg, #3498db 0%, #2980b9 100%); color: white; border: none; padding: 10px 20px; border-radius: 6px; font-size: 16px;")
                            )
                          ),
                          
                          # 下载按钮区域
                          conditionalPanel(
                            condition = "output.metaPAllResultsAvailable || output.metaPAllMesorResultsAvailable",
                            div(
                              style = "text-align: left;",
                              div(
                                style = "display: flex; align-items: center; gap: 10px; margin-bottom: 10px;",
                                span(icon("check-circle", style = "color: #27ae60;"), "Meta p-value calculation completed!", 
                                      style = "color: #27ae60; font-weight: 600;")
                              ),
                              actionButton("recalculateAllMetaP", 
                                          "Recalculate All Meta p-values",
                                          style = "background: linear-gradient(135deg, #95a5a6 0%, #7f8c8d 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px; margin-bottom: 10px;"),
                              br(),
                              downloadButton("download_meta_p_all",
                                             " Download Meta p-value Table",
                                             style = "background: linear-gradient(135deg, #27ae60 0%, #219653 100%); color: white; border: none; padding: 8px 16px; border-radius: 6px;")
                            )
                          )
                        )
                      )
                    )
                  )
                )
        )))))


##############################################
server <- function(input, output, session) {
  #========Data Upload数据上传后数据信息提取=========
  # 存储所有方法结果
  rv <- reactiveValues(
    data = NULL,
    results = list(),      # 存储所有方法的结果数据框
    individual_results = list(),
    run_status = list(),   # 存储运行状态
    selected_gene = NULL,  # 存储当前选中的基因
    meta_p_all_results = NULL,  # 批量计算的所有基因 meta-P 结果
    meta_p_mesor_all_results = NULL,  # 批量计算的所有基因 mesor meta-P 结果
    batch_running = FALSE,   # 批量运行是否进行中
    batch_stop_requested = FALSE,  # 是否请求中断批量运行
    batch_outcomes = list(),       # 最近批次的选择、状态和错误
    analysis_period = NULL
  )  

  # 清空所有计算结果的函数
  clear_all_results <- function() {
    # 清空所有结果
    rv$results <- list()
    rv$individual_results <- list()
    rv$run_status <- list()
    rv$batch_outcomes <- list()
    rv$selected_gene <- NULL
    rv$meta_p_all_results <- NULL
    rv$meta_p_mesor_all_results <- NULL
    rv$analysis_period <- NULL
  }

  require_idle_batch <- function() {
    if (!isTRUE(rv$batch_running)) return(TRUE)
    showNotification("Wait for the current batch to finish or stop it first.", type = "warning")
    FALSE
  }

  record_analysis_result <- function(period) {
    rv$analysis_period <- period
    rv$meta_p_all_results <- NULL
    rv$meta_p_mesor_all_results <- NULL
  }

  require_analysis_period <- function() {
    period <- input$Period
    if (is.numeric(period) && length(period) == 1L && is.finite(period) && period > 0) return(TRUE)
    showNotification("Set a positive period in Data Upload before running an analysis.", type = "warning")
    FALSE
  }

  # 清空按钮事件
  observeEvent(input$clearResults, {
    req(require_idle_batch())
    clear_all_results()
    analysis_file_status(NULL)
    showNotification("All calculation results have been cleared.", type = "message", duration = 3)
  })
  
  # 数据上传模块（自动清空之前的结果）
  observeEvent(input$upload, {
    req(require_idle_batch())
    tryCatch({
      df <- read.csv(input$upload$datapath)
      clear_all_results()
      rv$data <- df
      analysis_file_status(NULL)
      showNotification("New data loaded successfully!", type = "message", duration = 3)
    }, error = function(e) {
      showNotification(paste("Error reading file:", e$message), type = "error")
    })
  })

  analysis_file_status <- reactiveVal(NULL)
  output$analysisFileStatus <- renderText(analysis_file_status())
  output$analysisFileAvailable <- reactive(!is.null(rv$data) && length(rv$results) > 0L)
  outputOptions(output, "analysisFileAvailable", suspendWhenHidden = FALSE)
  output$download_analysis_file <- downloadHandler(
    filename = function() {
      partial <- any(vapply(rv$batch_outcomes, function(entry) entry$status != "completed", logical(1)))
      paste0("DiffRhyShiny-", format(Sys.time(), "%Y%m%d-%H%M%S"),
             if (partial) "-partial" else "", ".diffrhy.json")
    },
    contentType = "application/json",
    content = function(file) {
      req(rv$data, length(rv$results) > 0L)
      write_analysis_file(file, rv$data, rv$results, rv$analysis_period,
                          rv$meta_p_all_results, rv$meta_p_mesor_all_results, rv$batch_outcomes)
    }
  )
  outputOptions(output, "download_analysis_file", suspendWhenHidden = FALSE)

  observeEvent(input$load_analysis_file, {
    req(require_idle_batch())
    if (is.null(input$analysis_file)) {
      analysis_file_status("Choose a combined .diffrhy.json file first.")
      return()
    }
    restored <- tryCatch(read_analysis_file(input$analysis_file$datapath), error = function(e) {
      analysis_file_status("Could not load this file. Choose a valid DiffRhyShiny combined analysis file (up to 50 MB). Current results were not changed.")
      NULL
    })
    if (is.null(restored)) return()

    clear_all_results()
    rv$data <- restored$data
    rv$results <- restored$results
    rv$individual_results <- restored$results
    rv$run_status <- setNames(rep(list(TRUE), length(restored$results)), names(restored$results))
    rv$batch_outcomes <- restored$batch_outcomes
    rv$analysis_period <- restored$period
    rv$meta_p_all_results <- restored$meta
    rv$meta_p_mesor_all_results <- restored$meta_mesor
    updateNumericInput(session, "Period", value = restored$period)
    detail <- batch_outcome_summary(rv$batch_outcomes)
    analysis_file_status(paste0(sprintf("Loaded %d completed method(s): %s. ", length(restored$results),
                                        paste(batch_method_labels[names(restored$results)], collapse = ", ")),
                                if (nzchar(detail)) paste0(detail, " "),
                                "Open Summary to view results or Run Multiple Methods to see the batch status."))
  })

  for (method in names(method_loader_specs)) local({
    key <- method
    id <- paste0("hasIndividual_", key)
    output[[id]] <- reactive(!is.null(rv$individual_results[[key]]))
    outputOptions(output, id, suspendWhenHidden = FALSE)
  })
  
  # 获取上传的数据
  uploaded_data <- reactive({
    req(rv$data)
    rv$data
  })
  
  # ============ 批量运行所选方法 ============
  # 全选 / 清空 勾选
  observeEvent(input$select_all_methods, {
    updateCheckboxGroupInput(session, "batch_methods", selected = names(batch_method_labels))
  })
  observeEvent(input$clear_all_methods, {
    updateCheckboxGroupInput(session, "batch_methods", selected = character(0))
  })
  
  # 批量运行 / 停止按钮 动态 UI
  output$batchRunActionButton <- renderUI({
    if (isTRUE(rv$batch_running)) {
      actionButton("stop_batch_methods", tagList(icon("stop"), "Stop Batch Run"),
                   style = "background: linear-gradient(135deg, #e74c3c 0%, #c0392b 100%); color: white; border: none; padding: 8px 20px; border-radius: 6px;")
    } else {
      actionButton("run_batch_methods", tagList(icon("play"), "Run Multiple Methods"),
                   style = "background: linear-gradient(135deg, #3498db 0%, #2c3e50 100%); color: white; border: none; padding: 8px 20px; border-radius: 6px;")
    }
  })
  
  # 中断批量运行（点击后设置标志，当前方法执行完毕后退出循环）
  observeEvent(input$stop_batch_methods, {
    if (isTRUE(rv$batch_running)) {
      rv$batch_stop_requested <- TRUE
      showNotification("Stop requested. The current method will finish, then batch run will halt.", type = "warning", duration = 5)
    }
  })
  
  # 批量运行按钮
  observeEvent(input$run_batch_request, {
    req(require_idle_batch(), uploaded_data(), require_analysis_period())
    labels <- batch_method_labels
    request <- input$run_batch_request
    req(is.list(request))
    selected <- names(labels)[names(labels) %in% unlist(request$methods, use.names = FALSE)]
    if (!length(selected)) {
      showNotification("Please select at least one method.", type = "warning", duration = 3)
      return()
    }
    data <- as.data.frame(uploaded_data())
    settings <- reactiveValuesToList(input)
    auto_download <- isTRUE(input$auto_download_analysis)
    n <- length(selected)
    rv$batch_stop_requested <- FALSE
    rv$batch_outcomes <- setNames(lapply(selected, function(method) list(status = "queued")), selected)
    rv$batch_running <- TRUE
    method_index <- 0L

    finish_batch <- function(stopped) {
      if (stopped) {
        for (m in selected[seq_along(selected) > method_index]) {
          rv$batch_outcomes[[m]] <- list(status = "skipped")
        }
      }
      rv$batch_running <- FALSE
      rv$batch_stop_requested <- FALSE
      outcomes <- rv$batch_outcomes
      completed_count <- sum(vapply(outcomes, function(entry) entry$status == "completed", logical(1)))
      showNotification(batch_outcome_summary(outcomes),
                       type = if (completed_count < n) "warning" else "message",
                       duration = 8,
                       session = session)
      if (completed_count > 0L && auto_download) {
        session$onFlushed(function() {
          if (!session$isClosed()) session$sendCustomMessage("download-analysis-file", TRUE)
        }, once = TRUE)
      }
    }

    schedule_next <- function() {
      # Flush the previous result before yielding to the event loop. isolate()
      # permits reactive reads; the session domain routes notifications and I/O.
      session$onFlushed(function() {
        later::later(function() {
          if (!session$isClosed()) withReactiveDomain(session, isolate(next_method()))
        }, delay = 0.1)
      }, once = TRUE)
    }

    next_method <- function() {
      if (isTRUE(rv$batch_stop_requested)) {
        return(finish_batch(method_index < n))
      }
      if (method_index >= n) return(finish_batch(FALSE))
      method_index <<- method_index + 1L
      m <- selected[[method_index]]
      rv$batch_outcomes[[m]] <- list(status = "running")
      error <- tryCatch({
        run_single_method(m, data, rv, settings, individual = TRUE)
        NULL
      }, error = identity)
      if (is.null(error)) {
        record_analysis_result(settings$Period)
        rv$batch_outcomes[[m]] <- list(status = "completed")
        showNotification(paste(labels[[m]], "completed."), type = "message", duration = 2, session = session)
      } else {
        reason <- substr(conditionMessage(error), 1L, 2000L)
        rv$batch_outcomes[[m]] <- list(status = "failed", detail = reason)
        showNotification(paste(labels[[m]], "failed:", reason), type = "error", duration = 5,
                         session = session)
      }
      if (method_index < n) {
        schedule_next()
      } else {
        finish_batch(FALSE)
      }
    }
    schedule_next()
  })
  
  # 当前批量运行状态文本
  output$batchRunCurrentStatus <- renderUI({
    detail <- batch_outcome_summary(rv$batch_outcomes)
    if (isTRUE(rv$batch_running)) {
      p(icon("spinner", class = "fa-spin"), "Batch in progress.", detail)
    } else if (nzchar(detail)) {
      p(detail)
    } else {
      div(style = "margin-bottom: 10px; color: #6c757d;", icon("check-circle"), span("No batch run in progress.", style = "margin-left: 8px;"))
    }
  })
  
  # 批量运行状态表
  output$batchRunStatusTable <- renderDT({
    methods <- names(batch_method_labels)
    status_df <- data.frame(
      Method = unname(batch_method_labels),
      Status = vapply(methods, function(m) batch_method_status(m, rv$batch_outcomes,
                                                               isTRUE(rv$run_status[[m]])), character(1)),
      Details = vapply(methods, function(m) rv$batch_outcomes[[m]]$detail %||% "", character(1)),
      `Download Complete Results` = sapply(methods, function(m) {
        if (isTRUE(rv$run_status[[m]])) {
          as.character(downloadButton(paste0("download_batch_", m), "Download", class = "btn-xs"))
        } else {
          ""
        }
      }),
      stringsAsFactors = FALSE, check.names = FALSE
    )
    datatable(status_df, rownames = FALSE, escape = -4,
              options = list(dom = 't', pageLength = 10,
                             columnDefs = list(list(className = 'dt-center', targets = 3))),
              callback = JS("table.on('draw.dt', function() { Shiny.bindAll(table.table().node()); });"))
  })
  
  # 批量下载按钮（对应 status 表最后一列）
  output$download_batch_DODR <- downloadHandler(
    filename = function() paste0("DODR_results_", Sys.Date(), ".csv"),
    content = function(file) write.csv(rv$results$DODR, file, row.names = FALSE)
  )
  output$download_batch_LimoRhyde <- downloadHandler(
    filename = function() paste0("LimoRhyde_results_", Sys.Date(), ".csv"),
    content = function(file) write.csv(rv$results$LimoRhyde, file, row.names = FALSE)
  )
  output$download_batch_circacompare <- downloadHandler(
    filename = function() paste0("CircaCompare_results_", Sys.Date(), ".csv"),
    content = function(file) write.csv(rv$results$circacompare, file, row.names = FALSE)
  )
  output$download_batch_diffcircadian <- downloadHandler(
    filename = function() paste0("diffCircadian_results_", Sys.Date(), ".csv"),
    content = function(file) write.csv(rv$results$diffcircadian, file, row.names = FALSE)
  )
  output$download_batch_DiffcircaPipeline <- downloadHandler(
    filename = function() paste0("DiffCircaPipeline_results_", Sys.Date(), ".csv"),
    content = function(file) {
      req(rv$results$DiffcircaPipeline$full_merged)
      write.csv(rv$results$DiffcircaPipeline$full_merged, file, row.names = FALSE)
    }
  )
  output$download_batch_compareRhythms <- downloadHandler(
    filename = function() paste0("compareRhythms_results_", Sys.Date(), ".csv"),
    content = function(file) {
      req(rv$results$compareRhythms$results)
      write.csv(rv$results$compareRhythms$results, file, row.names = FALSE)
    }
  )
  output$download_batch_dryR <- downloadHandler(
    filename = function() paste0("dryR_results_", Sys.Date(), ".csv"),
    content = function(file) {
      req(rv$results$dryR$results)
      write.csv(rv$results$dryR$results, file, row.names = FALSE)
    }
  )
  
  # 调试用：显示 rv$results 中各方法结果的实际结构/维度
  output$batchResultsDiagnostic <- renderUI({
    methods <- c("dryR", "compareRhythms", "DiffcircaPipeline", "diffcircadian",
                 "LimoRhyde", "DODR", "circacompare")
    labels <- c("dryR", "compareRhythms", "DiffCircaPipeline", "diffCircadian",
                "LimoRhyde", "DODR", "CircaCompare")
    res_list <- lapply(methods, function(m) rv$results[[m]])
    has_res <- sapply(res_list, function(x) !is.null(x))
    if (!any(has_res)) return(NULL)
    items <- lapply(which(has_res), function(i) {
      m <- methods[i]
      r <- res_list[[i]]
      dim_str <- if (is.data.frame(r)) {
        paste0(nrow(r), " rows x ", ncol(r), " cols")
      } else if (is.list(r) && !is.null(r$results)) {
        paste0("list with results: ", nrow(as.data.frame(r$results)), " rows")
      } else if (is.list(r) && !is.null(r$full_merged)) {
        paste0("list with full_merged: ", nrow(r$full_merged), " rows")
      } else {
        paste0("object of class ", paste(class(r), collapse = ", "))
      }
      tags$li(paste0(labels[i], ": ", dim_str))
    })
    div(
      style = "margin-top: 15px; padding: 12px; background: #e8f6e8; border-left: 4px solid #27ae60; border-radius: 4px; font-size: 16px;",
      strong(icon("database"), "Stored results (debug)"), tags$ul(items)
    )
  })
  
  # 展示数据
  output$preview <- DT::renderDataTable({
    req(uploaded_data())
    DT::datatable(uploaded_data(), options = list(pageLength = 10,scrollX = TRUE)) # 一次展示10行，并开启水平滚动条
  })
  
  # 表格版总结
  output$summaryTable <- renderTable({
    req(uploaded_data())
    input_data <- uploaded_data()
    sample_num <- as.integer(ncol(input_data) - 1) #样本数量
    gene_num <- as.integer(nrow(input_data)) #基因数量
    #------------- 从列名提取分组-------------
    if (!is.null(input_data[[1]])) {
      rownames(input_data) <- input_data[[1]]
      input_data <- input_data[, -1, drop = FALSE]
    }
    col_names <- colnames(input_data)
    col_groups <- sub("_.*", "", colnames(input_data))
    groups_order <- unique(col_groups)
    group_str <- paste(groups_order, collapse = " vs ")
    if (length(groups_order) == 1) {
      stop("Two or more groups of data need to be input！")
    }
    if (length(groups_order) == 3) {
      stop("Please use dryR！")
    }
    
    # -------定义提取函数：返回按时间排序的表达矩阵和时间向量---------
    extract_group_data <- function(group_name, data) {
      # 找出该组的列索引（允许 CT/ZT/任意字母数字 + 可选 _rep）
      idx <- grep(paste0("^", group_name, "_[A-Za-z0-9]+[0-9]+(_[0-9]+|_rep[0-9]+)?$"), colnames(data))
      # 提取时间（两个下划线之间的部分）
      time_str <- gsub(paste0("^", group_name, "_(.*)_.*$"), "\\1", colnames(data)[idx])
      times <- as.numeric(gsub(".*?([0-9]+).*", "\\1", time_str))
      # 提取重复
      reps <- gsub(".*_(?:rep)?([0-9]+)$", "\\1", colnames(data)[idx])
      reps[reps == colnames(data)[idx]] <- 1  # 若无法匹配则设为 1
      
      # 返回结果（保持原始列顺序，不排序）
      list(
        expr = data[, idx, drop = FALSE],
        time = times,
        rep = reps,
        colnames = colnames(data)[idx]
      )
    }
    
    # 拆出时间点和重复
    group1_data <- extract_group_data(groups_order[1], input_data)
    group1_rep_summary <- table(group1_data$time)
    sorted_time1 <- sort(as.numeric(names(group1_rep_summary)))
    group1_str <- paste0(sorted_time1, "(", as.vector(group1_rep_summary[as.character(sorted_time1)]), ")", collapse = ", ")
    
    group2_data <- extract_group_data(groups_order[2], input_data)
    group2_rep_summary <- table(group2_data$time)
    sorted_time2 <- sort(as.numeric(names(group2_rep_summary)))
    group2_str <- paste0(sorted_time2, "(", as.vector(group2_rep_summary[as.character(sorted_time2)]), ")", collapse = ", ")
    # --------构建 summaryTable---------
    summaryTable <- data.frame(
      Metric = c("Samples (Input)", "Genes (Input)", "Group Comparison", "Group1 (time(rep))", "Group2 (time(rep))"),
      Value  = c(sample_num, gene_num, group_str, group1_str, group2_str),
      stringsAsFactors = FALSE
    )
    # Metric 列不折行，Value 列允许折行
    summaryTable$Metric <- paste0("<div style='white-space: nowrap;'>", summaryTable$Metric, "</div>")
    summaryTable$Value <- paste0("<div style='white-space: normal;'>", summaryTable$Value, "</div>")
    summaryTable
  }, colnames = FALSE, sanitize.text.function = function(x) x, width = 300)
  
  #-----------下载示例数据----------
  output$downloadData <- downloadHandler(
    filename = function() {
      "example.csv"   # 用户下载时的文件名
    },
    content = function(file) {
      file.copy("data/example.csv", file)
    }
  )
  
  #=======Introduction部分：总结表格======
  # 创建方法对比表格数据
  methods_comparison_data <- data.frame(
    Method = c("DODR", "LimoRhyde", "CircaCompare", "diffCircadian", 
               "DiffCircaPipeline", "dryR", "compareRhythms"),
    `Input` = c("Normalized", "Normalized", 
                "Normalized", "Normalized", "Normalized", "Normalized / Raw count", 
                "Normalized / Raw Count"),
    `Diff.A` = c("", "√", "√", "√", "√", "", ""),
    `Diff.Phase` = c("", "√", "√", "√", "√", "", ""),
    `Diff.M` = c("", "√", "√", "√", "√", "", ""),
    `Diff.Fit` = c("", "", "", "√", "√", "", ""),
    `Diff.Overall` = c("√", "√", "", "", "√", "", ""),
    `Rhythm.class` = c("", "", "", "", "√", "√", "√"),
    stringsAsFactors = FALSE,
    check.names = FALSE
  )
  
  # 渲染方法对比表格
  output$methods_comparison_table <- renderDT({
    datatable(
      methods_comparison_data,
      options = list(
        paging = FALSE,
        searching = FALSE,
        ordering = FALSE,
        info = FALSE,
        autoWidth = FALSE,  # 修改1：关闭自动宽度，交由固定布局或CSS控制
        scrollX = TRUE,     # 保持开启，应对窄屏
        dom = 't',
        columnDefs = list(
          # 修改2：取消所有列的固定 px 宽度，改用百分比或干脆不设，让浏览器自适应
          # 仅给第一列和第二列预留足够空间，其余列自动分配
          list(className = 'dt-center', targets = "_all"), # 修改3：所有列全部居中，确保垂直轴线对齐
          list(width = '15%', targets = 0), # Method
          list(width = '20%', targets = 1)  # Input
        )
      ),
      rownames = FALSE,
      escape = FALSE,  # 允许HTML渲染
      class = 'cell-border stripe hover' # 修改4：使用 cell-border 强制显示边框，有助于视觉校准
    ) %>%
      formatStyle(
        columns = 2:ncol(methods_comparison_data), # 动态获取列范围
        backgroundColor = styleEqual(
          c("√", "√*"),
          c('#d4edda', '#d4edda')
        )
      ) %>%
      formatStyle(
        'Method',
        fontWeight = 'bold',
        backgroundColor = '#f8f9fa'
      )
  })
  
  #=======server-summary部分=========
  #----------Summary基因列表展示----
  # 动态生成表格标题（包含基因总数）
  output$geneListTitle <- renderText({
    if (is.null(uploaded_data())) {
      return("Gene List (No Data)")  # 没有数据时显示这个
    }
    df <- uploaded_data()
    # 返回包含基因总数的标题
    paste("Available Genes (", nrow(df), " total)")
  })
  
  # 检测是否有数据上传
  output$dataUploaded <- reactive({
    !is.null(rv$data)
  })
  outputOptions(output, "dataUploaded", suspendWhenHidden = FALSE)
  
  # 显示基因列表表格
  output$geneListTable <- renderDT({
    req(uploaded_data()) 
    df <- uploaded_data()
    gene_df <- data.frame(
      Gene = df[[1]],  # 提取第一列基因名
      stringsAsFactors = FALSE)
    # 搜索
    if (!is.null(input$Search) && input$Search != "") {
      gene_df <- gene_df[grepl(input$Search, gene_df$Gene, ignore.case = TRUE), , drop = FALSE]
    }
    # datatable渲染基因列表表格
    datatable(
      gene_df,
      options = list(
        paging = FALSE,        # 禁用分页
        scrollY = "700px",     # 设置滚动高度为800px
        scrollCollapse = TRUE, # 当数据不足时也显示滚动条
        ordering = TRUE,       # 启用排序
        autoWidth = T,
        scrollX = FALSE,
        dom = 'tp', # 只显示搜索框和表格
        lengthMenu = c(10, 20, 50, 100),
        pageLength = 20
      ),
      selection = list(mode = 'single', selected = NULL),  # 允许单选
      rownames = T,        # 不显示行名
      class = 'stripe hover',  # 添加表格样式
      width = "100%",         # 表格宽度占满容器
      colnames = c('')         # 将列名设置为空
    )
  })
  
  # 监听基因选择事件
  observeEvent(input$geneListTable_rows_selected, {
    req(uploaded_data())
    df <- uploaded_data()
    # 创建过滤后的基因列表
    filtered_genes <- df[[1]]
    if (!is.null(input$Search) && input$Search != "") {
      filtered_genes <- filtered_genes[grepl(input$Search, filtered_genes, ignore.case = TRUE)]
    }
    # 获取选中的行索引(防止搜索功能失灵)
    selected_row <- input$geneListTable_rows_selected
    
    if (!is.null(selected_row) && selected_row <= length(filtered_genes)) {
      # 从过滤后的基因列表中获取基因
      rv$selected_gene <- filtered_genes[selected_row]
    } else {
      rv$selected_gene <- NULL
    }
  })
  
  # 检测是否有基因被选中
  output$geneSelected <- reactive({
    !is.null(rv$selected_gene)  # 如果有选中的基因返回TRUE，否则FALSE
  })
  outputOptions(output, "geneSelected", suspendWhenHidden = FALSE)
  
  # --------显示方法运行状态表格------
  output$methodStatusTable <- renderDT({
    methods <- names(batch_method_labels)
    status_df <- data.frame(
      Method = unname(batch_method_labels),
      Status = vapply(methods, function(m) batch_method_status(m, rv$batch_outcomes,
                                                               isTRUE(rv$run_status[[m]])), character(1)),
      Results = vapply(methods, function(m) {
        if (!isTRUE(rv$run_status[[m]])) return("-")
        table <- rv$results[[m]]
        key <- unname(analysis_table_keys[m])
        if (!is.na(key)) table <- table[[key]]
        paste(nrow(table), "genes")
      }, character(1)),
      stringsAsFactors = FALSE
    )
    
    datatable(
      status_df,
      options = list(
        paging = FALSE,
        searching = FALSE,
        ordering = FALSE,
        dom = 't',
        info = FALSE
      ),
      rownames = FALSE,
      selection = 'none',
      class = 'compact stripe'
    ) %>%
      formatStyle(
        'Status',
        backgroundColor = styleEqual(
          c("✓ Completed", "✗ Not run"),
          c('#d4edda', '#f8d7da')
        ),
        color = styleEqual(
          c("✓ Completed", "✗ Not run"),
          c('#155724', '#721c24')
        )
      )
  })
  
  # 显示选中基因的结果表格（整合所有方法）
  # 显示"Selected Gene: 基因名"
  output$selectedGeneTitle <- renderText({
    req(rv$selected_gene)
    paste("Selected Gene:", rv$selected_gene)  
  })
  # --------显示折线图--------
  #显示折线图
  output$linePlot <- renderPlot({
    req(rv$selected_gene, uploaded_data())
    # 调用折线图函数
    tryCatch({
      run_plotline <- load_plot_bundle("line")
      run_plotline(selected_gene = rv$selected_gene, input_data = uploaded_data())
    }, error = function(e) {
      # 如果出错，显示错误信息
      ggplot2::ggplot() +
        ggplot2::annotate("text", x = 0.5, y = 0.5, label = paste("Error:", e$message), linewidth = 6) +
        ggplot2::theme_void()
    })
  })
  
  #折线图下载
  output$download_line_plot <- downloadHandler(
    filename = function() {
      if (is.null(rv$selected_gene)) {
        "line_plot.pdf"
      } else {
        paste0("line_plot_", rv$selected_gene, "_", Sys.Date(), ".pdf")
      }
    },
    content = function(file) {
      tryCatch({
        # 获取当前绘图
        run_plotline <- load_plot_bundle("line")
        p <- run_plotline(selected_gene = rv$selected_gene, input_data = uploaded_data())
        file_ext <- tools::file_ext(file)
        if (tolower(file_ext) %in% c("png", "jpg", "jpeg", "tiff", "bmp")) {
          # 保存为栅格图像
          ggplot2::ggsave(file, plot = p,
                 width = 10, height = 6, dpi = 300,
                 bg = "white", device = file_ext)
        } else if (tolower(file_ext) == "pdf") {
          ggplot2::ggsave(file, plot = p,
                 width = 10, height = 6,
                 device = "pdf")
        } else {
          ggplot2::ggsave(file, plot = p,
                 width = 10, height = 6,
                 device = "pdf")
        }
        
      }, error = function(e) {
        # 如果出错，创建一个简单的错误图
        p_error <- ggplot2::ggplot() +
          ggplot2::annotate("text", x = 0.5, y = 0.5,
                   label = paste("Error generating plot:", e$message), 
                   size = 6) +
          ggplot2::theme_void()
        if (grepl("\\.pdf$", file, ignore.case = TRUE)) {
          ggplot2::ggsave(file, plot = p_error, width = 10, height = 6, device = "pdf")
        } else {
          ggplot2::ggsave(file, plot = p_error, width = 10, height = 6, dpi = 150,
                 bg = "white", device = "png")
        }
      })
    }
  )
  
  # --------显示曲线图----------
  output$curvePlot <- renderPlot({
    req(uploaded_data())
    # 条件1: 必须有选定的基因
    if (is.null(rv$selected_gene)) {
      # 显示提示信息
      return(
        ggplot2::ggplot() +
          ggplot2::annotate("text", x = 0.5, y = 0.5,
                   label = "Please select a gene from the list to display the curve.", 
                   size = 6) +
          ggplot2::theme_void()
      )
    }
    # 条件2: 检查是否有至少一个方法已运行
    has_method_run <- any(unlist(rv$run_status))
    if (!has_method_run) {
      return(
        ggplot2::ggplot() +
          ggplot2::annotate("text", x = 0.5, y = 0.5,
                   label = "Please run at least one method to display the curve.", 
                   size = 6) +
          ggplot2::theme_void()
      )
    }
    # 调用曲线图函数
    tryCatch({
      run_curve <- load_plot_bundle("curve")
      run_curve(selected_gene = rv$selected_gene, input_data = uploaded_data(), period = rv$analysis_period %||% 24)
    }, error = function(e) {
      ggplot2::ggplot() +
        ggplot2::annotate("text", x = 0.5, y = 0.5, label = paste("Error:", e$message), size = 6) +
        ggplot2::theme_void()
    })
  })
  
  # 曲线图下载
  output$download_curve_plot <- downloadHandler(
    filename = function() {
      if (is.null(rv$selected_gene)) {
        "curve_plot.pdf"
      } else {
        paste0("curve_plot_", rv$selected_gene, "_", Sys.Date(), ".pdf")
      }
    },
    content = function(file) {
      if (is.null(rv$selected_gene)) { # 条件1: 必须有选定的基因
        showNotification("Please select a gene first.", type = "warning")
        return()
      }
      has_method_run <- any(unlist(rv$run_status))# 条件2: 检查是否有至少一个方法已运行
      if (!has_method_run) {
        showNotification("Please run at least one method to download the curve.", type = "warning")
        return()
      }
      #保存图片
      tryCatch({
        run_curve <- load_plot_bundle("curve")
        p <- run_curve(selected_gene = rv$selected_gene, input_data = uploaded_data(), period = rv$analysis_period %||% 24)
        file_ext <- tools::file_ext(file)
        if (tolower(file_ext) %in% c("png", "jpg", "jpeg", "tiff", "bmp")) {
          ggplot2::ggsave(file, plot = p,
                 width = 10, height = 6, dpi = 300,
                 bg = "white", device = file_ext)
        } else if (tolower(file_ext) == "pdf") {
          ggplot2::ggsave(file, plot = p,
                 width = 10, height = 6,
                 device = "pdf")
        } else {
          ggplot2::ggsave(file, plot = p,
                 width = 10, height = 6,
                 device = "pdf")
        }
        
      }, error = function(e) {
        # 如果出错，创建一个简单的错误图
        p_error <- ggplot2::ggplot() +
          ggplot2::annotate("text", x = 0.5, y = 0.5,
                   label = paste("Error generating plot:", e$message), 
                   size = 6) +
          ggplot2::theme_void()
        # 保存错误图
        if (grepl("\\.pdf$", file, ignore.case = TRUE)) {
          ggplot2::ggsave(file, plot = p_error, width = 10, height = 6, device = "pdf")
        } else {
          ggplot2::ggsave(file, plot = p_error, width = 10, height = 6, dpi = 150,
                 bg = "white", device = "png")
        }
      })
    }
  )
    
  # --------Meta p-value 计算可用性检查------------
  output$metaPvalueCalculationAvailable <- reactive({
    # 检查是否至少有>=2个节律方法已运行，或>=2个mesor方法已运行
    supported_methods <- c("DODR", "LimoRhyde", "circacompare", 
                           "diffcircadian", "DiffcircaPipeline")
    mesor_methods <- c("circacompare", "diffcircadian", "DiffcircaPipeline")
    
    n_ready <- sum(sapply(supported_methods, function(method) {
      isTRUE(rv$run_status[[method]])
    }))
    n_mesor_ready <- sum(sapply(mesor_methods, function(method) {
      isTRUE(rv$run_status[[method]])
    }))
    
    return(n_ready >= 2 || n_mesor_ready >= 2)
  })
  outputOptions(output, "metaPvalueCalculationAvailable", suspendWhenHidden = FALSE)
  
  # 批量 meta-pvalue 结果是否可用（控制下载按钮显示）
  output$metaPAllResultsAvailable <- reactive({
    supported_methods <- c("DODR", "LimoRhyde", "circacompare",
                           "diffcircadian", "DiffcircaPipeline")
    n_ready <- sum(sapply(supported_methods, function(method) {
      isTRUE(rv$run_status[[method]])
    }))
    return(n_ready >= 2 && !is.null(rv$meta_p_all_results))
  })
  outputOptions(output, "metaPAllResultsAvailable", suspendWhenHidden = FALSE)
  
  # 批量 mesor meta-pvalue 结果是否可用（控制下载按钮显示）
  output$metaPAllMesorResultsAvailable <- reactive({
    mesor_methods <- c("circacompare", "diffcircadian", "DiffcircaPipeline")
    n_ready <- sum(sapply(mesor_methods, function(method) {
      isTRUE(rv$run_status[[method]])
    }))
    return(n_ready >= 2 && !is.null(rv$meta_p_mesor_all_results))
  })
  outputOptions(output, "metaPAllMesorResultsAvailable", suspendWhenHidden = FALSE)
  
  # 显示meta p-value值（从批量计算结果中获取当前基因的值）
  output$metaPvalueDisplay <- renderText({
    req(rv$selected_gene)
    req(rv$meta_p_all_results)
    
    gene <- rv$selected_gene
    if (gene %in% rv$meta_p_all_results$gene_id) {
      meta_pval <- rv$meta_p_all_results[rv$meta_p_all_results$gene_id == gene, "meta_pvalue"][1]
      
      if (is.na(meta_pval) || is.null(meta_pval)) {
        return("Not available")
      } else {
        # 格式化p值显示
        if (meta_pval < 0.001) {
          return(format(meta_pval, scientific = TRUE, digits = 3))
        } else {
          return(sprintf("%.4f", meta_pval))
        }
      }
    } else {
      return("Not available")
    }
  })
  
  # 显示 mesor meta p-value 值（从批量计算结果中获取当前基因的值）
  output$metaPvalueMesorDisplay <- renderText({
    req(rv$selected_gene)
    req(rv$meta_p_mesor_all_results)
    
    gene <- rv$selected_gene
    if (gene %in% rv$meta_p_mesor_all_results$gene_id) {
      meta_pval <- rv$meta_p_mesor_all_results[rv$meta_p_mesor_all_results$gene_id == gene, "meta_pvalue_mesor"][1]
      
      if (is.na(meta_pval) || is.null(meta_pval)) {
        return("Not available")
      } else {
        # 格式化p值显示
        if (meta_pval < 0.001) {
          return(format(meta_pval, scientific = TRUE, digits = 3))
        } else {
          return(sprintf("%.4f", meta_pval))
        }
      }
    } else {
      return("Not available")
    }
  })
  
  # 批量计算所有基因的Meta p-value按钮事件
  observeEvent(input$calculateAllMetaP, {
    req(require_idle_batch(), uploaded_data())
    
    supported_methods <- c("DODR", "LimoRhyde", "circacompare",
                           "diffcircadian", "DiffcircaPipeline")
    n_ready <- sum(sapply(supported_methods, function(method) {
      isTRUE(rv$run_status[[method]])
    }))
    
    mesor_methods <- c("circacompare", "diffcircadian", "DiffcircaPipeline")
    n_mesor_ready <- sum(sapply(mesor_methods, function(method) {
      isTRUE(rv$run_status[[method]])
    }))
    
    if (n_ready < 2 && n_mesor_ready < 2) {
      showNotification("At least 2 methods need to be completed to calculate meta p-values.", 
                       type = "warning", duration = 5)
      return()
    }
    
    results_list <- list(
      DODR             = if (isTRUE(rv$run_status$DODR)) rv$results$DODR else NULL,
      LimoRhyde        = if (isTRUE(rv$run_status$LimoRhyde)) rv$results$LimoRhyde else NULL,
      circacompare     = if (isTRUE(rv$run_status$circacompare)) rv$results$circacompare else NULL,
      diffcircadian    = if (isTRUE(rv$run_status$diffcircadian)) rv$results$diffcircadian else NULL,
      DiffcircaPipeline = if (isTRUE(rv$run_status$DiffcircaPipeline)) rv$results$DiffcircaPipeline$full_merged else NULL
    )
    
    mesor_results_list <- list(
      circacompare     = if (isTRUE(rv$run_status$circacompare)) rv$results$circacompare else NULL,
      diffcircadian    = if (isTRUE(rv$run_status$diffcircadian)) rv$results$diffcircadian else NULL,
      DiffcircaPipeline = if (isTRUE(rv$run_status$DiffcircaPipeline)) rv$results$DiffcircaPipeline$full_merged else NULL
    )
    
    withProgress(message = "Calculating meta p-values for all genes...", value = 0, {
      tryCatch({
        meta <- load_meta_bundle()
        if (n_ready >= 2) {
          rv$meta_p_all_results <- meta$run_meta_p_all(uploaded_data(), results_list)
        }
        if (n_mesor_ready >= 2) {
          rv$meta_p_mesor_all_results <- meta$run_meta_p_mesor_all(uploaded_data(), mesor_results_list)
        }
        showNotification("Meta p-value calculation completed.", 
                        type = "message", duration = 5)
      }, error = function(e) {
        showNotification(paste("Error in batch meta p-value calculation:", e$message),
                         type = "error", duration = 8)
        rv$meta_p_all_results <- NULL
        rv$meta_p_mesor_all_results <- NULL
      })
    })
  })
  
  # 重新计算所有基因Meta p-value按钮事件
  observeEvent(input$recalculateAllMetaP, {
    req(require_idle_batch())
    rv$meta_p_all_results <- NULL
    rv$meta_p_mesor_all_results <- NULL
  })
  
    # --------显示假设检验方法结果表格--------
  output$hypothesisTestTable <- renderDT({
    req(rv$selected_gene) # 确保有选中的基因
    gene <- rv$selected_gene
    hypothesis_test_list <- list()  # 假设检验方法
    
    # =======处理DODR结果========
    if (isTRUE(rv$run_status$DODR) && !is.null(rv$results$DODR)) {
      dodr_data <- rv$results$DODR
      gene_row <- dodr_data[dodr_data$gene_id == gene, , drop = FALSE]
      # gene_row <- dodr_data[rownames(dodr_data) == gene, , drop = FALSE]
      
      if (nrow(gene_row) > 0 && "meta.p.val" %in% names(gene_row)) {
        meta_pval <- gene_row$meta.p.val[1]
        p_value_display <- if (meta_pval < 0.001) {
          format(meta_pval, scientific = TRUE, digits = 3)
        } else {
          sprintf("%.4f", meta_pval)
        }
        
        hypothesis_test_list[["DODR"]] <- data.frame(
          Method = "DODR",
          p.diff_amp = "NA",
          p.diff_phase = "NA",
          p.diff_mesor = "NA",
          p.diff_overall = p_value_display,
          p.diff_fit = "NA",
          stringsAsFactors = FALSE
        )
      }
    }
    
    # =======处理LimoRhyde结果======
    if (isTRUE(rv$run_status$LimoRhyde) && !is.null(rv$results$LimoRhyde)) {
      limorhyde_data <- rv$results$LimoRhyde
      gene_row <- limorhyde_data[limorhyde_data$gene_id == gene, ,drop = FALSE] #geneid在第一列
      
      if (nrow(gene_row) > 0 && "p.overall_diff" %in% names(gene_row)) {
        p.overall_diff <- gene_row$p.overall_diff[1]
        p_value_display <- if (p.overall_diff < 0.001) {
          format(p.overall_diff, scientific = TRUE, digits = 3)
        } else {
          sprintf("%.4f", p.overall_diff)
        }
        
        hypothesis_test_list[["LimoRhyde"]] <- data.frame(
          Method = "LimoRhyde",
          p.diff_amp = "NA",
          p.diff_phase = "NA",
          p.diff_mesor = "NA",
          p.diff_overall = p_value_display,
          p.diff_fit = "NA",
          stringsAsFactors = FALSE
        )
      }
    }
    
    # =======处理circacompare结果=======
    if (isTRUE(rv$run_status$circacompare) && !is.null(rv$results$circacompare)) {
      circacompare_data <- rv$results$circacompare
      gene_row <- circacompare_data[circacompare_data$gene_id == gene, ,drop = FALSE] #geneid在第一列
      
      if (nrow(gene_row) > 0) {
        # 提取三个p值指标
        p_amp <- if ("p.value_diff_amp" %in% names(gene_row)) {
          p_val <- gene_row$p.value_diff_amp[1]
          if (!is.na(p_val) && p_val < 0.001) {
            format(p_val, scientific = TRUE, digits = 3)
          } else if (!is.na(p_val)) {
            sprintf("%.4f", p_val)
          } else {
            "NA"
          }
        } else {
          "NA"
        }
        
        p_phase <- if ("p.value_diff_phase" %in% names(gene_row)) {
          p_val <- gene_row$p.value_diff_phase[1]
          if (!is.na(p_val) && p_val < 0.001) {
            format(p_val, scientific = TRUE, digits = 3)
          } else if (!is.na(p_val)) {
            sprintf("%.4f", p_val)
          } else {
            "NA"
          }
        } else {
          "NA"
        }
        
        p_mesor <- if ("p.value_diff_mesor" %in% names(gene_row)) {
          p_val <- gene_row$p.value_diff_mesor[1]
          if (!is.na(p_val) && p_val < 0.001) {
            format(p_val, scientific = TRUE, digits = 3)
          } else if (!is.na(p_val)) {
            sprintf("%.4f", p_val)
          } else {
            "NA"
          }
        } else {
          "NA"
        }
        
        hypothesis_test_list[["circacompare"]] <- data.frame(
          Method = "circacompare",
          p.diff_amp = p_amp,
          p.diff_phase = p_phase,
          p.diff_mesor = p_mesor,
          p.diff_overall = "NA",
          p.diff_fit = "NA",
          stringsAsFactors = FALSE)
      }
    }
    
    # =======处理diffCircadian结果========
    if (isTRUE(rv$run_status$diffcircadian) && !is.null(rv$results$diffcircadian)) {
      diffcircadian_data <- rv$results$diffcircadian
      gene_row <- diffcircadian_data[diffcircadian_data$gene_id == gene, ,drop = FALSE]
      
      if (nrow(gene_row) > 0) {
        # 提取各个p值指标
        p_amp <- if ("p.value_diff_amp" %in% names(gene_row)) {
          p_val <- gene_row$p.value_diff_amp[1]
          if (!is.na(p_val) && p_val < 0.001) {
            format(p_val, scientific = TRUE, digits = 3)
          } else if (!is.na(p_val)) {
            sprintf("%.4f", p_val)
          } else {
            "NA"
          }
        } else {
          "NA"
        }
        
        p_phase <- if ("p.value_diff_phase" %in% names(gene_row)) {
          p_val <- gene_row$p.value_diff_phase[1]
          if (!is.na(p_val) && p_val < 0.001) {
            format(p_val, scientific = TRUE, digits = 3)
          } else if (!is.na(p_val)) {
            sprintf("%.4f", p_val)
          } else {
            "NA"
          }
        } else {
          "NA"
        }
        
        p_mesor <- if ("p.value_diff_mesor" %in% names(gene_row)) {
          p_val <- gene_row$p.value_diff_mesor[1]
          if (!is.na(p_val) && p_val < 0.001) {
            format(p_val, scientific = TRUE, digits = 3)
          } else if (!is.na(p_val)) {
            sprintf("%.4f", p_val)
          } else {
            "NA"
          }
        } else {
          "NA"
        }
        
        p_fit <- if ("p.value_diff_sigma2" %in% names(gene_row)) {
          p_val <- gene_row$p.value_diff_sigma2[1]
          if (!is.na(p_val) && p_val < 0.001) {
            format(p_val, scientific = TRUE, digits = 3)
          } else if (!is.na(p_val)) {
            sprintf("%.4f", p_val)
          } else {
            "NA"
          }
        } else {
          "NA"
        }
        
        hypothesis_test_list[["diffcircadian"]] <- data.frame(
          Method = "diffCircadian",
          p.diff_amp = p_amp,
          p.diff_phase = p_phase,
          p.diff_mesor = p_mesor,
          p.diff_overall = "NA",
          p.diff_fit = p_fit,
          stringsAsFactors = FALSE
        )
      }
    }
    
    
    # =======处理DCP结果==========
    if (isTRUE(rv$run_status$DiffcircaPipeline) && !is.null(rv$results$DiffcircaPipeline)) {
      DiffcircaPipeline_data <- rv$results$DiffcircaPipeline$full_merged
      # 检查数据框是否存在且不为空
      if (!is.null(DiffcircaPipeline_data) && nrow(DiffcircaPipeline_data) > 0) {
        gene_row <- DiffcircaPipeline_data[DiffcircaPipeline_data$gene_id == gene, ,drop = FALSE]
        
        if (nrow(gene_row) > 0) {
          # 提取各个p值指标
          p_amp <- if ("p.value_diff_amp" %in% names(gene_row)) {
            p_val <- gene_row$p.value_diff_amp[1]
            if (!is.na(p_val) && p_val < 0.001) {
              format(p_val, scientific = TRUE, digits = 3)
            } else if (!is.na(p_val)) {
              sprintf("%.4f", p_val)
            } else {
              "NA"
            }
          } else {
            "NA"
          }
          
          p_phase <- if ("p.value_diff_phase" %in% names(gene_row)) {
            p_val <- gene_row$p.value_diff_phase[1]
            if (!is.na(p_val) && p_val < 0.001) {
              format(p_val, scientific = TRUE, digits = 3)
            } else if (!is.na(p_val)) {
              sprintf("%.4f", p_val)
            } else {
              "NA"
            }
          } else {
            "NA"
          }
          
          p_mesor <- if ("p.value_diff_mesor" %in% names(gene_row)) {
            p_val <- gene_row$p.value_diff_mesor[1]
            if (!is.na(p_val) && p_val < 0.001) {
              format(p_val, scientific = TRUE, digits = 3)
            } else if (!is.na(p_val)) {
              sprintf("%.4f", p_val)
            } else {
              "NA"
            }
          } else {
            "NA"
          }
          
          p_all_parameter <- if ("p.value_diff_all_parameter" %in% names(gene_row)) {
            p_val <- gene_row$p.value_diff_all_parameter[1]
            if (!is.na(p_val) && p_val < 0.001) {
              format(p_val, scientific = TRUE, digits = 3)
            } else if (!is.na(p_val)) {
              sprintf("%.4f", p_val)
            } else {
              "NA"
            }
          } else {
            "NA"
          }
          
          p_fit <- if ("p.value_diff_R2" %in% names(gene_row)) {
            p_val <- gene_row$p.value_diff_R2[1]
            if (!is.na(p_val) && p_val < 0.001) {
              format(p_val, scientific = TRUE, digits = 3)
            } else if (!is.na(p_val)) {
              sprintf("%.4f", p_val)
            } else {
              "NA"
            }
          } else {
            "NA"
          }
          
          hypothesis_test_list[["DiffcircaPipeline"]] <- data.frame(
            Method = "DiffCircaPipeline",
            p.diff_amp = p_amp,
            p.diff_phase = p_phase,
            p.diff_mesor = p_mesor,
            p.diff_overall = p_all_parameter,
            p.diff_fit = p_fit,
            stringsAsFactors = FALSE
          )
        }
      }
    }
    
    
    # =======合并结果========
    if (length(hypothesis_test_list) > 0) {
      results_df <- do.call(rbind, hypothesis_test_list)
      rownames(results_df) <- NULL
      
      datatable(
        results_df,
        options = list(
          paging = FALSE,
          searching = FALSE,
          ordering = FALSE,
          dom = 't',
          info = FALSE,
          scrollX = TRUE,  # 启用水平滚动
          scrollY = "300px",  # 固定高度，启用垂直滚动
          scrollCollapse = TRUE
        ),
        rownames = FALSE,
        selection = 'none'
      ) 
    } else {
      # 如果没有找到任何假设检验方法结果
      datatable(
        data.frame(Message = "No hypothesis test results found for selected gene."),
        options = list(
          paging = FALSE,
          searching = FALSE,
          ordering = FALSE,
          dom = 't',
          info = FALSE
        ),
        rownames = FALSE,
        selection = 'none'
      )
    }
  })
  
  # --------显示模型选择方法结果表格--------
  output$modelSelectionTable <- renderDT({
    req(rv$selected_gene) # 确保有选中的基因
    gene <- rv$selected_gene
    model_selection_list <- list()  # 模型选择方法
    
    # ========处理compareRhythms结果======
    if (isTRUE(rv$run_status$compareRhythms) && !is.null(rv$results$compareRhythms)) {
      compareRhythms_data <- rv$results$compareRhythms$results
      gene_row <- compareRhythms_data[compareRhythms_data$gene_id == gene, , drop = FALSE]
      
      if (nrow(gene_row) > 0) {
        # 提取category和weights
        category <- if ("category" %in% names(gene_row)) {
          as.character(gene_row$category[1])
        } else {
          "NA"
        }
        
        weights <- if ("weights" %in% names(gene_row)) {
          weight_val <- gene_row$weights[1]
          if (!is.na(weight_val)) {
            sprintf("%.4f", weight_val)
          } else {
            "NA"
          }
        } else {
          "NA"
        }
        
        model_selection_list[["compareRhythms"]] <- data.frame(
          Method = "compareRhythms",
          category = category,
          weights = weights,
          stringsAsFactors = FALSE
        )
      }
    }
    # ========处理dryR结果======
    if (isTRUE(rv$run_status$dryR) && !is.null(rv$results$dryR)) {
      dryR_data <- rv$results$dryR$results
      gene_row <- dryR_data[dryR_data$gene_id == gene, , drop = FALSE]
      
      if (nrow(gene_row) > 0) {
        # 提取chosen_model和chosen_model_BICW
        category <- if ("chosen_model" %in% names(gene_row)) {
          as.character(gene_row$chosen_model[1])
        } else {
          "NA"
        }
        
        weights <- if ("chosen_model_BICW" %in% names(gene_row)) {
          weight_val <- gene_row$chosen_model_BICW[1]
          if (!is.na(weight_val)) {
            sprintf("%.4f", weight_val)
          } else {
            "NA"
          }
        } else {
          "NA"
        }
        
        model_selection_list[["dryR"]] <- data.frame(
          Method = "dryR",
          category = category,
          weights = weights,
          stringsAsFactors = FALSE
        )
      }
    }
    
    # ======合并模型选择方法结果======
    if (length(model_selection_list) > 0) {
      results_df <- do.call(rbind, model_selection_list)
      rownames(results_df) <- NULL
      
      datatable(
        results_df,
        options = list(
          paging = FALSE,
          searching = FALSE,
          ordering = FALSE,
          dom = 't',
          info = FALSE
        ),
        rownames = FALSE,
        selection = 'none'
      )
    } else {
      # 如果没有找到任何模型选择方法结果
      datatable(
        data.frame(Message = "No model selection results found for selected gene."),
        options = list(
          paging = FALSE,
          searching = FALSE,
          ordering = FALSE,
          dom = 't'
        ),
        rownames = FALSE,
        selection = 'none'
      )
    }
  })
  ###############-----文字介绍---------
  # 通用样式变量，方便统一修改
  #background-color:#f7f9fb;：设置柔和背景色
  #padding:15px;：增加内边距，让内容与边框有间距，看起来更舒展 
  #border-radius:8px;：四角变圆 
  #line-height:1.6;：设置行间距，让文字更易读        
  #border-left:5px solid #3c8dbc;：在左侧加彩色竖条       
  ui_box_style <- "background-color:#f7f9fb; padding:15px; border-radius:8px; line-height:1.6; border-left:5px solid #3c8dbc; color:#333;"
  ui_title_style <- "font-size:20px; font-weight:600; color:#3c8dbc; margin-bottom:8px;"
  ui_text_style <- "font-size:15px;"
  
  # DODR文字介绍
  # DODR text introduction
  output$dodr_text <- renderUI({
    HTML(paste0("
  <div style='", ui_box_style, "'>
    <div style='", ui_title_style, "'>Welcome to use DODR!</div>
    <div style='", ui_text_style, "'>
      DODR applies <b>linear least squares</b> and <b>robust fitting</b> approaches to identify 
      statistically significant differences in rhythmic patterns between experimental conditions.
      <br><br>
      It can evaluate differences in overall rhythmicity between two groups, but cannot specifically 
      assess individual rhythmic parameters such as mesor, amplitude, or phase.
    </div>
  </div>
  "))
  })
  
  # LimoRhyde文字介绍
  output$limorhyde_text <- renderUI({
    HTML(paste0("
  <div style='", ui_box_style, "'>
    <div style='", ui_title_style, "'>Welcome to use LimoRhyde!</div>
    <div style='", ui_text_style, "'>
      <p>This module integrates <b>LimoRhyde</b> and <b>LimoRhyde2</b> to analyze differential rhythmicity between two groups.</p>
      <ul>
        <li><b>LimoRhyde</b> calculates the differential rhythmicity <b>p-values</b> between two conditions.</li>
        <li><b>LimoRhyde2</b> estimates differences in <b>mesor</b>, <b>amplitude</b>, and <b>phase</b>.</li>
        <li>The final output merges both results for comprehensive rhythm statistics.</li>
      </ul>
    </div>
  </div>
  "))
  })
  
  # CircaCompare文字介绍
  output$circacompare_text <- renderUI({
    HTML(paste0("
  <div style='", ui_box_style, "'>
    <div style='", ui_title_style, "'>Welcome to use CircaCompare!</div>
    <div style='", ui_text_style, "'>
      <b>CircaCompare</b> estimates differences in <b>mesor</b>, <b>amplitude</b>, and <b>phase</b> between groups.
    </div>
  </div>
  "))
  })
  
  # diffCircadian文字介绍
  output$diffcircadian_text <- renderUI({
    HTML(paste0("
  <div style='", ui_box_style, "'>
    <div style='", ui_title_style, "'>Welcome to use diffCircadian!</div>
    <div style='", ui_text_style, "'>
      <b>diffCircadian</b> estimates differences in <b>mesor</b>, <b>amplitude</b>, <b>phase</b>, and <b>fit</b> between groups.
    </div>
  </div>
  "))
  })
  
  # DiffcircaPipeline文字介绍
  output$DiffcircaPipeline_text <- renderUI({
    HTML(paste0("
  <div style='", ui_box_style, "'>
    <div style='", ui_title_style, "'>Welcome to use DiffCircaPipeline!</div>
    <div style='", ui_text_style, "'>
      <p>The <b>DiffCircaPipeline</b> method returns three main results:</p>
      <ul style='margin-left:18px;'>
        <li><b>TOJR Classification:</b> Each biomarker is categorized into one of four temporal rhythm types (TORs):<br>
          &nbsp;&nbsp;① <b>RhyI</b> – rhythmic only in Group I<br>
          &nbsp;&nbsp;② <b>RhyII</b> – rhythmic only in Group II<br>
          &nbsp;&nbsp;③ <b>RhyBoth</b> – rhythmic in both groups<br>
          &nbsp;&nbsp;④ <b>Arrhy</b> – arrhythmic in both groups
        </li>
        <li><b>Fitness Test:</b> Conducted for biomarkers rhythmic in one or more groups (RhyI, RhyII, or RhyBoth).</li>
        <li><b>Parameter Test:</b> Conducted for biomarkers rhythmic in both groups, assessing differences in phase (Δϕ), amplitude (ΔA), and MESOR (ΔM).</li>
      </ul>
    </div>
  </div>
  "))
  })
  
  # compareRhythms文字介绍
  output$compareRhythms_text <- renderUI({
    HTML(paste0("
  <div style='", ui_box_style, "'>
    <div style='", ui_title_style, "'>Welcome to use compareRhythms!</div>
    <div style='", ui_text_style, "'>
      <p>This method provides two approaches: <b>hypothesis testing</b> and <b>model selection</b>.</p>
      <p>Recommended analysis methods by data type:</p>
      <ul>
        <li>Microarray → <code>model</code> / <code>dodr</code> / <code>limma</code></li>
        <li>RNA-seq counts → <code>deseq2</code> / <code>edger</code> / <code>voom</code> (better handling of outliers)</li>
        <li>Normalized data (TPM, FPKM, log2, etc.) → <code>model</code> / <code>dodr</code></li>
      </ul>
    </div>
  </div>
  "))
  })
  
  # dryR文字介绍
  output$dryR_text <- renderUI({
    HTML(paste0("
    <div style='", ui_box_style, "'>
      <div style='", ui_title_style, "'>Welcome to use dryR!</div>
      <div style='", ui_text_style, "'>
        <p>This method performs <b>model selection</b> for rhythmic data.</p>
        <p>If you want to detect differential rhythmic genes across <b>two or more groups</b>, this method is highly suitable.</p>
        <p><b>dryR</b> estimates differences in <b>amplitude</b>, <b>phase</b>, and calculates p-values for differences between groups.</p>
      </div>
    </div>
  "))
  })
  
  
  ###############-----调用DODR-----
  observeEvent(input$run_dodr, {
    req(require_idle_batch(), uploaded_data(), require_analysis_period())
    data <- as.data.frame(uploaded_data())
    withProgress(message = "Running DODR...", value = 0.5, {
      tryCatch(run_single_method("DODR", data, rv, input, individual = TRUE, on_result = function(method, result) record_analysis_result(input$Period)),
               error = function(e) showNotification(paste("DODR failed:", e$message), type = "error", duration = 5))
    })
  })
  dodr_res <- reactive({
    req(rv$individual_results$DODR)
  })
  
  output$dodr_result <- renderDT({
    req(dodr_res())
    datatable(dodr_res(), options = list(pageLength = 10, scrollX = TRUE),
              filter = "top")      # 在每列上方添加筛选输入框,保留行名
  })
  
  #下载dodr结果表格，对应ui: downloadButton("download_dodr")
  output$download_dodr <- downloadHandler(
    filename = function() {
      paste0("DODR_results_", Sys.Date(), ".csv")
    },
    content = function(file) {
      req(dodr_res())
      # 尝试写入文件，如果出错则显示错误
      tryCatch({
        write.csv(dodr_res(), file, row.names = FALSE)
      }, error = function(e) {
        # 可以在这里添加错误处理，例如显示一个通知
        stop("Failed to write CSV file: ", e$message)
      })
    }
  )
  
  ################----调用Limorhyde----
  observeEvent(input$run_limorhyde, {
    req(require_idle_batch(), uploaded_data(), require_analysis_period())
    data <- as.data.frame(uploaded_data())
    withProgress(message = "Running LimoRhyde...", value = 0.5, {
      tryCatch(run_single_method("LimoRhyde", data, rv, input, individual = TRUE, on_result = function(method, result) record_analysis_result(input$Period)),
               error = function(e) showNotification(paste("LimoRhyde failed:", e$message), type = "error", duration = 5))
    })
  })
  limorhyde_res <- reactive({
    req(rv$individual_results$LimoRhyde)
  })
  
  output$limorhyde_result <- renderDT({
    req(limorhyde_res())
    datatable(limorhyde_res(), options = list(pageLength = 10, scrollX = TRUE),
              filter = "top")      # 在每列上方添加筛选输入框,保留行名
  })
  
  # 下载LimoRhyde结果表格
  output$download_limorhyde <- downloadHandler(
    filename = function() {
      paste0("LimoRhyde_results_", Sys.Date(), ".csv")
    },
    content = function(file) {
      req(limorhyde_res())
      # 尝试写入文件，如果出错则显示错误
      tryCatch({
        write.csv(limorhyde_res(), file, row.names = FALSE)
      }, error = function(e) {
        # 可以在这里添加错误处理，例如显示一个通知
        stop("Failed to write CSV file: ", e$message)
      })
    }
  )
  ################----调用circacompare-----
  observeEvent(input$run_circacompare, {
    req(require_idle_batch(), uploaded_data(), require_analysis_period())
    data <- as.data.frame(uploaded_data())
    withProgress(message = "Running CircaCompare...", value = 0.5, {
      tryCatch(run_single_method("circacompare", data, rv, input, individual = TRUE, on_result = function(method, result) record_analysis_result(input$Period)),
               error = function(e) showNotification(paste("CircaCompare failed:", e$message), type = "error", duration = 5))
    })
  })
  circacompare_res <- reactive({
    req(rv$individual_results$circacompare)
  })
  
  output$circacompare_result <- renderDT({
    req(circacompare_res())
    datatable(circacompare_res(), options = list(pageLength = 10, scrollX = TRUE),
              filter = "top")
  })
  
  # 下载circacompare结果表格
  output$download_circacompare <- downloadHandler(
    filename = function() {
      paste0("CircaCompare_results_", Sys.Date(), ".csv")
    },
    content = function(file) {
      req(circacompare_res())
      tryCatch({
        write.csv(circacompare_res(), file, row.names = FALSE)
      }, error = function(e) {
        stop("Failed to write CSV file: ", e$message)
      })
    }
  )
  
  ################----调用diffcircadian-----
  observeEvent(input$run_diffcircadian, {
    req(require_idle_batch(), uploaded_data(), require_analysis_period())
    data <- as.data.frame(uploaded_data())
    withProgress(message = "Running diffCircadian...", value = 0.5, {
      tryCatch(run_single_method("diffcircadian", data, rv, input, individual = TRUE, on_result = function(method, result) record_analysis_result(input$Period)),
               error = function(e) showNotification(paste("diffCircadian failed:", e$message), type = "error", duration = 5))
    })
  })
  diffcircadian_res <- reactive({
    req(rv$individual_results$diffcircadian)
  })
  
  output$diffcircadian_result <- renderDT({
    req(diffcircadian_res())
    datatable(diffcircadian_res(), options = list(pageLength = 10, scrollX = TRUE),
              filter = "top")
  })
  
  # 下载diffcircadian结果表格
  output$download_diffcircadian <- downloadHandler(
    filename = function() {
      paste0("diffCircadian_results_", Sys.Date(), ".csv")
    },
    content = function(file) {
      req(diffcircadian_res())
      tryCatch({
        write.csv(diffcircadian_res(), file, row.names = FALSE)
      }, error = function(e) {
        stop("Failed to write CSV file: ", e$message)
      })
    }
  )
  
  ################----调用DiffcircaPipeline-----
  observeEvent(input$run_DiffcircaPipeline, {
    req(require_idle_batch(), uploaded_data(), require_analysis_period())
    data <- as.data.frame(uploaded_data())
    withProgress(message = "Running DiffCircaPipeline...", value = 0.5, {
      tryCatch(run_single_method("DiffcircaPipeline", data, rv, input, individual = TRUE, on_result = function(method, result) record_analysis_result(input$Period)),
               error = function(e) showNotification(paste("DiffCircaPipeline failed:", e$message), type = "error", duration = 5))
    })
  })
  DiffcircaPipeline_res <- reactive({
    req(rv$individual_results$DiffcircaPipeline)
  })
  
  #获取DiffcircaPipeline结果
  # 表1: 输出结果
  output$DiffcircaPipeline_result <- renderDT({
    req(DiffcircaPipeline_res())
    datatable(DiffcircaPipeline_res()$full_merged,options = list(pageLength = 10, scrollX = TRUE),
              filter = "top")
  })
  # 下载DiffcircaPipeline结果表格
  output$download_DiffcircaPipeline <- downloadHandler(
    filename = function() {
      paste0("DiffCircaPipeline_results_", Sys.Date(), ".csv")
    },
    content = function(file) {
      req(DiffcircaPipeline_res())
      tryCatch({
        write.csv(DiffcircaPipeline_res()$full_merged, file, row.names = FALSE)
      }, error = function(e) {
        stop("Failed to write CSV file: ", e$message)
      })
    }
  )
  
  # 表2: 分类统计
  output$DiffcircaPipeline_category <- renderTable({
    req(DiffcircaPipeline_res())
    DiffcircaPipeline_res()$category
  }, bordered = TRUE, striped = TRUE, hover = TRUE)
  
  # 表2: 分类统计
  output$DiffcircaPipeline_category <- renderTable({
    req(DiffcircaPipeline_res())
    # 使用转换后的category数据
    if (!is.null(DiffcircaPipeline_res()$category_transformed)) {
      category_data <- DiffcircaPipeline_res()$category_transformed
      
      display_data <- data.frame(
        Category = category_data$Category,
        Count = category_data$Count,
        Percentage = paste0(category_data$Percentage, "%")
      )
      
      total_row <- data.frame(
        Category = "Total",
        Count = sum(category_data$Count),
        Percentage = "100%"
      )
      display_data <- rbind(display_data, total_row)
      return(display_data)
    } else {
      return(data.frame(
        Category = "No classification data available",
        Count = 0,
        Percentage = "0%"
      ))
    }
  }, 
  bordered = TRUE, 
  striped = TRUE, 
  hover = TRUE,
  align = 'c',
  width = '100%',
  rownames = FALSE,
  caption = "Classification Summary of Rhythmic Patterns",
  caption.placement = "top")
  
  # 饼图DiffcircaPipeline
  output$DiffcircaPipeline_pie_chart <- renderPlotly({
    req(DiffcircaPipeline_res())
    if (!is.null(DiffcircaPipeline_res()$category_transformed)) {
      category_data <- DiffcircaPipeline_res()$category_transformed
      
      total_genes <- sum(category_data$Count)
      category_data$Percent <- round(category_data$Count / total_genes * 100, 1)
      category_data$FullLabel <- paste0(
        category_data$Category, "\n", category_data$Count, " (", category_data$Percent, "%)"
      )
      
      colors <- c('#3498db', '#2ecc71', '#e74c3c', '#f39c12', '#9b59b6', 
                  '#1abc9c', '#d35400', '#c0392b', '#16a085', '#8e44ad')
      
      p <- plot_ly(
        category_data,
        labels = ~Category,
        values = ~Count,
        type = 'pie',
        text = ~FullLabel,
        textinfo = 'text',
        hoverinfo = 'label+value+percent',
        textposition = 'inside',
        insidetextfont = list(color = '#FFFFFF', size = 11),
        marker = list(
          colors = colors[1:nrow(category_data)],
          line = list(color = '#FFFFFF', width = 2)
        ),
        hole = 0.4,
        rotation = 45
      )
      p <- p %>% layout(
        title = list(
          text = "Rhythmic Pattern Classification (DiffCircaPipeline)",
          font = list(size = 18, color = '#2c3e50'),
          y = 0.95
        ),
        showlegend = TRUE,
        legend = list(
          orientation = "v",
          x = 0.85,
          y = 0.5,
          xanchor = 'left',
          bgcolor = 'rgba(255, 255, 255, 0.9)',
          bordercolor = '#CCCCCC',
          borderwidth = 1
        ),
        paper_bgcolor = 'white',  
        plot_bgcolor = 'white',  
        margin = list(l = 10, r = 130, t = 50, b = 10),
        uniformtext = list(minsize = 10, mode = "hide"),
        annotations = list(
          list(
            text = paste0("Total: ", total_genes, " genes"),
            x = 0.5,
            y = 0.5,
            xref = "paper",
            yref = "paper",
            showarrow = FALSE,
            font = list(size = 12, color = '#7f8c8d')
          )
        )
      )
      p <- p %>% config(
        displaylogo = FALSE,
        modeBarButtonsToAdd = list("drawline", "drawopenpath", "drawclosedpath", "drawcircle", "drawrect", "eraseshape"),
        toImageButtonOptions = list(
          format = "png",
          filename = "DiffcircaPipeline_rhythmic_patterns_pie",
          height = 600,
          width = 1000,
          scale = 2
        )
      )
      return(p)
    }
  })
  
  # 柱状图DiffcircaPipeline
  output$DiffcircaPipeline_bar_plot <- renderPlotly({
    req(DiffcircaPipeline_res())
    
    if (!is.null(DiffcircaPipeline_res()$category_transformed)) {
      category_data <- DiffcircaPipeline_res()$category_transformed
      total_genes <- sum(category_data$Count)
      category_data$Percentage <- round(category_data$Count / total_genes * 100, 1)
      
      category_data <- category_data[order(-category_data$Count), ]
      category_data$Category <- factor(category_data$Category, 
                                       levels = rev(category_data$Category[order(category_data$Count)]))
      
      colors <- c("#3498db", "#2ecc71", "#e74c3c", "#f39c12", "#9b59b6",
                  "#1abc9c", "#d35400", "#34495e", "#16a085", "#8e44ad")
      
      p <- plot_ly(
        category_data,
        x = ~Count,
        y = ~reorder(Category, Count),
        type = 'bar',
        orientation = 'h',
        marker = list(
          color = colors[1:nrow(category_data)],
          line = list(color = 'rgba(255, 255, 255, 0.8)', width = 2)
        )
      )
      p <- p %>% add_annotations(
        x = ~Count,
        y = ~reorder(Category, Count),
        text = ~paste0(Count, " (", Percentage, "%)"),
        xanchor = 'left',
        yanchor = 'middle',
        showarrow = FALSE,
        font = list(color = '#2c3e50', size = 11, weight = 'bold'),
        xshift = 10,
        bgcolor = 'rgba(255, 255, 255, 0.8)',
        bordercolor = 'rgba(52, 152, 219, 0.3)',
        borderwidth = 1,
        borderpad = 4,
        align = 'center'
      )
      p <- p %>% layout(
        title = list(
          text = paste0("<b>Rhythmic Pattern Classification (DiffCircaPipeline)</b><br>",
                        "<span style='font-size:12px; color:#7f8c8d'>Total: ", total_genes, " genes</span>"),
          y = 0.95,
          x = 0.05,
          xanchor = 'left'
        ),
        xaxis = list(
          title = "<b>Number of Genes</b>",
          showgrid = TRUE,
          gridcolor = 'rgba(220, 220, 220, 0.6)',
          zeroline = FALSE,
          showline = TRUE,
          linecolor = '#bdc3c7',
          range = c(0, max(category_data$Count) * 1.18),
          tickformat = ',d'
        ),
        yaxis = list(
          title = "<b>Classification Category</b>",
          showgrid = FALSE,
          categoryorder = "array",
          categoryarray = ~reorder(Category, Count),
          automargin = TRUE
        ),
        showlegend = FALSE,
        paper_bgcolor = 'white',  
        plot_bgcolor = 'white',  
        margin = list(l = 150, r = 30, t = 70, b = 60)
      )
      p <- p %>% config(
        displaylogo = FALSE,
        modeBarButtonsToAdd = list("drawline", "drawopenpath", "drawclosedpath", "drawcircle", "drawrect", "eraseshape"),
        toImageButtonOptions = list(
          format = "png",
          filename = "DiffcircaPipeline_rhythmic_patterns_bar",
          height = 600,
          width = 1000,
          scale = 2
        )
      )
      
      return(p)
    } 
  })
  
  
  ################----调用compareRhythms-----
  observeEvent(input$run_compareRhythms, {
    req(require_idle_batch(), uploaded_data(), require_analysis_period())
    data <- as.data.frame(uploaded_data())
    withProgress(message = "Running compareRhythms...", value = 0.5, {
      tryCatch(run_single_method("compareRhythms", data, rv, input, individual = TRUE, on_result = function(method, result) record_analysis_result(input$Period)),
               error = function(e) showNotification(paste("compareRhythms failed:", e$message), type = "error", duration = 5))
    })
  })
  compareRhythms_res <- reactive({
    req(rv$individual_results$compareRhythms)
  })
  
  # 表1: 输出结果
  output$compareRhythms_result <- renderDT({
    req(compareRhythms_res())
    datatable(compareRhythms_res()$results,options = list(pageLength = 10, scrollX = TRUE),
              filter = "top")
  })
  # 下载compareRhythms结果表格
  output$download_compareRhythms <- downloadHandler(
    filename = function() {
      paste0("compareRhythms_results_", Sys.Date(), ".csv")
    },
    content = function(file) {
      req(compareRhythms_res())
      tryCatch({
        write.csv(compareRhythms_res()$results, file, row.names = FALSE)
      }, error = function(e) {
        stop("Failed to write CSV file: ", e$message)
      })
    }
  )
  
  # 表2: 分类统计
  output$compareRhythms_category <- renderTable({
    req(compareRhythms_res())
    # 使用转换后的category数据
    if (!is.null(compareRhythms_res()$category_transformed)) {
      category_data <- compareRhythms_res()$category_transformed
      
      display_data <- data.frame(
        Category = category_data$Category,
        Count = category_data$Count,
        Percentage = paste0(category_data$Percentage, "%")
      )
      
      total_row <- data.frame(
        Category = "Total",
        Count = sum(category_data$Count),
        Percentage = "100%"
      )
      display_data <- rbind(display_data, total_row)
      return(display_data)
    } else {
      return(data.frame(
        Category = "No classification data available",
        Count = 0,
        Percentage = "0%"
      ))
    }
  }, 
  bordered = TRUE, 
  striped = TRUE, 
  hover = TRUE,
  align = 'c',
  width = '100%',
  rownames = FALSE,
  caption = "Classification Summary of Rhythmic Patterns",
  caption.placement = "top")
  
  # 饼图compareRhythms
  output$category_pie_chart <- renderPlotly({
    req(compareRhythms_res())
    if (!is.null(compareRhythms_res()$category_transformed)) {
      category_data <- compareRhythms_res()$category_transformed
      
      total_genes <- sum(category_data$Count)
      category_data$Percent <- round(category_data$Count / total_genes * 100, 1)
      category_data$FullLabel <- paste0(
        category_data$Category, "\n", category_data$Count, " (", category_data$Percent, "%)"
      )
      
      colors <- c('#3498db', '#2ecc71', '#e74c3c', '#f39c12', '#9b59b6', 
                  '#1abc9c', '#d35400', '#c0392b', '#16a085', '#8e44ad')
      
      p <- plot_ly(
        category_data,
        labels = ~Category,
        values = ~Count,
        type = 'pie',
        text = ~FullLabel,
        textinfo = 'text',
        hoverinfo = 'label+value+percent',
        textposition = 'inside',
        insidetextfont = list(color = '#FFFFFF', size = 11),
        marker = list(
          colors = colors[1:nrow(category_data)],
          line = list(color = '#FFFFFF', width = 2)
        ),
        hole = 0.4,
        rotation = 45
      )
      p <- p %>% layout(
        title = list(
          text = "Rhythmic Pattern Classification (compareRhythms)",
          font = list(size = 18, color = '#2c3e50'),
          y = 0.95
        ),
        showlegend = TRUE,
        legend = list(
          orientation = "v",
          x = 0.85,
          y = 0.5,
          xanchor = 'left',
          bgcolor = 'rgba(255, 255, 255, 0.9)',
          bordercolor = '#CCCCCC',
          borderwidth = 1
        ),
        paper_bgcolor = 'white',  
        plot_bgcolor = 'white',  
        margin = list(l = 10, r = 130, t = 50, b = 10),
        uniformtext = list(minsize = 10, mode = "hide"),
        annotations = list(
          list(
            text = paste0("Total: ", total_genes, " genes"),
            x = 0.5,
            y = 0.5,
            xref = "paper",
            yref = "paper",
            showarrow = FALSE,
            font = list(size = 12, color = '#7f8c8d')
          )
        )
      )
      p <- p %>% config(
        displaylogo = FALSE,
        modeBarButtonsToAdd = list("drawline", "drawopenpath", "drawclosedpath", "drawcircle", "drawrect", "eraseshape"),
        toImageButtonOptions = list(
          format = "png",
          filename = "rhythmic_patterns_pie",
          height = 600,
          width = 1000,
          scale = 2  # 2倍分辨率
        )
      )
      return(p)
    }
  })
  # 柱状图
  output$category_bar_plot <- renderPlotly({
    req(compareRhythms_res())
    
    if (!is.null(compareRhythms_res()$category_transformed)) {
      category_data <- compareRhythms_res()$category_transformed
      total_genes <- sum(category_data$Count)
      category_data$Percentage <- round(category_data$Count / total_genes * 100, 1)
      
      category_data <- category_data[order(-category_data$Count), ]
      category_data$Category <- factor(category_data$Category, 
                                       levels = rev(category_data$Category[order(category_data$Count)]))
      
      colors <- c("#3498db", "#2ecc71", "#e74c3c", "#f39c12", "#9b59b6",
                  "#1abc9c", "#d35400", "#34495e", "#16a085", "#8e44ad")
      
      p <- plot_ly(
        category_data,
        x = ~Count,
        y = ~reorder(Category, Count),
        type = 'bar',
        orientation = 'h',
        marker = list(
          color = colors[1:nrow(category_data)],
          line = list(color = 'rgba(255, 255, 255, 0.8)', width = 2)
        )
      )
      p <- p %>% add_annotations(
        x = ~Count,
        y = ~reorder(Category, Count),
        text = ~paste0(Count, " (", Percentage, "%)"),
        xanchor = 'left',
        yanchor = 'middle',
        showarrow = FALSE,
        font = list(color = '#2c3e50', size = 11, weight = 'bold'),
        xshift = 10,
        bgcolor = 'rgba(255, 255, 255, 0.8)',
        bordercolor = 'rgba(52, 152, 219, 0.3)',
        borderwidth = 1,
        borderpad = 4,
        align = 'center'
      )
      p <- p %>% layout(
        title = list(
          text = paste0("<b>Rhythmic Pattern Classification (compareRhythms)</b><br>",
                        "<span style='font-size:12px; color:#7f8c8d'>Total: ", total_genes, " genes</span>"),
          y = 0.95,
          x = 0.05,
          xanchor = 'left'
        ),
        xaxis = list(
          title = "<b>Number of Genes</b>",
          showgrid = TRUE,
          gridcolor = 'rgba(220, 220, 220, 0.6)',
          zeroline = FALSE,
          showline = TRUE,
          linecolor = '#bdc3c7',
          range = c(0, max(category_data$Count) * 1.18),
          tickformat = ',d'
        ),
        yaxis = list(
          title = "<b>Classification Category</b>",
          showgrid = FALSE,
          categoryorder = "array",
          categoryarray = ~reorder(Category, Count),
          automargin = TRUE
        ),
        showlegend = FALSE,
        paper_bgcolor = 'white',  
        plot_bgcolor = 'white',  
        margin = list(l = 150, r = 30, t = 70, b = 60)
      )
      p <- p %>% config(
        displaylogo = FALSE,
        modeBarButtonsToAdd = list("drawline", "drawopenpath", "drawclosedpath", "drawcircle", "drawrect", "eraseshape"),
        toImageButtonOptions = list(
          format = "png",
          filename = "rhythmic_patterns_bar",
          height = 600,
          width = 1000,
          scale = 2  # 2倍分辨率
        )
      )
      
      return(p)
    } 
  })
  
  ################----调用dryR-----
  observeEvent(input$run_dryR, {
    req(require_idle_batch(), uploaded_data(), require_analysis_period())
    data <- as.data.frame(uploaded_data())
    withProgress(message = "Running dryR...", value = 0.5, {
      tryCatch(run_single_method("dryR", data, rv, input, individual = TRUE, on_result = function(method, result) record_analysis_result(input$Period)),
               error = function(e) showNotification(paste("dryR failed:", e$message), type = "error", duration = 5))
    })
  })
  dryR_res <- reactive({
    req(rv$individual_results$dryR)
  })
  
  # 表1: 输出结果
  output$dryR_result <- renderDT({
    req(dryR_res())
    datatable(dryR_res()$results,
              options = list(pageLength = input$dryR_page_length, 
                             scrollX = TRUE),
              filter = "top")
  })
  
  # 表2: 分类统计
  output$dryR_category <- renderTable({
    req(dryR_res())
    # 使用转换后的category数据
    if (!is.null(dryR_res()$category_transformed)) {
      category_data <- dryR_res()$category_transformed
      
      display_data <- data.frame(
        Category = category_data$Category,
        Count = category_data$Count,
        Percentage = paste0(category_data$Percentage, "%")
      )
      
      total_row <- data.frame(
        Category = "Total",
        Count = sum(category_data$Count),
        Percentage = "100%"
      )
      display_data <- rbind(display_data, total_row)
      return(display_data)
    } else {
      return(data.frame(
        Category = "No classification data available",
        Count = 0,
        Percentage = "0%"
      ))
    }
  }, 
  bordered = TRUE, 
  striped = TRUE, 
  hover = TRUE,
  align = 'c',
  width = '100%',
  rownames = FALSE,
  caption = "Classification Summary of Rhythmic Patterns",
  caption.placement = "top")
  
  # 饼图dryR
  output$dryR_pie_chart <- renderPlotly({
    req(dryR_res())
    if (!is.null(dryR_res()$category_transformed)) {
      category_data <- dryR_res()$category_transformed
      
      total_genes <- sum(category_data$Count)
      category_data$Percent <- round(category_data$Count / total_genes * 100, 1)
      category_data$FullLabel <- paste0(
        category_data$Category, "\n", category_data$Count, " (", category_data$Percent, "%)"
      )
      
      colors <- c('#3498db', '#2ecc71', '#e74c3c', '#f39c12', '#9b59b6', 
                  '#1abc9c', '#d35400', '#c0392b', '#16a085', '#8e44ad')
      
      p <- plot_ly(
        category_data,
        labels = ~Category,
        values = ~Count,
        type = 'pie',
        text = ~FullLabel,
        textinfo = 'text',
        hoverinfo = 'label+value+percent',
        textposition = 'inside',
        insidetextfont = list(color = '#FFFFFF', size = 11),
        marker = list(
          colors = colors[1:nrow(category_data)],
          line = list(color = '#FFFFFF', width = 2)
        ),
        hole = 0.4,
        rotation = 45
      )
      p <- p %>% layout(
        title = list(
          text = "Rhythmic Pattern Classification (dryR)",
          font = list(size = 18, color = '#2c3e50'),
          y = 0.95
        ),
        showlegend = TRUE,
        legend = list(
          orientation = "v",
          x = 0.85,
          y = 0.5,
          xanchor = 'left',
          bgcolor = 'rgba(255, 255, 255, 0.9)',
          bordercolor = '#CCCCCC',
          borderwidth = 1
        ),
        paper_bgcolor = 'white',  
        plot_bgcolor = 'white',  
        margin = list(l = 10, r = 130, t = 50, b = 10),
        uniformtext = list(minsize = 10, mode = "hide"),
        annotations = list(
          list(
            text = paste0("Total: ", total_genes, " genes"),
            x = 0.5,
            y = 0.5,
            xref = "paper",
            yref = "paper",
            showarrow = FALSE,
            font = list(size = 12, color = '#7f8c8d')
          )
        )
      )
      p <- p %>% config(
        displaylogo = FALSE,
        modeBarButtonsToAdd = list("drawline", "drawopenpath", "drawclosedpath", "drawcircle", "drawrect", "eraseshape"),
        toImageButtonOptions = list(
          format = "png",
          filename = "dryR_rhythmic_patterns_pie",
          height = 600,
          width = 1000,
          scale = 2
        )
      )
      return(p)
    }
  })
  
  # 柱状图dryR
  output$dryR_bar_plot <- renderPlotly({
    req(dryR_res())
    
    if (!is.null(dryR_res()$category_transformed)) {
      category_data <- dryR_res()$category_transformed
      total_genes <- sum(category_data$Count)
      category_data$Percentage <- round(category_data$Count / total_genes * 100, 1)
      
      category_data <- category_data[order(-category_data$Count), ]
      category_data$Category <- factor(category_data$Category, 
                                       levels = rev(category_data$Category[order(category_data$Count)]))
      
      colors <- c("#3498db", "#2ecc71", "#e74c3c", "#f39c12", "#9b59b6",
                  "#1abc9c", "#d35400", "#34495e", "#16a085", "#8e44ad")
      
      p <- plot_ly(
        category_data,
        x = ~Count,
        y = ~reorder(Category, Count),
        type = 'bar',
        orientation = 'h',
        marker = list(
          color = colors[1:nrow(category_data)],
          line = list(color = 'rgba(255, 255, 255, 0.8)', width = 2)
        )
      )
      p <- p %>% add_annotations(
        x = ~Count,
        y = ~reorder(Category, Count),
        text = ~paste0(Count, " (", Percentage, "%)"),
        xanchor = 'left',
        yanchor = 'middle',
        showarrow = FALSE,
        font = list(color = '#2c3e50', size = 11, weight = 'bold'),
        xshift = 10,
        bgcolor = 'rgba(255, 255, 255, 0.8)',
        bordercolor = 'rgba(52, 152, 219, 0.3)',
        borderwidth = 1,
        borderpad = 4,
        align = 'center'
      )
      p <- p %>% layout(
        title = list(
          text = paste0("<b>Rhythmic Pattern Classification (dryR)</b><br>",
                        "<span style='font-size:12px; color:#7f8c8d'>Total: ", total_genes, " genes</span>"),
          y = 0.95,
          x = 0.05,
          xanchor = 'left'
        ),
        xaxis = list(
          title = "<b>Number of Genes</b>",
          showgrid = TRUE,
          gridcolor = 'rgba(220, 220, 220, 0.6)',
          zeroline = FALSE,
          showline = TRUE,
          linecolor = '#bdc3c7',
          range = c(0, max(category_data$Count) * 1.18),
          tickformat = ',d'
        ),
        yaxis = list(
          title = "<b>Classification Category</b>",
          showgrid = FALSE,
          categoryorder = "array",
          categoryarray = ~reorder(Category, Count),
          automargin = TRUE
        ),
        showlegend = FALSE,
        paper_bgcolor = 'white',  
        plot_bgcolor = 'white',  
        margin = list(l = 150, r = 30, t = 70, b = 60)
      )
      p <- p %>% config(
        displaylogo = FALSE,
        modeBarButtonsToAdd = list("drawline", "drawopenpath", "drawclosedpath", "drawcircle", "drawrect", "eraseshape"),
        toImageButtonOptions = list(
          format = "png",
          filename = "dryR_rhythmic_patterns_bar",
          height = 600,
          width = 1000,
          scale = 2
        )
      )
      
      return(p)
    } 
  })
  
  # 下载dryR结果表格
  output$download_dryR <- downloadHandler(
    filename = function() {
      paste0("dryR_results_", Sys.Date(), ".csv")
    },
    content = function(file) {
      req(dryR_res())
      tryCatch({
        write.csv(dryR_res()$results, file, row.names = FALSE)
      }, error = function(e) {
        stop("Failed to write CSV file: ", e$message)
      })
    }
  )
  
  # 下载批量 meta-pvalue 结果表格（包含 meta-P 及各方法参数 P 值）
  output$download_meta_p_all <- downloadHandler(
    filename = function() {
      paste0("meta_pvalue_results_", Sys.Date(), ".csv")
    },
    content = function(file) {
      tryCatch({
        result_df <- rv$meta_p_all_results
        # 如果 mesor meta p-value 已计算，按 gene_id 对齐后追加到同一 CSV
        if (!is.null(rv$meta_p_mesor_all_results) && nrow(rv$meta_p_mesor_all_results) > 0) {
          mesor_df <- rv$meta_p_mesor_all_results
          # 避免 gene_id 重复：先去掉 mesor 表的 gene_id 列
          mesor_df <- mesor_df[, !colnames(mesor_df) %in% "gene_id", drop = FALSE]
          if (!is.null(result_df) && nrow(result_df) > 0) {
            idx <- match(result_df$gene_id, rv$meta_p_mesor_all_results$gene_id)
            for (col in colnames(mesor_df)) {
              result_df[[col]] <- mesor_df[[col]][idx]
            }
          } else {
            # 只有 mesor 结果时直接以 mesor 表为输出
            result_df <- rv$meta_p_mesor_all_results
          }
        }
        if (is.null(result_df) || nrow(result_df) == 0) {
          stop("No meta p-value results available for download.")
        }
        # 如果存在 meta_pvalue_mesor 列，将其移到最后一列
        if ("meta_pvalue_mesor" %in% colnames(result_df)) {
          cols <- colnames(result_df)
          cols <- c(setdiff(cols, "meta_pvalue_mesor"), "meta_pvalue_mesor")
          result_df <- result_df[, cols, drop = FALSE]
        }
        write.csv(result_df, file, row.names = FALSE)
      }, error = function(e) {
        stop("Failed to write CSV file: ", e$message)
      })
    }
  )
  
  
  ################----计算meta.pvalue----------
  
  meta_pvalue_res <- reactive({
    req(rv$selected_gene)  # 需要选定的基因
    
    # 检查是否满足条件：至少有>=2个方法运行完成
    supported_methods <- c("DODR", "LimoRhyde", "circacompare", 
                           "diffcircadian", "DiffcircaPipeline")
    
    n_ready <- sum(sapply(supported_methods, function(method) {
      isTRUE(rv$run_status[[method]])
    }))
    
    if (n_ready < 2) {
      return(NA)  # 少于2个方法时无法计算meta P値
    }
    
    # 计算选定基因的meta p-value
    tryCatch({
      meta <- load_meta_bundle()
      meta_p <- meta$run_meta_p(
        selected_gene = rv$selected_gene,
        input_data = uploaded_data(),
        results_list = list(
          DODR             = if (isTRUE(rv$run_status$DODR)) rv$results$DODR else NULL,
          LimoRhyde        = if (isTRUE(rv$run_status$LimoRhyde)) rv$results$LimoRhyde else NULL,
          circacompare     = if (isTRUE(rv$run_status$circacompare)) rv$results$circacompare else NULL,
          diffcircadian    = if (isTRUE(rv$run_status$diffcircadian)) rv$results$diffcircadian else NULL,
          DiffcircaPipeline = if (isTRUE(rv$run_status$DiffcircaPipeline)) rv$results$DiffcircaPipeline$full_merged else NULL
        )
      )
      return(meta_p)
    }, error = function(e) {
      showNotification(paste("Error calculating meta p-value:", e$message), 
                       type = "error", duration = 5)
      return(NA)
    })
  })
  
  # 确保各方法的单独运行结果在 tab 隐藏时也能更新
  outputOptions(output, "dodr_result", suspendWhenHidden = FALSE)
  outputOptions(output, "limorhyde_result", suspendWhenHidden = FALSE)
  outputOptions(output, "circacompare_result", suspendWhenHidden = FALSE)
  outputOptions(output, "diffcircadian_result", suspendWhenHidden = FALSE)
  outputOptions(output, "DiffcircaPipeline_result", suspendWhenHidden = FALSE)
  outputOptions(output, "compareRhythms_result", suspendWhenHidden = FALSE)
  outputOptions(output, "dryR_result", suspendWhenHidden = FALSE)
}

shinyApp(ui, server)

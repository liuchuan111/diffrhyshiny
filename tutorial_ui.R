tutorial_tab <- tabItem(
  tabName = "Tutorial",
  
  fluidRow(
    column(
      width = 10,
      offset = 1,
      
      box(
        title = tagList(icon("book-open"), "Tutorial"),
        status = "primary",
        solidHeader = TRUE,
        width = 12,
        
        div(
          style = "padding:35px; font-size:16px; line-height:2;",
          
          h2(
            "User Tutorial",
            style = "text-align:center; font-weight:bold; margin-bottom:35px; color:#2c3e50;"
          ),
          
          # Step 1
          div(
            style = "background:#f8f9fa; padding:25px; border-radius:10px; margin-bottom:30px; border-left:5px solid #3498db;",
            h3("Step 1: Data Upload", style = "color:#3498db; font-weight:600;"),
            p(
              "Upload a CSV-format data file. The first column should contain gene names, ",
              "and the remaining columns should contain expression data from different experimental conditions and time points. ",
              "Column names should follow the format ",
              tags$code("group_time_rep"),
              ", for example ",
              tags$code("control_CT4_rep1"),
              ", representing the experimental group, time point, and biological replicate, respectively."
            ),
            tags$img(
              src = "1-1.png",
              width = "85%",
              style = "
              display:block;
              margin:20px auto;
              border-radius:8px;
              border:1px solid #ddd; "
            ),
            p(style = "text-align:center; color:#666;", "Data Upload Page")
          ),
          
          # Step 2
          div(
            style = "background:#ffffff; padding:25px; border-radius:10px; margin-bottom:30px; border-left:5px solid #27ae60; box-shadow:0 2px 8px rgba(0,0,0,0.06);",
            h3("Step 2: Method Selection", style = "color:#27ae60; font-weight:600;"),
            p(
              "Users can select the corresponding algorithm in the Method Selection interface. ",
              "In addition to running each method individually, the platform provides a ",
              tags$strong("Run Selected Methods"),
              " function that allows users to run multiple algorithms sequentially with default parameters. ",
              "After selecting the desired methods in the sidebar and clicking the 'Run Selected Methods' button, the platform executes the chosen algorithms one by one, displays real-time running status, and generates a downloadable result table for each completed method. ",
              "If a single method fails during the batch run, the remaining methods will continue to execute."
            ),
            tags$img(
              src = "1-2.png",
              width = "85%",
              style = "
              display:block;
              margin:20px auto;
              border-radius:8px;
              border:1px solid #ddd; "
            ),
            p(style = "text-align:center; color:#666;", "Batch run interface for multiple methods"),
            p(
              "Taking DiffCircaPipeline as an example, after clicking 'DiffCircaPipeline', the page displays the method description area, the Analysis Settings area, and the real-time sample metadata overview panel in the lower left corner. ",
              "The method description introduces the three-stage analytical framework of the algorithm: TOJR Classification (categorizing biomarkers into four dynamic rhythm types: RhyI, RhyII, RhyBoth, or Arrhy), Fitness Test (evaluating rhythm fitness quality), and Parameter Test (quantifying specific variations in phase, amplitude, and MESOR). ",
              "In the Analysis Settings area, users can fine-tune critical parameters based on their specific statistical stringency requirements, including selecting the baseline Statistical Method (e.g., Sidak_FS/BS, VDA, or AWFisher) and setting thresholds for the TOJR Threshold (alpha) and TOJR.FDR Threshold (alpha FDR). ",
              "Users can also configure the target Parameters to Calculate and choose the preferred Classification Type from the drop-down menus. ",
              "After parameter configuration, users can click the 'Run DiffCircaPipeline Analysis' button to start the analysis."
            ),
            tags$img(
              src = "1-3.png",
              width = "85%",
              style = "
              display:block;
              margin:20px auto;
              border-radius:8px;
              border:1px solid #ddd; "
            ),
            p(style = "text-align:center; color:#666;", "DiffCircaPipeline analysis interface")
          ),
          
          # Step 3: Export Results
          div(
            style = "background:#f8f9fa; padding:25px; border-radius:10px; margin-bottom:30px; border-left:5px solid #f39c12;",
            h3("Step 3: Export Results from an Individual Method", style = "color:#f39c12; font-weight:600;"),
            p(
              "The results are displayed in the Analysis Results module. ",
              "The system presents all analysis results and provides filtering functions for each column, allowing users to screen target results according to selected thresholds. ",
              "The result table also supports downloading. ",
              "For algorithms that support differential rhythmicity classification, including DiffCircaPipeline, compareRhythms, and dryR, the platform provides classification results using tables, bar plots, and pie charts. ",
              "These visualizations include category information, the number of genes in each category, and the corresponding percentage. ",
              "Together, these formats provide both precise data and intuitive visualization for understanding the distribution of differential rhythmic patterns."
            ),
            tags$img(
              src = "1-4.png",
              width = "85%",
              style = "
              display:block;
              margin:20px auto;
              border-radius:8px;
              border:1px solid #ddd; "
            ),
            p(style = "text-align:center; color:#666;", "Results output interface")
          ),
          
          # Step 3
          div(
            style = "background:#ffffff; padding:25px; border-radius:10px; margin-bottom:30px; border-left:5px solid #8e44ad; box-shadow:0 2px 8px rgba(0,0,0,0.06);",
            
            h3(
              "Step 3: Export Results from the Summary and Integrated Decision Page",
              style = "color:#8e44ad; font-weight:600;"
            ),
            
            p(
              "After all selected algorithms complete the analysis, the platform enters the ",
              tags$strong("Summary"),
              " page for integrated result visualization and interpretation."
            ),
            
            p(
              "The ",
              tags$strong("Gene List"),
              " module displays all genes in the uploaded dataset and provides filtering and search functions, ",
              "allowing users to quickly locate target genes. "
            ),
            
            p(
              "The ",
              tags$strong("Method Run Status"),
              " module shows the execution status of each selected algorithm. ",
              "The last column displays the number of genes contained in the output results of each method, ",
              "which helps users evaluate the completeness and running status of the analysis."
            ),
            
            p(
              "The ",
              tags$strong("Gene Expression Analysis"),
              " module visualizes temporal expression patterns using both ",
              tags$strong("Line Plot"),
              " and ",
              tags$strong("Curve Plot"),
              ". ",
              "When a gene is selected from the Gene List, the corresponding expression figures are automatically generated and can be downloaded directly."
            ),
            
            tags$img(
              src = "1-5.png",
              width = "85%",
              style = "
              display:block;
              margin:20px auto;
              border-radius:8px;
              border:1px solid #ddd; "
            ),
            
            p(
              style = "text-align:center; color:#666;",
              "Summary results display interface"
            ),
            
            p(
              "For the five hypothesis-testing-based methods ",
              tags$strong("(DODR, LimoRhyde, CircaCompare, diffCircadian, and DiffCircaPipeline)"),
              ", the platform automatically summarizes the major significance results in the ",
              tags$strong("Hypothesis Test Methods"),
              " table. ",
              "These results include differential rhythmic parameters such as amplitude ",
              tags$code("p.diff_amp"),
              ", phase ",
              tags$code("p.diff_phase"),
              ", mesor ",
              tags$code("p.diff_mesor"),
              ", overall rhythmicity ",
              tags$code("p.diff_overall"),
              ", and model fitting difference ",
              tags$code("p.diff_fit"),
              "."
            ),
            
            p(
              "In contrast, the model-selection-based methods ",
              tags$strong("compareRhythms"),
              " and ",
              tags$strong("dryR"),
              " do not calculate significance p-values directly. ",
              "Instead, they classify genes into rhythmicity categories and assign corresponding model weights ",
              tags$code("weight"),
              ". ",
              "The weight ranges from 0 to 1, and values closer to 1 indicate higher confidence for assigning a gene into a specific rhythmicity category. ",
              "These results are summarized in the ",
              tags$strong("Model Selection Methods"),
              " table. ",
              "Unavailable values are displayed as ",
              tags$code("NA"),
              "."
            ),
            
            p(
              "To further improve reliability, the platform integrates significance information from multiple hypothesis-testing methods using ",
              tags$strong("Kost's Method"),
              " in the ",
              tags$strong("Meta p-value Analysis"),
              " module. ",
              "This module calculates combined p-values for all genes in the dataset and allows users to download the full meta p-value result table for downstream analysis."
            ),
            
            tags$img(
              src = "1-6.png",
              width = "85%",
              style = "
              display:block;
              margin:20px auto;
              border-radius:8px;
              border:1px solid #ddd; "
            ),
            
            p(
              style = "text-align:center; color:#666;",
              "Summary results page"
            )
          )
        )
      )
    )
  )
)

# Version screenshot URLs by content so replaced files bypass stale browser caches.
tutorial_image_url <- function(filename) {
  checksum <- tools::md5sum(file.path("www", filename))
  paste0(filename, "?v=", checksum)
}

tutorial_image <- function(filename, description) {
  url <- tutorial_image_url(filename)
  tags$a(
    href = url, target = "_blank", rel = "noopener", class = "tutorial-image-link",
    title = "Open the original image in a new tab",
    tags$img(src = url, alt = description, class = "tutorial-image", loading = "lazy")
  )
}

tutorial_tab <- tabItem(
  tabName = "Tutorial",
  
  fluidRow(
    column(
      width = 12,
      
      box(
        title = tagList(icon("book-open"), "Tutorial"),
        status = "primary",
        solidHeader = TRUE,
        width = 12,
        
        div(
          style = "padding: clamp(8px, 2vw, 25px); line-height: 1.65;",
          
          h2(
            "User Tutorial",
            style = "text-align:center; font-weight:bold; margin-bottom:35px; color:#2c3e50;"
          ),
          
          # Step 1
          div(
            style = "background:#f8f9fa; padding:25px; border-radius:10px; margin-bottom:30px; border-left:5px solid #3498db;",
            h3("Step 1. Data Upload", style = "color:#3498db; font-weight:600;"),
            p(
              "Upload a CSV-format data file. The first column should contain gene names, ",
              "and the remaining columns should contain expression data from different experimental conditions and time points. ",
              "Column names should follow the format ",
              tags$code("group_time_rep"),
              ", for example ",
              tags$code("control_CT4_rep1"),
              ", representing the experimental group, time point, and biological replicate, respectively."
            ),
            p("To reopen a saved analysis file, see Step 5. Click any tutorial image to open the original in a new tab."),
            tutorial_image("1-1.png", "Data Upload page showing the CSV upload controls"),
            p(style = "text-align:center; color:#666;", "Data Upload Page")
          ),
          
          # Step 2
          div(
            style = "background:#ffffff; padding:25px; border-radius:10px; margin-bottom:30px; border-left:5px solid #27ae60; box-shadow:0 2px 8px rgba(0,0,0,0.06);",
            h3("Step 2. Run Multiple Methods", style = "color:#27ae60; font-weight:600;"),
            h4("2.1 Select and Run Methods"),
            p(
              "Open ",
              tags$strong("Run Multiple Methods"),
              " in the sidebar, select the methods you want to run, and click ",
              tags$strong("Run Multiple Methods"),
              ". The app runs the selected methods one at a time using the current settings. ",
              "If one method fails, the remaining methods continue."
            ),
            tutorial_image("1-2.png", "Batch run interface for choosing and running methods"),
            p(style = "text-align:center; color:#666;", "Batch run interface for multiple methods"),
            h4("2.2 View Results and Download Individual CSVs"),
            p(
              "In the ",
              tags$strong("Run Status"),
              " table, click ",
              tags$strong("Download"),
              " next to each completed method to save its full results as a separate CSV file. ",
              "To visualize and compare batch results, open ",
              tags$strong("Summary"),
              " (Step 4). You can also open the corresponding page under ",
              tags$strong("Run Individual Method"),
              " to view a completed method's results without rerunning it. If a method fails, check Run Status for details."
            ),
            tutorial_image("1-3.png", "Run Status table with Download buttons for completed methods"),
            p(style = "text-align:center; color:#666;", "Download links for completed methods"),
            h4("2.3 Automatically Save a Combined Analysis File"),
            p(
              "Batch analyses can take a long time. If you leave the page open and step away, the Shiny session may time out or disconnect before you return, even if the analysis has already finished. ",
              "Results that have not been downloaded can be lost. To reduce that risk, leave ",
              tags$strong("Download automatically when the batch finishes"),
              " checked under ",
              tags$strong("Save Combined Analysis"),
              ". The app will ask your browser to download the file as soon as the batch finishes with results, so you do not have to be there to click Download."
            ),
            p(
              "The ", tags$code(".diffrhy.json"),
              " file contains the original expression data and all available results from completed methods. Unlike the individual CSV exports, it can be uploaded to reopen the analysis. ",
              "Automatic download requires the browser to still be connected when the batch finishes and to allow the download. ",
              "Check your downloads before closing the page. If the file did not download and the session is still connected, click ",
              tags$strong("Download Combined Analysis"), "."
            ),
            p(
              "To reopen the saved file, go to ", tags$strong("Data Upload → Load Saved Analysis"),
              " (Step 5). You do not need to upload the original CSV again or rerun the completed methods."
            )
          ),

          # Step 3
          div(
            style = "background:#f8f9fa; padding:25px; border-radius:10px; margin-bottom:30px; border-left:5px solid #f39c12;",
            h3("Step 3. Run Individual Method", style = "color:#f39c12; font-weight:600;"),
            h4("3.1 Configure and Run a Method"),
            p(
              "Under ",
              tags$strong("Run Individual Method"),
              ", select a method such as ",
              tags$strong("DiffCircaPipeline"),
              ". Its page describes the three analysis stages (TOJR classification, fitness testing, and parameter testing). ",
              "In ",
              tags$strong("Analysis Settings"),
              ", you can choose a statistical method (Sidak_FS/BS, VDA, or AWFisher), adjust the TOJR and TOJR.FDR thresholds, ",
              "and select the parameters to calculate and the classification type. Click ",
              tags$strong("Run DiffCircaPipeline Analysis"),
              " to start."
            ),
            tutorial_image("1-4.png", "DiffCircaPipeline analysis settings"),
            p(style = "text-align:center; color:#666;", "DiffCircaPipeline analysis interface"),
            h4("3.2 View and Download Individual Results"),
            p(
              "On the method page, use the column filters in ",
              tags$strong("Analysis Results"),
              " to explore the results. Click ",
              tags$strong("Download Results"),
              " to save the full result table as a CSV file. For DiffCircaPipeline, compareRhythms, and dryR, ",
              tags$strong("Classification Summary"),
              " shows the count and percentage of genes in each rhythmicity category as a table, pie chart, and bar plot."
            ),
            tutorial_image("1-5.png", "Individual method results with column filters and download controls"),
            p(style = "text-align:center; color:#666;", "Results output interface")
          ),
          
          # Step 4
          div(
            style = "background:#ffffff; padding:25px; border-radius:10px; margin-bottom:30px; border-left:5px solid #8e44ad; box-shadow:0 2px 8px rgba(0,0,0,0.06);",
            
            h3(
              "Step 4. Visualize and Compare Results in Summary",
              style = "color:#8e44ad; font-weight:600;"
            ),
            
            p(
              "After running methods, open ",
              tags$strong("Summary"),
              " in the sidebar to view gene expression plots and compare the latest results from each completed method."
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
              "Select a gene from the Gene List to generate its expression plots. Click ",
              tags$strong("Download Plot"),
              " on the plot tab to save it."
            ),
            
            tutorial_image("1-6.png", "Summary gene list and gene expression plots"),
            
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
              "When at least two methods provide results for a supported comparison, the app can combine their p-values using ",
              tags$strong("Kost's Method"),
              " in the ",
              tags$strong("Meta p-value Analysis"),
              " module. Click ",
              tags$strong("Calculate All Meta p-values"),
              " to run the calculation across all genes, then click ",
              tags$strong("Download Meta p-value Table"),
              " to save the full result table."
            ),
            
            tutorial_image("1-7.png", "Summary comparison tables and meta p-value analysis"),
            
            p(
              style = "text-align:center; color:#666;",
              "Summary results page"
            )
          ),
          div(
            style = "background:#f8f9fa; padding:25px; border-radius:10px; border-left:5px solid #3498db;",
            h3("Step 5. Restore a Saved Analysis", style = "color:#3498db; font-weight:600;"),
            tags$ol(
              tags$li("Open ", tags$strong("Data Upload"), " and locate the separate ",
                      tags$strong("Load Saved Analysis"), " panel."),
              tags$li("Choose the saved ", tags$code(".diffrhy.json"), " file and click ",
                      tags$strong("Load Saved Analysis"), ". This replaces the current data and results."),
              tags$li("Open ", tags$strong("Run Status"), " to download individual CSVs, the corresponding method page to view its results, or ",
                      tags$strong("Summary"), " to select a gene and redraw its plots.")
            ),
            p("Keep the saved file private if it contains sensitive expression data.")
          )
        )
      )
    )
  )
)

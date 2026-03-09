

# README

## 1.Online Usage

DiffRhyShiny has been deployed to the shinyapps.io platform at <https://omicsai.shinyapps.io/diffrhyshiny/>. Click the link to use it directly.

## 2.Local Usage

### Step 1: Install R and RStudio

Before running the application, you need to install R and RStudio.
Please visit CRAN (https://cran.r-project.org/) to install R.
Please visit https://www.rstudio.com/ to install RStudio.

### Step 2: Install Required R Packages

```
library(shiny)
library(shinydashboard)
library(DT)
library(shinycssloaders)
library(shinyWidgets)
library(fresh) 
library(plotly)

library(DODR)
library(circacompare)
library(diffCircadian)
library(dryR)
library(limorhyde)
library(limorhyde2)
library(compareRhythms)
library(DiffCircaPipeline)

library(EmpiricalBrownsMethod)
library(data.table)
library(stringr)
library(limma)
library(tidyverse)
library(dplyr)
library(tidyr)
library(nloptr)
library(ggplot2)
```

```
if (!requireNamespace("BiocManager", quietly = TRUE))
install.packages("BiocManager")
if (!require("devtools", quietly = TRUE))
    install.packages("devtools")
    
install.packages("shiny")
install.packages("shinydashboard")
install.packages("DT")
install.packages("shinycssloaders")
install.packages("shinyWidgets")
install.packages("fresh") 
install.packages("plotly")


BiocManager::install(c("SummarizedExperiment", "DESeq2", "edgeR", "limma", "rain")) # Packages needed
devtools::install_github("cran/DODR")
install.packages("circacompare")
options(timeout = 600000000) ### set this to avoid timeout error
devtools::install_github("diffCircadian/diffCircadian", build_vignettes = FALSE)
devtools::install_github("naef-lab/dryR",force = TRUE)
install.packages('limorhyde')
install.packages('limorhyde2')
#compareRhythms
devtools::install_github("cran/npsm")
options(download.file.method = "wininet")### 帮助加速下载
devtools::install_github("bharathananth/compareRhythms", build_vignettes = TRUE, dependencies = TRUE)
#remotes::install_local("D:/Downloads/compareRhythms.tar.gz", dependencies = TRUE, build_vignettes = TRUE)#如果一直不下来，手动下载
#DCP
devtools::install_github("ricardo-bion/ggradar") 
devtools::install_github("Caleb-Huo/differentialR2") 
BiocManager::install("AWFisher")
BiocManager::install("ComplexHeatmap")
devtools::install_github("DiffCircaPipeline/DiffCircaPipeline")

BiocManager::install("EmpiricalBrownsMethod")
install.packages("data.table")
install.packages("stringr")
install.packages("tidyverse")
install.packages("dplyr")
install.packages("tidyr")
install.packages("nloptr")
install.packages("ggplot2")
```

### Step 3: Download the Repository

You can obtain the source code using one of the two methods below:

* **Option A: Using Git (Recommended)**
    Open your terminal/command prompt and run:
    ```bash
    git clone [https://github.com/liuchuan111/diffrhyshiny](https://github.com/liuchuan111/diffrhyshiny)
    ```
    *This method keeps the folder name as `diffrhyshiny` and allows for easy updates via `git pull`.*

* **Option B: Manual Download**
    Download the ZIP file from GitHub and extract it. Note that the folder may be named `diffrhyshiny-main` by default.

### Step 4: Launch the App

Navigate to the project folder and use one of these methods to start the app:

* **Method 1: RStudio UI (Easiest)**
    1. Open the `diffrhyshiny` folder.
    2. Click on the `app.R` file to open it.
    3. Click the **"Run App"** button at the top right of the editor window.

* **Method 2: R Console**
    Run the following command in your R console (replace with your actual local path):
    ```r
    # Example:
    shiny::runApp('path/to/diffrhyshiny') 
    ```


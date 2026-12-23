

# README

## 1.Online Usage

DiffRhyShiny has been deployed to the shinyapps.io platform at <https://omicsai.shinyapps.io/diffrhyshiny/>. Click the link to use it directly.

> **Note:** The online version is best suited for datasets with up to a few hundred genes due to the computational resource limits of the free shinyapps.io hosting plan. For larger datasets, please deploy the app locally (see [2. Local Usage](#2local-usage)) or run it via Docker (see [3. Docker Usage](#3docker-usage)).

### Saving and reopening a combined analysis

**Run Multiple Methods** automatically requests a browser download when the batch finishes or stops with completed results. The `.diffrhy.json` file contains the expression data, period, completed method tables and classifications, and any combined p-values already calculated. Use **Download Combined Analysis** at any time after results appear to save the current state, including if the automatic download is blocked. Confirm the file is downloaded before leaving the session; results that were never downloaded may be lost on disconnect.

To reopen the file, go to **Data Upload → Load Saved Analysis**, choose the `.diffrhy.json` file (up to 50 MB) and click **Load Saved Analysis**. This replaces the current data and results. It restores the method tables and lets you redraw plots in **Summary** without re-uploading the original CSV or rerunning methods. Individual CSV exports are still available from **Run Status**. Keep the combined file private if it includes sensitive expression data.

## 2.Local Usage

### Step 1: Install R and RStudio

Before running the application, you need to install R and RStudio.
Please visit CRAN (https://cran.r-project.org/) to install R.
Please visit https://www.rstudio.com/ to install RStudio.

### Step 2: Install Required R Packages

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
install.packages(c("jsonlite", "later"))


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
options(download.file.method = "wininet")  # Helps speed up downloads
devtools::install_github("bharathananth/compareRhythms", build_vignettes = TRUE, dependencies = TRUE)
#remotes::install_local("D:/Downloads/compareRhythms.tar.gz", dependencies = TRUE, build_vignettes = TRUE) # If the download keeps failing, download it manually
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
install.packages("foreach")
install.packages("magrittr")
install.packages("nloptr")
install.packages("ggplot2")
```

The app loads interface packages at startup. It loads each analysis method and its installed packages on first use in the current R process. The first run of a method may take longer than subsequent runs. **Run Multiple Methods** runs the selected methods sequentially and uses the same on-demand loading as the individual method buttons.

### Step 3: Download the Repository

You can obtain the source code using one of the two methods below:

* **Option A: Using Git (Recommended)**
    Open your terminal/command prompt and run:
    ```bash
    git clone https://github.com/liuchuan111/diffrhyshiny
    ```
  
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

## 3.Docker Usage

A pre-built Docker image is provided as a compressed archive (`diffrhyshiny_v1.0.0.tar.gz`) attached to the [GitHub Releases](https://github.com/liuchuan111/diffrhyshiny/releases) page of this repository. Using Docker avoids the need to manually install R and all the required packages.

### Step 1: Install Docker

Please visit <https://docs.docker.com/get-docker/> to install Docker on your system.

### Step 2: Download the Image Archive

Download `diffrhyshiny_v1.0.0.tar.gz` from the [Releases](https://github.com/liuchuan111/diffrhyshiny/releases) page.

### Step 3: Load the Image

```bash
docker load < diffrhyshiny_v1.0.0.tar.gz
```

After loading, verify the image is available:

```bash
docker images diffrhyshiny
```

### Step 4: Run the Container

```bash
docker run -d --name diffrhyshiny -p 3838:3838 diffrhyshiny:v1.0.0
```

* `-p 3838:3838` maps the container's port to your local machine. Change the first number (e.g. `-p 8989:3838`) if port `3838` is already in use.
* `-d` runs the container in the background.

### Step 5: Open the App

Open your browser and navigate to:

```
http://localhost:3838
```

(or the port you specified in Step 4).

If you deployed the container on a remote server, replace `localhost` with the server's IP address, e.g. `http://<server-ip>:3838` (make sure the corresponding port is open in the server's firewall/security group).

### Stopping the Container

```bash
docker stop diffrhyshiny
```




# README

## 1.在线使用

DiffRhyShiny已被部署到shinyapps.io平台，网址为 <https://omicsai-shiny.shinyapps.io/shinydiffrhy/> ，点击直接使用。

## 2.本地使用

### 步骤1：安装R和RStudio

在运行应用之前，你需要先安装R和RStudio。
请查看CRAN（https://cran.r-project.org/）安装R。
请查看 https://www.rstudio.com/ 安装RStudio。

### 步骤2：安装 R Shiny 包及 ShinyDiffRhy 所需的其他包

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

### 步骤3：下载ShinyDiffRhy文件夹到本地电脑目录

### 步骤4：启动

```
shiny::runApp('E:/ShinyDiffRhy')
或
打开ShinyDiffRhy/app.R文件，运行Run App按钮
```


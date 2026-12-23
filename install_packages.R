# Docker build-time script: install all R packages needed by DiffRhyShiny
# This runs ONCE during image build; end users never need to install packages manually.

options(
  repos = c(CRAN = "https://mirrors.westlake.edu.cn/CRAN/"),
  BioC_mirror = "https://mirrors.westlake.edu.cn/bioconductor",
  download.file.method = "libcurl",
  timeout = 1e6,
  Ncpus = max(1L, parallel::detectCores() - 1L)
)

# Only install CRAN packages that are not already present (rocker images ship many of them)
install_if_missing <- function(pkgs, ...) {
  missing <- pkgs[!sapply(pkgs, requireNamespace, quietly = TRUE)]
  if (length(missing)) {
    install.packages(missing, ...)
  }
}

# Retry wrapper: Bioconductor/GitHub downloads occasionally fail midway on flaky
# networks; retry a few times with a short backoff before giving up.
with_retry <- function(expr, tries = 3, wait_seconds = 15) {
  for (attempt in seq_len(tries)) {
    result <- tryCatch(list(ok = TRUE, value = eval.parent(substitute(expr))),
                        error = function(e) list(ok = FALSE, error = e))
    if (isTRUE(result$ok)) {
      return(result$value)
    }
    if (attempt < tries) {
      message(sprintf("Attempt %d failed (%s); retrying in %ds...",
                       attempt, conditionMessage(result$error), wait_seconds))
      Sys.sleep(wait_seconds)
    } else {
      stop(result$error)
    }
  }
}

# 1) Base tooling
install_if_missing(c("BiocManager", "remotes"))

# 2) Bioconductor packages (required by methods or their dependencies)
bioc_pkgs <- c(
  "SummarizedExperiment",
  "DESeq2",
  "edgeR",
  "limma",
  "rain",
  "AWFisher",
  "ComplexHeatmap",
  "EmpiricalBrownsMethod"
)
install_bioc_until_success <- function(pkgs, max_rounds = 5) {
  for (round in seq_len(max_rounds)) {
    missing <- pkgs[!sapply(pkgs, requireNamespace, quietly = TRUE)]
    if (!length(missing)) return(invisible(TRUE))
    message(sprintf("Bioc round %d: installing %s", round, paste(missing, collapse = ", ")))
    tryCatch(
      BiocManager::install(missing, ask = FALSE, update = FALSE),
      error = function(e) message("BiocManager::install reported: ", conditionMessage(e))
    )
    Sys.sleep(5)
  }
  still_missing <- pkgs[!sapply(pkgs, requireNamespace, quietly = TRUE)]
  if (length(still_missing)) {
    stop("Failed to install Bioconductor packages after retries: ",
         paste(still_missing, collapse = ", "))
  }
}
install_bioc_until_success(bioc_pkgs)

# 3) CRAN packages used directly by the app
cran_pkgs <- c(
  "shiny",
  "shinydashboard",
  "DT",
  "shinycssloaders",
  "shinyWidgets",
  "fresh",
  "plotly",
  "circacompare",
  "limorhyde",
  "limorhyde2",
  "data.table",
  "stringr",
  "tidyverse",
  "dplyr",
  "tidyr",
  "foreach",
  "magrittr",
  "nloptr",
  "ggplot2",
  "jsonlite",
  "later"
)
install_if_missing(cran_pkgs)

# 4) GitHub packages, installed in dependency order
#    (ggradar / differentialR2 must precede DiffCircaPipeline; npsm precedes compareRhythms)
gh_pkgs <- c(
  "cran/DODR",
  "diffCircadian/diffCircadian",
  "naef-lab/dryR",
  "cran/npsm",
  "bharathananth/compareRhythms",
  "ricardo-bion/ggradar",
  "Caleb-Huo/differentialR2",
  "DiffCircaPipeline/DiffCircaPipeline"
)

for (pkg in gh_pkgs) {
  with_retry(remotes::install_github(
    pkg,
    build_vignettes = FALSE,
    upgrade = "never"
  ))
}

# 5) Smoke test: ensure the main packages can be loaded
cat("\n==== Package load check ====\n")
check <- sapply(
  c("shiny", "shinydashboard", "DiffCircaPipeline", "compareRhythms",
    "dryR", "limorhyde2", "diffCircadian", "DODR", "circacompare"),
  requireNamespace,
  quietly = TRUE
)
print(check)
if (!all(check)) {
  stop("Some required packages failed to install/load")
}

# Batch-running and lazy-loading helpers.
# Method packages and wrappers are loaded only when their entry point is used.

method_loader_state <- new.env(parent = emptyenv())
method_script_dir <- normalizePath("methods", mustWork = TRUE)

batch_method_labels <- c(dryR = "dryR", compareRhythms = "compareRhythms",
                         DiffcircaPipeline = "DiffCircaPipeline", diffcircadian = "diffCircadian",
                         LimoRhyde = "LimoRhyde", DODR = "DODR", circacompare = "CircaCompare")

batch_method_status <- function(method, batch, has_result) {
  status <- batch[[method]]$status
  if (identical(status, "failed")) {
    return(if (has_result) "Failed (previous result available)" else "Failed")
  }
  if (identical(status, "running")) return("Running")
  if (identical(status, "queued")) return("Queued")
  if (identical(status, "skipped")) {
    return(if (has_result) "Skipped (previous result available)" else "Skipped")
  }
  if (has_result) "✓ Completed" else "✗ Not run"
}

batch_outcome_summary <- function(batch) {
  if (!length(batch)) return("")
  states <- vapply(batch, function(entry) entry$status, character(1))
  text <- sprintf("%d of %d selected methods succeeded.", sum(states == "completed"), length(states))
  for (status in c("failed", "skipped", "running", "queued")) {
    methods <- batch_method_labels[names(states)[states == status]]
    if (length(methods)) {
      text <- paste0(text, " ", tools::toTitleCase(status), ": ", paste(methods, collapse = ", "), ".")
    }
  }
  text
}

method_loader_specs <- list(
  DODR = list(
    packages = "DODR",
    script = "dodr.R",
    function_name = "run_dodr"
  ),
  LimoRhyde = list(
    packages = c("data.table", "limma", "limorhyde", "limorhyde2", "dplyr", "tidyr",
                 "foreach", "magrittr", "stringr"),
    script = "limorhyde.R",
    function_name = "run_limorhyde"
  ),
  circacompare = list(
    packages = c("circacompare", "stringr"),
    script = "circacompare.R",
    function_name = "run_circacompare"
  ),
  diffcircadian = list(
    packages = "diffCircadian",
    attach = "nloptr",
    script = "diffcircadian.R",
    function_name = "run_diffcircadian"
  ),
  DiffcircaPipeline = list(
    packages = "DiffCircaPipeline",
    script = "DiffcircaPipeline.R",
    function_name = "run_DiffcircaPipeline"
  ),
  compareRhythms = list(
    packages = c("compareRhythms", "stringr"),
    script = "compareRhythms.R",
    function_name = "run_compareRhythms"
  ),
  dryR = list(
    packages = c("dryR", "stringr"),
    attach = "dryR",
    script = "dryR.R",
    function_name = "run_dryR"
  )
)

load_bundle <- function(key, packages, scripts, functions, attach = NULL) {
  cached <- method_loader_state[[key]]
  if (!is.null(cached)) return(cached)

  for (package in packages) {
    tryCatch(loadNamespace(package), error = function(err) {
      stop("Cannot load ", key, " (", package, "): ", conditionMessage(err), call. = FALSE)
    })
  }

  # These upstream packages look up some dependencies on the search path.
  # Attaching dryR also attaches its declared Depends (including foreach and DESeq2).
  for (package in attach) {
    tryCatch(suppressPackageStartupMessages(library(package, character.only = TRUE)),
             error = function(err) {
               stop("Cannot attach ", key, " dependency ", package, ": ",
                    conditionMessage(err), call. = FALSE)
             })
  }

  # Base and standard R packages are available without relying on method attachments.
  bundle <- new.env(parent = as.environment("package:stats"))
  for (script in scripts) {
    tryCatch(sys.source(file.path(method_script_dir, script), envir = bundle),
             error = function(err) {
               stop("Cannot load ", key, " (", script, "): ", conditionMessage(err), call. = FALSE)
             })
  }
  for (name in functions) {
    if (!exists(name, envir = bundle, mode = "function", inherits = FALSE)) {
      stop("Cannot load ", key, ": wrapper ", name, " was not defined.", call. = FALSE)
    }
  }

  method_loader_state[[key]] <- bundle
  bundle
}

load_method_bundle <- function(method) {
  spec <- method_loader_specs[[method]]
  if (is.null(spec)) stop("Unknown method requested: ", method, call. = FALSE)
  bundle <- load_bundle(method, spec$packages, spec$script, spec$function_name, spec$attach)
  bundle[[spec$function_name]]
}

load_plot_bundle <- function(plot_type) {
  spec <- switch(
    plot_type,
    line = list(
      packages = c("ggplot2", "dplyr", "magrittr", "stringr"),
      script = "plot_line.R",
      function_name = "run_plotline"
    ),
    curve = list(
      packages = c("ggplot2", "dplyr", "magrittr", "stringr", "circacompare"),
      script = "plot_curve.R",
      function_name = "run_curve"
    ),
    stop("Unknown plot requested: ", plot_type, call. = FALSE)
  )
  bundle <- load_bundle(paste(plot_type, "plot"), spec$packages, spec$script, spec$function_name)
  bundle[[spec$function_name]]
}

load_meta_bundle <- function() {
  load_bundle("combined p-values", "EmpiricalBrownsMethod",
              c("meta_pvalue.R", "meta_pvalue_mesor.R"),
              c("run_meta_p", "run_meta_p_all", "run_meta_p_mesor", "run_meta_p_mesor_all"))
}

# 分类结构转换辅助函数（compareRhythms / DiffcircaPipeline / dryR 通用）
transform_category <- function(result) {
  if (!is.null(result$category)) {
    category_data <- as.data.frame(t(result$category))
    colnames(category_data) <- c("Count")
    category_data$Category <- rownames(category_data)
    category_data <- category_data[, c("Category", "Count")]
    category_data <- category_data[order(category_data$Count, decreasing = TRUE), ]
    rownames(category_data) <- NULL
    total_genes <- sum(category_data$Count)
    category_data$Percentage <- round(category_data$Count / total_genes * 100, 2)
    result$category_transformed <- category_data
  }
  result
}

# 使用当前设置运行方法，将结果写入汇总和对应的单方法页面
run_single_method <- function(method, data, rv, input, individual = FALSE, on_result = NULL) {
  run_method <- load_method_bundle(method)
  if (method == "DODR") {
    res <- run_method(input_data = data, period = input$Period, method = input$dodr_method)
    rv$results$DODR <- res
    rv$run_status$DODR <- TRUE
  } else if (method == "LimoRhyde") {
    res <- run_method(input_data = data, period = input$Period, nKnots = input$nKnots)
    rv$results$LimoRhyde <- res
    rv$run_status$LimoRhyde <- TRUE
  } else if (method == "circacompare") {
    res <- run_method(input_data = data, period = input$Period)
    rv$results$circacompare <- res
    rv$run_status$circacompare <- TRUE
  } else if (method == "diffcircadian") {
    res <- run_method(input_data = data, period = input$Period,
                             method = input$diffcircadian_method, type = input$type)
    rv$results$diffcircadian <- res
    rv$run_status$diffcircadian <- TRUE
  } else if (method == "DiffcircaPipeline") {
    res <- run_method(input_data = data, method = input$DiffcircaPipeline_method,
                                 period = input$Period, alpha = input$alpha,
                                 alpha.FDR = input$alpha.FDR, Par = input$Par, TOJR = input$TOJR)
    res <- transform_category(res)
    rv$results$DiffcircaPipeline <- res
    rv$run_status$DiffcircaPipeline <- TRUE
  } else if (method == "compareRhythms") {
    res <- run_method(input_data = data, period = input$Period,
                              method = input$compareRhythms_method, rhythm_fdr = input$rhythm_fdr,
                              compare_fdr = input$compare_fdr, criterion = input$criterion,
                              schwarz_wt_cutoff = input$schwarz_wt_cutoff, just_classify = input$just_classify,
                              outliers = input$outliers, longitudinal = input$longitudinal,
                              just_rhythms = input$just_rhythms)
    res <- transform_category(res)
    rv$results$compareRhythms <- res
    rv$run_status$compareRhythms <- TRUE
  } else if (method == "dryR") {
    res <- run_method(input_data = data, period = input$Period, data_type = input$data_type)
    if (!is.null(res$results) && !"gene_id" %in% colnames(res$results)) {
      if (!is.null(rownames(res$results))) {
        res$results <- cbind(gene_id = rownames(res$results), res$results)
        rownames(res$results) <- NULL
      }
    }
    res <- transform_category(res)
    rv$results$dryR <- res
    rv$run_status$dryR <- TRUE
  }
  if (individual) {
    rv$individual_results[[method]] <- rv$results[[method]]
  }
  if (is.function(on_result)) on_result(method, rv$results[[method]])
  invisible(NULL)
}

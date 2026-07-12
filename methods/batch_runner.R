# 批量运行/一键运行管理脚本
# 集中管理 run_single_method 和 transform_category，不修改 methods/ 下各方法脚本。

# 以下函数在 app.R 中通过 source(methods/xxx.R) 预先加载到全局环境；
# 这里用 globalVariables 声明，避免静态 linter 误报 "no visible global function definition"。
utils::globalVariables(c("run_dodr", "run_limorhyde", "run_circacompare", "run_diffcircadian",
                         "run_DiffcircaPipeline", "run_compareRhythms", "run_dryR"))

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

# 运行单个方法（使用各方法当前的默认参数），并将结果写入 rv
run_single_method <- function(method, data, rv, input) {
  if (method == "DODR") {
    res <- run_dodr(input_data = data, period = input$Period, method = input$dodr_method)
    rv$results$DODR <- res
    rv$run_status$DODR <- TRUE
  } else if (method == "LimoRhyde") {
    res <- run_limorhyde(input_data = data, period = input$Period, nKnots = input$nKnots)
    rv$results$LimoRhyde <- res
    rv$run_status$LimoRhyde <- TRUE
  } else if (method == "circacompare") {
    res <- run_circacompare(input_data = data, period = input$Period)
    rv$results$circacompare <- res
    rv$run_status$circacompare <- TRUE
  } else if (method == "diffcircadian") {
    res <- run_diffcircadian(input_data = data, period = input$Period,
                             method = input$diffcircadian_method, type = input$type)
    rv$results$diffcircadian <- res
    rv$run_status$diffcircadian <- TRUE
  } else if (method == "DiffcircaPipeline") {
    res <- run_DiffcircaPipeline(input_data = data, method = input$DiffcircaPipeline_method,
                                 period = input$Period, alpha = input$alpha,
                                 alpha.FDR = input$alpha.FDR, Par = input$Par, TOJR = input$TOJR)
    res <- transform_category(res)
    rv$results$DiffcircaPipeline <- res
    rv$run_status$DiffcircaPipeline <- TRUE
  } else if (method == "compareRhythms") {
    res <- run_compareRhythms(input_data = data, period = input$Period,
                              method = input$compareRhythms_method, rhythm_fdr = input$rhythm_fdr,
                              compare_fdr = input$compare_fdr, criterion = input$criterion,
                              schwarz_wt_cutoff = input$schwarz_wt_cutoff, just_classify = input$just_classify,
                              outliers = input$outliers, longitudinal = input$longitudinal,
                              just_rhythms = input$just_rhythms)
    res <- transform_category(res)
    rv$results$compareRhythms <- res
    rv$run_status$compareRhythms <- TRUE
  } else if (method == "dryR") {
    res <- run_dryR(input_data = data, period = input$Period, data_type = input$data_type)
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
  invisible(NULL)
}

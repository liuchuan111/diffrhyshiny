# methods/dodr.R



library(DODR)
run_dodr <- function(input_data, period, method) {
  
  # input_data <- read.csv("/home/liulu/paper/diffrhyshiny/data/example.csv", header = TRUE, row.names = 1)
  # period = 24
  # method = "robust"
  
  #----------1.数据读取进来，整理成DODR需要的格式----------
  if (!is.null(input_data[[1]])) {
    rownames(input_data) <- input_data[[1]]
    input_data <- input_data[, -1, drop = FALSE]
  }
  geneid <- rownames(input_data)
  col_groups <- sub("_.*", "", colnames(input_data))
  groups_order <- unique(col_groups)
  
  if (length(groups_order) != 2) {
    stop("Currently only two groups are supported. Please check the column name format!")
  }
  
  # ---------2.定义提取函数：返回按时间排序的表达矩阵和时间向量---------
  extract_group_data <- function(group_name, data) {
    # 找出该组的列索引
    idx <- grep(paste0("^", group_name, "_[A-Za-z0-9]+[0-9]+(_[0-9]+|_rep[0-9]+)?$"), colnames(data))
    if(length(idx) == 0) stop(paste0("No columns found for group ", group_name))
    # 提取时间（两个下划线之间的部分）
    time_str <- gsub(paste0("^", group_name, "_(.*)_.*$"), "\\1", colnames(data)[idx])
    times <- as.numeric(gsub(".*?([0-9]+).*", "\\1", time_str))
    order_idx <- order(times)
    idx_sorted <- idx[order_idx]
    
    list(
      expr = data[, idx_sorted, drop = FALSE],
      time = times[order_idx]
    )
  }
  
  # 分别提取两组矩阵
  group1_data <- extract_group_data(groups_order[1], input_data)
  group2_data <- extract_group_data(groups_order[2], input_data)
  
  group1_expr <- t(data.frame(group1_data$expr))
  group2_expr <- t(data.frame(group2_data$expr))
  times1 <- group1_data$time
  times2 <- group2_data$time
  ##----------3.计算----------
  dodr_result <- withCallingHandlers(
    dodr(group1_expr, group2_expr, times1, times2, period = period, method = method),
    warning = function(w) {
      if (grepl("Convergence status not zero", conditionMessage(w), fixed = TRUE) ||
          grepl("rfit: Convergence status not zero", conditionMessage(w), fixed = TRUE)) {
        invokeRestart("muffleWarning")
      }
    }
  )
  dodr_pvalue <- dodr_result[["p.value.table"]]
  rownames(dodr_pvalue) <- geneid
  
  pvalues <- dodr_pvalue$meta.p.val
  BH.Q <- p.adjust(pvalues, method = "BH")
  dodr_pvalue$meta.p.val.BH <- BH.Q
  
  #行名改为第一列
  dodr_pvalue <- data.frame(
    gene_id = rownames(dodr_pvalue),  # 将行名作为 gene_id 列
    dodr_pvalue,                      # 包含原始数据
    row.names = NULL,           # 删除行名
    stringsAsFactors = FALSE,
    check.names = FALSE         # 保持列名不变
  )
  
  return(dodr_pvalue)
}

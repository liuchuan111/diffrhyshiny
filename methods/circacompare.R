# shiny/circacompare.R
library(circacompare)

run_circacompare <- function(input_data, period) {
  
  # input_data <- read.csv("/home/liulu/paper/diffrhyshiny/data/example.csv", header = TRUE)
  # 
  # -------- 1.数据读取进来，整理成circacompare需要的格式 --------
  # 确保 geneid 在行名
  if (!is.null(input_data[[1]])) {
    rownames(input_data) <- input_data[[1]]
    input_data <- input_data[, -1, drop = FALSE]
  }
  col_names <- colnames(input_data)
  col_groups <- sub("_.*", "", colnames(input_data))
  groups_order <- unique(col_groups)
  if (length(groups_order) != 2) {
    stop("目前仅支持两个分组，请检查列名格式 (WT_CT4, KD_CT4 ...)")
  }
  
  #--------------构造metadata(exp_design)---------------
  exp_design <- str_split(colnames(input_data), "_", simplify = TRUE)     # 按照 _分割名字，读取信息
  exp_design <- as.data.frame(exp_design, stringsAsFactors=TRUE) #转化成数据框
  if (ncol(exp_design) == 3) {
    colnames(exp_design) <- c("group", "time", "rep")
  } else if (ncol(exp_design) == 2) {
    colnames(exp_design) <- c("group", "time")
    exp_design$rep <- 1
  } else {
    stop("列名格式无法识别，请使用 group_time 或 group_time_rep 格式。")
  }
  exp_design$time <- as.numeric(gsub("[^0-9]", "", exp_design$time)) #time列只保留数字
  exp_design$group <- factor(exp_design$group, levels = groups_order) 
  exp_design$rep <- NULL  #删除rep列
  
  t_data <- t(input_data)
  cc_data <- cbind(exp_design,t_data)
  
  #---------------------2.计算-------------------
  # 用 lapply 逐个计算，并返回 summary$value
  cc_results <- setNames(lapply(names(cc_data), function(col_name) {
    if (col_name != 'time'&& col_name != 'group') {
      cc_result <- circacompare::circacompare(x = cc_data, col_time = 'time', col_group = "group",
                                              col_outcome = col_name,
                                              alpha_threshold = 1,
                                              period = 24)
      return(cc_result)  # 确保返回结果
    } else {
      NULL
    }
  }), names(cc_data))
  # 整理数据格式
  cc_results <- lapply(cc_results, function(x) x[["summary"]]) #只取summary
  cc_results_filtered <- Filter(function(x) !is.null(x$value), cc_results)
  value_list <- lapply(cc_results_filtered, function(x) x$value)#只取summary[[value]]
  ccout <- do.call(rbind, value_list)
  value_name <- unlist(lapply(cc_results_filtered[1], function(x) x[1]))#取出list第一个元素的第一个元素，并变成向量
  colnames(ccout) <- value_name
  ccout <- as.data.frame(ccout)
  
  #整理成统一列名，并删除 period 列
  colnames(ccout) <- c(
    paste0("rhy_p.value(", groups_order[1], ")"), paste0("rhy_p.value(", groups_order[2], ")"),
    paste0("mesor(", groups_order[1], ")"), paste0("mesor(", groups_order[2], ")"),
    "diff_mesor", "p.value_diff_mesor",
    paste0("amp(", groups_order[1], ")"), paste0("amp(", groups_order[2], ")"),
    "diff_amp", "p.value_diff_amp",
    paste0("phase(", groups_order[1], ")"), paste0("phase(", groups_order[2], ")"),
    "diff_phase", "p.value_diff_phase",
    "period"
  )
  ccout$period <- NULL
  #行名改为第一列
  ccout <- data.frame(
    gene_id = rownames(ccout),  # 将行名作为 gene_id 列
    ccout,                      # 包含原始数据
    row.names = NULL,           # 删除行名
    stringsAsFactors = FALSE,
    check.names = FALSE         # 保持列名不变
  )
  
  return(ccout)
}


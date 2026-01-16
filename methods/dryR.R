
#shiny/dryR.R

library(dryR)
library(stringr)

# setwd("/home/liulu/paper/shiny/7methods_app/")
# input_data <- read.csv("~/paper/01evalue_code/01find_fliter_pipeline/01pipeline_data.csv", header = TRUE)
# input_data <- input_data[1:500, ]
# data_type = "normal"
# period = 24

run_dryR <- function(input_data, period, data_type) {
  # -------- 1.数据读取进来，整理成dryR需要的格式 --------
  if (!is.null(input_data[[1]])) {
    rownames(input_data) <- input_data[[1]]
    input_data <- input_data[, -1, drop = FALSE]
  }
  #提取第一个_前面的内容，就是组名
  col_groups <- sub("_.*", "", colnames(input_data))
  groups_order <- unique(col_groups)
  
  if (length(groups_order) == 1) {
    stop("At least two groups are required to detect differences between experimental conditions.")
  }
  
  #提取两组时间排序的表达矩阵、两组时间向量、两组分组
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
  
  group <- exp_design$group
  time <- exp_design$time
  
  # ==================== 根据数据类型选择函数 ====================
  #  data_type 来指定数据类型： "count" 或 "normal"
  if (data_type == "count") {
    # Count data 使用 dryseq()
    result <- dryseq(input_data, group, time, period = period)
    result <- result[["parameters"]]
  } else if (data_type == "normal") {
    # normal-distribution 使用 drylm()
    result <- drylm(input_data, group, time, period = period)
    result <- result[["parameters"]]
  } else {
    stop("Please check whether the data is 'count' or 'normal'.")
  }
  
  #===========统一列名================
  rename_rhythm_cols <- function(df, groups_order){
    # 删除 a_ b_ relamp_ 开头的列
    df <- df[, !grepl("^(a_|b_|relamp_)", colnames(df)), drop = FALSE]
    cols <- colnames(df)
    # mesor
    for(g in groups_order){
      cols <- gsub(paste0("^mean_", g, "$"), paste0("mesor(", g, ")"), cols)
    }
    # amp
    for(g in groups_order){
      cols <- gsub(paste0("^amp_", g, "$"), paste0("amp(", g, ")"), cols)
    }
    # phase
    for(g in groups_order){
      cols <- gsub(paste0("^phase_", g, "$"), paste0("phase(", g, ")"), cols)
    }
    colnames(df) <- cols
    return(df)
  }
  result_fixed <- rename_rhythm_cols(result, groups_order)
  
  #分类结果
  category <- as.data.frame(as.list(table(result_fixed$chosen_model)))
  if(ncol(category) == 5) { #修改分类名
    colnames(category) <- c("Arrhy", "RhyI", "RhyII", "Same", "Change")
  } 
  category_new = category
  #返回两个表格结果
  return(list(
    results = result_fixed,
    category = category_new
  ))
}

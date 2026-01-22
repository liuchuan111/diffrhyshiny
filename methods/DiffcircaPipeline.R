
################
#shiny/DiffcircaPipeline.R
################
library(DiffCircaPipeline)
library(dplyr)


# setwd("/home/liulu/paper/shiny/7methods_app/")
# input_data <- read.csv("~/paper/01evalue_code/01find_fliter_pipeline/01pipeline_data.csv", header = TRUE)
# input_data <- input_data[1:500, ]
# 
# #DCP_Rhythmicity的参数
# method = "Sidak_FS"
# alpha = 0.05
# alpha.FDR = 0.05
# Par = c("A")
# period = 24
# TOJR = "DCP_result$rhythm.joint$TOJR"

run_DiffcircaPipeline <- function(input_data, period, method, alpha, alpha.FDR, Par, TOJR) {
#--------输入数据初步检查---------------------
if (!is.null(input_data[[1]])) {
  rownames(input_data) <- input_data[[1]]
  input_data <- input_data[, -1, drop = FALSE]
}
# 提取列名
col_names <- colnames(input_data)
col_groups <- sub("_.*", "", colnames(input_data))
groups_order <- unique(col_groups)
if (length(groups_order) != 2) {
  stop("目前仅支持两个分组，请检查列名格式 (WT_CT4, KD_CT4 ...)")
}

# -------定义提取函数：返回按时间排序的表达矩阵和时间向量---------
extract_group_data <- function(group_name, data) {
  # 找出该组的列索引（允许 CT/ZT/任意字母数字 + 可选 _rep）
  idx <- grep(paste0("^", group_name, "_[A-Za-z0-9]+[0-9]+(_[0-9]+|_rep[0-9]+)?$"), colnames(data))
  # 提取时间
  times <- as.numeric(gsub(paste0("^", group_name, "_[A-Za-z]*([0-9]+).*$"), "\\1", colnames(data)[idx]))
  # 提取重复
  reps <- gsub(".*_rep([0-9]+)$", "\\1", colnames(data)[idx])
  reps[!grepl("_rep[0-9]+$", colnames(data)[idx])] <- 1  # 若无 _rep 则设为 1
  
  # 返回结果（保持原始列顺序，不排序）
  list(
    expr = data[, idx, drop = FALSE],
    time = times,
    rep = reps,
    colnames = colnames(data)[idx]
  )
}

# 分别提取两组矩阵
group1_data <- extract_group_data(groups_order[1], input_data)
group2_data <- extract_group_data(groups_order[2], input_data)

# 拆出表达矩阵和时间向量
group1_expr <- group1_data$expr
group2_expr <- group2_data$expr
time1 <- group1_data$time
time2 <- group2_data$time

#--------构造输入数据-------------
DCP_group1 = list(data = as.data.frame(group1_expr), 
                  time = time1, 
                  gname = rownames(group1_expr))
DCP_group2 = list(data = as.data.frame(group2_expr), 
                  time = time2, 
                  gname = rownames(group2_expr))

DCP_result = DCP_Rhythmicity(DCP_group1, DCP_group2,
                             method = method,
                             period = period,
                             alpha = alpha,
                             alpha.FDR = alpha.FDR)

#选择TOJR还是TOJR.FDR的结果进行接下来的分析
if (TOJR == "DCP_result$rhythm.joint$TOJR") {
  TOJR_vec <- DCP_result$rhythm.joint$TOJR
} else if (TOJR == "DCP_result$rhythm.joint$TOJR.FDR") {
  TOJR_vec <- DCP_result$rhythm.joint$TOJR.FDR
}

#对RhyI、RhyII、Roth计算拟合度
DCP_fit= DCP_DiffR2(DCP_result,TOJR = TOJR_vec)
#对Both计算参数
DCP_parameter = DCP_DiffPar(DCP_result,Par = Par, TOJR = TOJR_vec)


#--------------结果合并--------------
# 单组p值、分类结果
TOJR_df <- DCP_result[["rhythm.joint"]]
TOJR_df <- TOJR_df[, !colnames(TOJR_df) %in% c("action1", "action2")] #删除"action1"  "action2"列
# 先和拟合度表合并
fit_merged <- merge(TOJR_df, DCP_fit, by = "gname", all.x = TRUE)
# 再和参数表合并
full_merged <- merge(fit_merged, DCP_parameter, by = "gname", all.x = TRUE)
full_merged <- full_merged[, !colnames(full_merged) %in% c("post.hoc.A.By.p","post.hoc.peak.By.p","post.hoc.M.By.p", "post.hoc.A.By.q", "post.hoc.peak.By.q","post.hoc.M.By.q")] 

#--------统一列名----------
full_merged <- full_merged[, colnames(full_merged) != "P"] #删除P列

rename_map <- list(
  gname = "gene_id",
  pG1 = paste0("rhy_p.value(", groups_order[1], ")"),
  pG2 = paste0("rhy_p.value(", groups_order[2], ")"),
  TOJR = "TOJR",
  "TOJR.FDR" = "TOJR.FDR",
  "R2.1" = paste0("R2(", groups_order[1], ")"),
  "R2.2" = paste0("R2(", groups_order[2], ")"),
  "delta.R2" = "diff_R2",
  "p.R2" = "p.value_diff_R2",
  "q.R2" = "q.value_diff_R2",
  "p.overall" = "p.value_diff_all_parameter",
  "q.overall" = "q.value_diff_all_parameter",
  "A1" = paste0("amp(", groups_order[1], ")"),
  "A2" = paste0("amp(", groups_order[2], ")"),
  "delta.A" = "diff_amp",
  "p.delta.A" = "p.value_diff_amp",
  "q.delta.A" = "q.value_diff_amp",
  "peak1" = paste0("phase(", groups_order[1], ")"),
  "peak2" = paste0("phase(", groups_order[2], ")"),
  "delta.peak" = "diff_phase",
  "p.delta.peak" = "p.value_diff_phase",
  "q.delta.peak" = "q.value_diff_phase",
  "M1" = paste0("mesor(", groups_order[1], ")"),
  "M2" = paste0("mesor(", groups_order[2], ")"),
  "delta.M" = "diff_mesor",
  "p.delta.M" = "p.value_diff_mesor",
  "q.delta.M" = "q.value_diff_mesor")
# 遍历原列名，有就改，没有就忽略
new_names <- sapply(colnames(full_merged), function(x) {
  if(x %in% names(rename_map) && !is.null(rename_map[[x]])) {
    rename_map[[x]]
  } else {
    x
  }
}, USE.NAMES = FALSE)
colnames(full_merged) <- new_names

# 针对单一参数 ("A", "phase", "M") 改 pvalue/qvalue
if (Par %in% c("A", "phase", "M")) {
  suffix <- switch(Par,
                   "A" = "amp",
                   "M" = "mesor",
                   "phase" = "phase")
  if ("pvalue" %in% colnames(full_merged)) {
    colnames(full_merged)[colnames(full_merged) == "pvalue"] <- paste0("p.value_diff_", suffix)
  }
  if ("qvalue" %in% colnames(full_merged)) {
    colnames(full_merged)[colnames(full_merged) == "qvalue"] <- paste0("q.value_diff_", suffix)
  }
}

#---------节律类型分类表------------
category <- as.data.frame(as.list(table(TOJR_vec)))

#返回两个表格结果
return(list(
  full_merged = full_merged,
  category = category
))
}





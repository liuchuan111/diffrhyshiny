
#shiny/compareRhythms.R

library(compareRhythms)
library(tidyverse)

# setwd("/home/liulu/paper/shiny/7methods_app/")
# input_data <- read.csv("~/paper/01evalue_code/01find_fliter_pipeline/01pipeline_data.csv", header = TRUE)
# input_data <- input_data[1:500, ]
# method = "mod_sel"
# period = 24
# rhythm_fdr = 0.05
# compare_fdr = 0.05
# amp_cutoff = 0.5
# criterion = "bic"
# schwarz_wt_cutoff = 0.6
# just_classify = FALSE
# robust = TRUE
# outliers = FALSE
# longitudinal = FALSE
# just_rhythms = TRUE


run_compareRhythms <- function(input_data, period, method, rhythm_fdr,compare_fdr,
                               amp_cutoff, criterion,schwarz_wt_cutoff,
                               just_classify,outliers,longitudinal,just_rhythms) {
# -------- 1.数据读取进来，整理成compareRhythms需要的格式 --------
# --------------如果第一列是基因 ID，则设置为行名并移除
if (!is.null(input_data[[1]]) && !is.numeric(input_data[[1]])) {
  rownames(input_data) <- input_data[[1]]
  input_data <- input_data[, -1, drop = FALSE]
}
#---------------识别分组名-----------
# 提取分组
col_groups <- sub("_.*", "", colnames(input_data))
groups_order <- unique(col_groups)
# 错误提示
if (length(groups_order) != 2) {
  stop(paste0(
    "检测到的分组有 ", length(groups_order), " 个：",
    paste(groups_order, collapse = ", "),
    "\n目前仅支持两个分组，请检查列名格式 (如 WT_CT4, KD_CT4, NC_ZT4, HFD_ZT4 ...)"
  ))
}
#--------------构造metadata(exp_design)---------------
exp_design <- str_split(colnames(input_data), "_", simplify = TRUE)     # 按照 _分割名字，读取信息
exp_design <- as.data.frame(exp_design, stringsAsFactors=TRUE) #转化成数据框
if (ncol(exp_design) == 3) {
  colnames(exp_design) <- c("group", "time", "rep")
  # 删除rep列，并重排列为 time, group
  exp_design <- exp_design[, c("time", "group")]
} else if (ncol(exp_design) == 2) {
  colnames(exp_design) <- c("group", "time")
  # 重排列为 time, group
  exp_design <- exp_design[, c("time", "group")]
} else {
  stop("列名格式无法识别，请使用 group_time 或 group_time_rep 格式。")
}
exp_design$time <- as.numeric(gsub("[^0-9]", "", exp_design$time)) #time列只保留数字
# group列必须设置为因子，并根据#group列必须设置为"gI","gII"
exp_design$group <- factor(exp_design$group, levels = groups_order)
levels(exp_design$group) <- c("gI", "gII")

# -------------检查数据格式----------------
input_data <- as.matrix(input_data)
nrow(exp_design) == ncol(input_data)
class(exp_design) #[1] "data.frame"
class(input_data) #[1] "matrix" "array" 
#--------- 2.运算-----------
results <- compareRhythms(data=input_data, exp_design = exp_design, period = period,
                          lengths = NULL,
                          method = method,
                          rhythm_fdr = rhythm_fdr,
                          compare_fdr = compare_fdr,
                          amp_cutoff = 0.5,
                          criterion = criterion,
                          schwarz_wt_cutoff = schwarz_wt_cutoff,
                          just_classify = just_classify,
                          robust = TRUE,
                          outliers = outliers,
                          longitudinal = longitudinal,
                          just_rhythms = just_rhythms)
# ---------- 3. 修改列名 ----------
colnames_new <- colnames(results)
if(just_classify){
  # 只保留 id 和 category
  colnames_new <- c("id", "category")
} else {
  # 振幅和相位列
  if(all(c(paste0("gI_amp"), paste0("gII_amp")) %in% colnames(results))){
    colnames_new <- gsub("^gI_amp$",   paste0("amp(",   groups_order[1], ")"), colnames_new)
    colnames_new <- gsub("^gII_amp$",  paste0("amp(",   groups_order[2], ")"), colnames_new)
    colnames_new <- gsub("^gI_phase$", paste0("phase(", groups_order[1], ")"), colnames_new)
    colnames_new <- gsub("^gII_phase$",paste0("phase(", groups_order[2], ")"), colnames_new)
  }
  # pvalue列
  if("adj_p_val_WT" %in% colnames(results)) colnames_new <- gsub("adj_p_val_WT", paste0("rhy_q.value(", groups_order[1], ")"), colnames_new)
  if("adj_p_val_KD" %in% colnames(results)) colnames_new <- gsub("adj_p_val_KD", paste0("rhy_q.value(", groups_order[2], ")"), colnames_new)
  if("adj_p_val_DR" %in% colnames(results)) colnames_new <- gsub("adj_p_val_DR", "rhy_q.value(diff)", colnames_new)
}
colnames_new <- gsub("^id$", "gene_id", colnames_new)
colnames(results) <- colnames_new


#分类结果
category <- as.data.frame(as.list(table(results$category)))

#返回两个表格结果
return(list(
  results = results,
  category = category
))
}

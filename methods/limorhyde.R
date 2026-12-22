# shiny/limorhyde.R
# This script uses data.table syntax from an app-local environment.
.datatable.aware <- TRUE

# setwd("/home/liulu/paper/shiny/7methods_app/")
# input_data <- read.csv("~/paper/01evalue_code/01find_fliter_pipeline/01pipeline_data.csv", header = TRUE)
# # input_data <- input_data[1:500, ]
# period = 24
# nKnots = 3

# # 通用函数：输入原始表达数据、时间、分组即可
run_limorhyde <- function(input_data, period, nKnots) {
  `%>%` <- magrittr::`%>%`
  `%do%` <- foreach::`%do%`
  # -------- 1.数据读取进来，整理成limorhyde需要的格式 --------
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
  exp_design <- stringr::str_split(colnames(input_data), "_", simplify = TRUE)     # 按照 _分割名字，读取信息
  exp_design <- as.data.frame(exp_design, stringsAsFactors=TRUE) #转化成数据框
  if (ncol(exp_design) == 3) {
    colnames(exp_design) <- c("cond", "time", "rep")
  } else if (ncol(exp_design) == 2) {
    colnames(exp_design) <- c("cond", "time")
    exp_design$rep <- 1
  } else {
    stop("列名格式无法识别，请使用 group_time 或 group_time_rep 格式。")
  }
  exp_design$time <- as.numeric(gsub("[^0-9]", "", exp_design$time)) #time列只保留数字
  exp_design$cond <- factor(exp_design$cond, levels = groups_order) 
  exp_design$sample = col_names

  # 添加 limorhyde 时间变量
  exp_design <- cbind(exp_design, limorhyde::limorhyde(exp_design$time, "time_", period = period))
  exp_design <- data.table::as.data.table(exp_design)

  #=======单组节律p值==============
  rhyLimma = foreach::foreach(condNow = unique(exp_design$cond), .combine = rbind) %do% {
    design = model.matrix(~ time_cos + time_sin, data =exp_design[cond == condNow])
    fit = limma::lmFit(input_data[, exp_design$cond == condNow], design)
    fit = limma::eBayes(fit, trend = TRUE)
    rhyNow = data.table::data.table(limma::topTable(fit, coef = 2:3, number = Inf), keep.rownames = TRUE)
    data.table::setnames(rhyNow, 'rn', 'gene_id')
    rhyNow[, cond := condNow]}

  rhyLimma_group1 <- rhyLimma[rhyLimma$cond == groups_order[1], ]
  rhyLimma_group2 <- rhyLimma[rhyLimma$cond == groups_order[2], ]
  rhyLimma_group1 <- rhyLimma_group1 %>% dplyr::arrange(gene_id)
  rhyLimma_group2 <- rhyLimma_group2 %>% dplyr::arrange(gene_id)
  
 
  #=======Limorhyde1计算============
  # 构建设计矩阵 
  design <- model.matrix(~ cond * (time_cos + time_sin), data = exp_design)
  design <- data.frame(design)
  fit <- limma::lmFit(input_data, design)          # 拟合线性模型
  fit <- limma::eBayes(fit, trend = TRUE)          # 稳定方差估计
  # 提取差异节律结果
  coef_idx <- grep("cond.*time_", colnames(design))  # 自动找cond:timesin、cond:timecos
  drLimma <- data.table::data.table(limma::topTable(fit, coef = coef_idx, number = Inf), keep.rownames = TRUE)
  data.table::setnames(drLimma, "rn", "feature")
  
  #=======Limorhyde2计算=============
  fit2 = limorhyde2::getModelFit(input_data, exp_design, nKnots=nKnots, condColname = 'cond')
  #计算后验拟合
  fit2 = limorhyde2::getPosteriorFit(fit2)
  #单组节律，rhyStats整理格式
  rhyStats = limorhyde2::getRhythmStats(fit2)
  rhyStats_wide <- rhyStats %>%
    tidyr::pivot_wider(
      id_cols = feature,  # 每个 feature 一行
      names_from = cond,  # cond 的两个组展开为列后缀
      values_from = c(peak_phase, peak_value, trough_phase, trough_value, peak_trough_amp, mesor),
      names_glue = "{.value}({cond})"  # 控制新列名格式
    )
  #两组参数差异，没有p值，只有相减的值
  diffRhyStats = limorhyde2::getDiffRhythmStats(fit2, rhyStats)
  
  #=======整理结果=========
  # ---------只保留需要的列
  #单组节律：rhyLimma_group1(P.Value)、rhyLimma_group2(P.Value)
  #Limorhyde2-rhyStats_wide("peak_phase"   "peak_value"  "trough_phase"  "trough_value" "peak_trough_amp" "mesor")
  #峰值相位，峰值，峰谷相位，谷值，(峰值-谷值)振幅，中值
  #Limorhyde2-diffRhyStats(diff_mesor, diff_peak_trough_amp,diff_peak_phase, diff_rhy_dist)
  #Limorhyde1-drLimma(P.Value, adj.P.Val)
  merge_table <- rhyStats_wide %>%
    dplyr::left_join(
      rhyLimma_group1 %>%
        dplyr::select(
          gene_id,
          P.Value
        )%>%
        dplyr::rename(!!paste0("rhy_p.value(", groups_order[1], ")") := P.Value),
      by = c("feature" = "gene_id")
    ) %>% 
    dplyr::left_join(
      rhyLimma_group2 %>%
        dplyr::select(
          gene_id,
          P.Value
        )%>%
        dplyr::rename(!!paste0("rhy_p.value(", groups_order[2], ")") := P.Value),
      by = c("feature" = "gene_id")
    ) %>% 
    dplyr::left_join(
      diffRhyStats %>%
        dplyr::select(
          feature,
          diff_mesor,
          diff_peak_trough_amp,
          diff_peak_phase,
          diff_trough_phase,
          diff_rhy_dist
        ),
      by = "feature"
    ) %>% 
    dplyr::left_join(
      drLimma %>%
        dplyr::select(feature, 
                      p.value = P.Value, 
                      q.value = adj.P.Val),
      by = "feature"
    ) %>%
    dplyr::select(
      gene_id = feature,
      paste0("rhy_p.value(", groups_order[1], ")"), paste0("rhy_p.value(", groups_order[2], ")"),
      paste0("peak_phase(", groups_order[1], ")"), paste0("peak_phase(", groups_order[2], ")"), diff_peak_phase,
      paste0("peak_value(", groups_order[1], ")"), paste0("peak_value(", groups_order[2], ")"),
      paste0("trough_phase(", groups_order[1], ")"), paste0("trough_phase(", groups_order[2], ")"), diff_trough_phase,
      paste0("trough_value(", groups_order[1], ")"), paste0("trough_value(", groups_order[2], ")"),
      paste0("peak_trough_amp(", groups_order[1], ")"), paste0("peak_trough_amp(", groups_order[2], ")"), diff_peak_trough_amp,
      paste0("mesor(", groups_order[1], ")"), paste0("mesor(", groups_order[2], ")"), diff_mesor,
      diff_rhy_dist,
      p.overall_diff = p.value,  #改名
      q.overall_diff = q.value  
    )
  return(merge_table)
}

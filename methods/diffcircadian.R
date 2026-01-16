

library(diffCircadian)
library(nloptr)

# setwd("/home/liulu/paper/shiny/7methods_app/data/")
# input_data <- read.csv("./example.csv", header = TRUE, row.names = 1)
# type <- "all"
# period = 24
# method = "LR"

run_diffcircadian <- function(input_data, period, method, type) {
  # ---------- 1. 数据整理 ---------
  if (!is.null(input_data[[1]]) && !is.numeric(input_data[[1]])) {
    rownames(input_data) <- input_data[[1]]
    input_data <- input_data[, -1, drop = FALSE]
  }
  
  # 提取分组名
  col_groups <- sub("_.*", "", colnames(input_data))
  groups_order <- unique(col_groups)
  if(length(groups_order) != 2){
    stop(paste0(
      "检测到的分组有 ", length(groups_order), " 个：",
      paste(groups_order, collapse = ", "),
      "\n目前仅支持两个分组，请检查列名格式 (如 WT_CT4, KD_CT4, ...)"
    ))
  }
  
  # 提取组数据函数
  extract_group_data <- function(group_name, data){
    idx <- grep(paste0("^", group_name, "_[A-Za-z0-9]+[0-9]+(_[0-9]+|_rep[0-9]+)?$"), colnames(data))
    times <- as.numeric(gsub(paste0("^", group_name, "_[A-Za-z]*([0-9]+).*$"), "\\1", colnames(data)[idx]))
    order_idx <- order(times)
    idx_sorted <- idx[order_idx]
    list(expr = data[, idx_sorted, drop = FALSE], time = times[order_idx])
  }
  
  group1_data <- extract_group_data(groups_order[1], input_data)
  group2_data <- extract_group_data(groups_order[2], input_data)
  group1_expr <- group1_data$expr #group1的表达矩阵
  group2_expr <- group2_data$expr #group2的表达矩阵
  time1 <- group1_data$time
  time2 <- group2_data$time
  
  # -------- 2. 根据 type 决定分析指标 --------
  metrics <- switch(type,
                    "all" = c("amp","phase","mesor","sigma2"),
                    "amplitude" = "amp",
                    "phase" = "phase",
                    "basal" = "mesor",
                    "fit" = "sigma2",
                    stop("Invalid type")
  )
  
  # -------- 3. 初始化结果表 --------
  gene_all <- rownames(input_data)
  result_diff_all <- data.frame(genes = gene_all)
  
  for(metric in metrics){
    result_diff_all[[paste0(metric, "(", groups_order[1], ")")]] <- NA
    result_diff_all[[paste0(metric, "(", groups_order[2], ")")]] <- NA
    result_diff_all[[paste0("diff_", metric)]] <- NA
    result_diff_all[[paste0("p.value_diff_", metric)]] <- NA
  }
  
  # -------- 4. 循环计算 --------
 #单组节律p值
  rhy_dcc <- function(dat, time) {
    res <- data.frame(
      genes = rownames(dat),
      pvalue = NA,
      peakTime = NA
    )
    for(i in 1:nrow(dat)){
      gene_i <- as.numeric(dat[i, ])
      gLR <- LR_rhythmicity(time, gene_i)
      res$pvalue[i] <- gLR$pvalue
      res$peakTime[i] <- gLR$peakTime
    }
    return(res)
  }
  rhy_group1 <- rhy_dcc(group1_expr, time1)
  rhy_group2 <- rhy_dcc(group2_expr, time2)
  
  # 2. 初始化结果表（先创建genes列）
  gene_all <- rownames(input_data)
  result_diff_all <- data.frame(genes = gene_all)
  
  # 3. 添加单组节律p值列（在最前面）
  if(all(rhy_group1$genes == result_diff_all$genes)) {
    result_diff_all[[paste0("rhy_p.value(", groups_order[1], ")")]] <- rhy_group1$pvalue
    result_diff_all[[paste0("rhy_p.value(", groups_order[2], ")")]] <- rhy_group2$pvalue
    result_diff_all[[paste0("peakTime(", groups_order[1], ")")]] <- rhy_group1$peakTime
    result_diff_all[[paste0("peakTime(", groups_order[2], ")")]] <- rhy_group2$peakTime
  } else {
    # 确保按正确的基因顺序添加
    match_idx1 <- match(result_diff_all$genes, rhy_group1$genes)
    match_idx2 <- match(result_diff_all$genes, rhy_group2$genes)
    result_diff_all[[paste0("rhy_p.value(", groups_order[1], ")")]] <- rhy_group1$pvalue[match_idx1]
    result_diff_all[[paste0("rhy_p.value(", groups_order[2], ")")]] <- rhy_group2$pvalue[match_idx2]
    result_diff_all[[paste0("peakTime(", groups_order[1], ")")]] <- rhy_group1$peakTime
    result_diff_all[[paste0("peakTime(", groups_order[2], ")")]] <- rhy_group2$peakTime
  }
  
  #两组差异
  for(i in 1:length(gene_all)){
    yy_group1 <- as.numeric(group1_expr[i, ])
    yy_group2 <- as.numeric(group2_expr[i, ])
    
    adiff <- LR_diff(time1, yy_group1, time2, yy_group2, type = type, method = method, period = period)
    
    for(metric in metrics){
      col1 <- paste0(metric, "(", groups_order[1], ")")
      col2 <- paste0(metric, "(", groups_order[2], ")")
      diff_col <- paste0("diff_", metric)
      p_col <- paste0("p.value_diff_", metric)
      
      if(type == "all"){
        if(metric == "amp"){
          result_diff_all[[col1]][i] <- adiff[[1]]$amp_1
          result_diff_all[[col2]][i] <- adiff[[1]]$amp_2
          result_diff_all[[diff_col]][i] <- adiff[[1]]$amp_2 - adiff[[1]]$amp_1
          result_diff_all[[p_col]][i] <- adiff[[1]]$pvalue
        } else if(metric == "phase"){
          result_diff_all[[col1]][i] <- adiff[[2]]$phase_1
          result_diff_all[[col2]][i] <- adiff[[2]]$phase_2
          result_diff_all[[diff_col]][i] <- adiff[[2]]$phase_2 - adiff[[2]]$phase_1
          result_diff_all[[p_col]][i] <- adiff[[2]]$pvalue
        } else if(metric == "mesor"){
          result_diff_all[[col1]][i] <- adiff[[3]]$offset_1
          result_diff_all[[col2]][i] <- adiff[[3]]$offset_2
          result_diff_all[[diff_col]][i] <- adiff[[3]]$offset_2 - adiff[[3]]$offset_1
          result_diff_all[[p_col]][i] <- adiff[[3]]$pvalue
        } else if(metric == "sigma2"){
          result_diff_all[[col1]][i] <- adiff[[4]]$sigma2_1
          result_diff_all[[col2]][i] <- adiff[[4]]$sigma2_2
          result_diff_all[[diff_col]][i] <- adiff[[4]]$sigma2_2 - adiff[[4]]$sigma2_1
          result_diff_all[[p_col]][i] <- adiff[[4]]$pvalue
        }
      } else {
        # 单一 metric 返回单层列表
        if(metric == "amp"){
          result_diff_all[[col1]][i] <- adiff$amp_1
          result_diff_all[[col2]][i] <- adiff$amp_2
          result_diff_all[[diff_col]][i] <- adiff$amp_2 - adiff$amp_1
          result_diff_all[[p_col]][i] <- adiff$pvalue
        } else if(metric == "phase"){
          result_diff_all[[col1]][i] <- adiff$phase_1
          result_diff_all[[col2]][i] <- adiff$phase_2
          result_diff_all[[diff_col]][i] <- adiff$phase_2 - adiff$phase_1
          result_diff_all[[p_col]][i] <- adiff$pvalue
        } else if(metric == "mesor"){
          result_diff_all[[col1]][i] <- adiff$offset_1
          result_diff_all[[col2]][i] <- adiff$offset_2
          result_diff_all[[diff_col]][i] <- adiff$offset_2 - adiff$offset_1
          result_diff_all[[p_col]][i] <- adiff$pvalue
        } else if(metric == "sigma2"){
          result_diff_all[[col1]][i] <- adiff$sigma2_1
          result_diff_all[[col2]][i] <- adiff$sigma2_2
          result_diff_all[[diff_col]][i] <- adiff$sigma2_2 - adiff$sigma2_1
          result_diff_all[[p_col]][i] <- adiff$pvalue
        }
      }
    }
  }
  # 返回结果
  return(result_diff_all)
}
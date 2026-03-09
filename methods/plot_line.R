
#shiny/plot_line.R

# setwd("/home/liulu/paper/shiny/7methods_app/data/")
# input_data <- read.csv("./example.csv", header = TRUE)
# head(input_data)

run_plotline <- function(selected_gene, input_data) {
  library(ggplot2)
  library(tidyr)  
  library(dplyr)
  library(stringr)
  
  # debug <- TRUE  # 设置一个标志，如果需要保存则设为TRUE，否则为FALSE
  # if (debug) {
  #   # 创建一个唯一的文件名
  #   timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  #   filename <- paste0("debug_input_data_", selected_gene, "_", timestamp, ".csv")
  #   # 保存数据
  #   write.csv(input_data, file = filename, row.names = FALSE)
  #   # 打印消息（在Shiny中，可以使用showNotification或控制台输出）
  #   message("Input data saved to ", filename)
  # }
  # setwd("/home/liulu/paper/shiny/7methods_app/")
  # input_data <- read.csv("./debug_input_data_1810026B05Rik_20251105_123554.csv", header = TRUE)
  # selected_gene <- "Spon2"
  
  #数据输入后，第一列就是基因名
  gene_names <- input_data[[1]]
  # 检查选定的基因是否存在
  if (!selected_gene %in% gene_names) {
    stop(paste("Gene", selected_gene, "not found in data. Available genes:", 
               paste(head(gene_names), collapse = ", ")))
  }
  
  # 提取表达数据（从第二列开始）
  gene_row <- input_data[input_data[[1]] == selected_gene, , drop = FALSE]
  expr_data <- gene_row[, -1, drop = FALSE]
  
  # 创建样本信息数据框
  sample_info <- data.frame(
    sample = colnames(expr_data),
    expression = as.numeric(expr_data[1, ]),
    stringsAsFactors = FALSE
  )
  gene_long <- sample_info %>%
    dplyr::mutate(
      group = stringr::str_extract(sample, "^[^_]+"),
      time_part = stringr::str_remove(sample, paste0("^", group, "_")),
      time = as.numeric(stringr::str_extract(time_part, "\\d+")),
      has_rep = stringr::str_detect(time_part, "_\\d+$"),
      rep = ifelse(has_rep, 
                   as.numeric(stringr::str_extract(time_part, "(?<=_)\\d+$")), 
                   1)
    ) %>% 
    dplyr::select(-time_part, -has_rep)
  
  # 计算每个组在每个时间点的平均值
  gene_summary <- gene_long %>%
    group_by(group, time) %>%
    summarise(
      mean_expression = mean(expression, na.rm = TRUE),
      .groups = "drop"
    )
  
  # 绘制折线图
  plot_line <- ggplot() +
    # 添加原始数据散点
    geom_point(data = gene_long, 
               aes(x = time, y = expression, color = group),
               size = 2, alpha = 0.6, position = position_jitter(width = 0.2)) +
    # 添加折线
    geom_line(data = gene_summary, 
              aes(x = time, y = mean_expression, color = group, group = group),
              linewidth = 1) +
    # 添加平均值点
    geom_point(data = gene_summary, 
               aes(x = time, y = mean_expression, color = group),
               size = 3, shape = 18) +
    labs(
      title = paste("Gene:", selected_gene),
      y = "Expression Value", 
      x = "Time (hours)",
      color = "Group"
    ) +
    scale_colour_manual(values = c("black", "red"))+
    theme_minimal() +
    theme(
      legend.position = "right",
      panel.grid.major = element_blank(),
      panel.grid.minor = element_blank(),
      axis.line = element_line(color = "black", linewidth = 0.5),
      axis.ticks = element_line(color = "black", linewidth = 0.5),
      # 放大坐标轴刻度值
      axis.text = element_text(size = 14, color = "black"),  # 坐标轴刻度文字
      axis.text.x = element_text(size = 14, color = "black"), # X轴刻度文字
      axis.text.y = element_text(size = 14, color = "black"), # Y轴刻度文字
      # 放大坐标轴标签
      axis.title = element_text(size = 16, color = "black"), # 坐标轴标题
      axis.title.x = element_text(size = 16, color = "black"), # X轴标题
      axis.title.y = element_text(size = 16, color = "black"), # Y轴标题
      # 放大标题
      plot.title = element_text(size = 18, face = "bold", hjust=0),
      # 放大图例文字
      legend.text = element_text(size = 14),
      legend.title = element_text(size = 16)
    )
  
return(plot_line)
}
  
  
  
  
  
  
  
  
  
 

#shiny/plot_line.R

# setwd("/home/liulu/paper/shiny/7methods_app/data/")
# input_data <- read.csv("./example.csv", header = TRUE)
# head(input_data)

run_plotline <- function(selected_gene, input_data) {
  `%>%` <- magrittr::`%>%`
  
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
    dplyr::group_by(group, time) %>%
    dplyr::summarise(
      mean_expression = mean(expression, na.rm = TRUE),
      .groups = "drop"
    )
  
  # 绘制折线图
  plot_line <- ggplot2::ggplot() +
    # 添加原始数据散点
    ggplot2::geom_point(data = gene_long,
               ggplot2::aes(x = time, y = expression, color = group),
               size = 2, alpha = 0.6, position = ggplot2::position_jitter(width = 0.2)) +
    # 添加折线
    ggplot2::geom_line(data = gene_summary,
              ggplot2::aes(x = time, y = mean_expression, color = group, group = group),
              linewidth = 1) +
    # 添加平均值点
    ggplot2::geom_point(data = gene_summary,
               ggplot2::aes(x = time, y = mean_expression, color = group),
               size = 3, shape = 18) +
    ggplot2::labs(
      title = paste("Gene:", selected_gene),
      y = "Expression Value", 
      x = "Time (hours)",
      color = "Group"
    ) +
    ggplot2::scale_colour_manual(values = c("black", "red")) +
    ggplot2::theme_minimal() +
    ggplot2::theme(
      legend.position = "right",
      panel.grid.major = ggplot2::element_blank(),
      panel.grid.minor = ggplot2::element_blank(),
      axis.line = ggplot2::element_line(color = "black", linewidth = 0.5),
      axis.ticks = ggplot2::element_line(color = "black", linewidth = 0.5),
      # 放大坐标轴刻度值
      axis.text = ggplot2::element_text(size = 14, face = "bold", color = "black"),
      axis.text.x = ggplot2::element_text(size = 14, face = "bold", color = "black"),
      axis.text.y = ggplot2::element_text(size = 14, face = "bold", color = "black"),
      # 放大坐标轴标签
      axis.title = ggplot2::element_text(size = 16, face = "bold"),
      axis.title.x = ggplot2::element_text(size = 16, face = "bold"),
      axis.title.y = ggplot2::element_text(size = 16, face = "bold"),
      # 放大标题
      plot.title = ggplot2::element_text(size = 18, face = "bold", hjust=0),
      # 放大图例文字
      legend.text = ggplot2::element_text(size = 14),
      legend.title = ggplot2::element_text(size = 14, face = "bold")
    )
  
return(plot_line)
}
  
  
  
  
  
  
  
  
  
 

#shiny/plot_curve.R

run_curve <- function(selected_gene, input_data, period = 24) {
  `%>%` <- magrittr::`%>%`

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
 
  gene_long <- as.data.frame(gene_long)
 
#circacompre计算参数
out <- circacompare::circacompare(x = gene_long, col_time = "time", col_group = "group",col_outcome = "expression",
                    period = period, alpha_threshold = 1)
# 修改图形
plot_curve <- out[[1]]

if (!is.null(plot_curve$scales) && length(plot_curve$scales$scales) > 0) {
  plot_curve$scales$scales <- Filter(
    function(s) {
      is.null(s$aesthetics) || !any(tolower(s$aesthetics) %in% c("colour", "color"))
    },
    plot_curve$scales$scales
  )
}

plot_curve <- plot_curve +
  ggplot2::scale_colour_manual(values = c("black", "red")) + # 新的颜色
  ggplot2::labs(
    title = paste("Gene:", selected_gene),
    y = "Expression Value", 
    x = "Time (hours)",
    color = "Group"
  ) +
  ggplot2::theme_minimal() +
  ggplot2::theme(
    legend.position = "right",  # 将图例放在右侧
    panel.grid.major = ggplot2::element_blank(),
    panel.grid.minor = ggplot2::element_blank(),
    axis.line = ggplot2::element_line(color = "black", linewidth = 0.5),# 坐标轴线
    axis.ticks = ggplot2::element_line(color = "black", linewidth = 0.5),# 坐标轴刻度线
    # 放大坐标轴刻度值
    axis.text = ggplot2::element_text(size = 14, face = "bold", color = "black"),
    axis.text.x = ggplot2::element_text(size = 14, face = "bold", color = "black"),
    axis.text.y = ggplot2::element_text(size = 14, face = "bold", color = "black"),
    # 放大坐标轴标签
    axis.title = ggplot2::element_text(size = 16, face = "bold"),
    axis.title.x = ggplot2::element_text(size = 16, face = "bold"),
    axis.title.y = ggplot2::element_text(size = 16, face = "bold"),
    # 放大图表标题
    plot.title = ggplot2::element_text(size = 18, face = "bold", hjust=0),
    # 放大图例文字
    legend.text = ggplot2::element_text(size = 14),
    legend.title = ggplot2::element_text(size = 16)
  )
       
return(plot_curve)
}

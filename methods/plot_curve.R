
#shiny/plot_curve.R

run_curve <- function(selected_gene, input_data) {
  # library(ggplot2)
  # library(circacompare)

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
out <- circacompare(x = gene_long, col_time = "time", col_group = "group",col_outcome = "expression",
                    period = 24, alpha_threshold = 1) 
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
  scale_colour_manual(values = c("black", "red")) + # 新的颜色
  labs(
    title = paste("Gene:", selected_gene),
    y = "Expression Value", 
    x = "Time (hours)",
    color = "Group"
  ) +
  theme_minimal() +
  theme(
    legend.position = "right",  # 将图例放在右侧
    panel.grid.major = element_blank(),  # 删除主要网格线
    panel.grid.minor = element_blank(),  # 删除次要网格线
    axis.line = element_line(color = "black", linewidth = 0.5),# 坐标轴线
    axis.ticks = element_line(color = "black", linewidth = 0.5),# 坐标轴刻度线
    # 放大坐标轴刻度值
    axis.text = element_text(size = 14, color = "black"),  # 坐标轴刻度文字
    axis.text.x = element_text(size = 14, color = "black"), # X轴刻度文字
    axis.text.y = element_text(size = 14, color = "black"), # Y轴刻度文字
    # 放大坐标轴标签
    axis.title = element_text(size = 16, color = "black"), # 坐标轴标题
    axis.title.x = element_text(size = 16, color = "black"), # X轴标题
    axis.title.y = element_text(size = 16, color = "black"), # Y轴标题
    # 放大图表标题
    plot.title = element_text(size = 18, face = "bold", hjust = 0),
    # 放大图例文字
    legend.text = element_text(size = 14),
    legend.title = element_text(size = 16)
  )
       
return(plot_curve)
}

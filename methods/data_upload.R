
#shiny/data_upload.R
#Data Upload数据上传后数据信息提取

# setwd("/home/liulu/paper/shiny/7methods_app/data/")
# input_data <- read.csv("./microarray_filtered.csv", header = TRUE)
# colnames(input_data)

dataUploadModule <- function(input, output, rv) {
  # 读取上传的数据
  data <- reactive({
    req(input$upload)  # 确保文件存在
    as.data.frame(fread(input$upload$datapath)) 
  })
  # 展示数据
  output$preview <- DT::renderDataTable({
    req(uploaded_data())
    DT::datatable(uploaded_data(), options = list(pageLength = 10,scrollX = TRUE)) # 一次展示10行，并开启水平滚动条
  })
  
  # 表格版总结
  output$summaryTable <- renderTable({
    req(uploaded_data())
    input_data <- uploaded_data()
    sample_num <- as.integer(ncol(input_data) - 1) #样本数量
    gene_num <- as.integer(nrow(input_data)) #基因数量
    #------------- 从列名提取分组-------------
    if (!is.null(input_data[[1]])) {
      rownames(input_data) <- input_data[[1]]
      input_data <- input_data[, -1, drop = FALSE]
    }
    col_names <- colnames(input_data)
    col_groups <- sub("_.*", "", colnames(input_data))
    groups_order <- unique(col_groups)
    group_str <- paste(groups_order, collapse = " vs ")
    if (length(groups_order) == 1) {
      stop("Two or more groups of data need to be input！")
    }
    if (length(groups_order) == 3) {
      stop("Please use dryR！")
    }
    
    # -------定义提取函数：返回按时间排序的表达矩阵和时间向量---------
    extract_group_data <- function(group_name, data) {
      # 找出该组的列索引（允许 CT/ZT/任意字母数字 + 可选 _rep）
      idx <- grep(paste0("^", group_name, "_[A-Za-z0-9]+[0-9]+(_[0-9]+|_rep[0-9]+)?$"), colnames(data))
      # 提取时间（两个下划线之间的部分）
      time_str <- gsub(paste0("^", group_name, "_(.*)_.*$"), "\\1", colnames(data)[idx])
      times <- as.numeric(gsub(".*?([0-9]+).*", "\\1", time_str))
      # 提取重复
      reps <- gsub(".*_(?:rep)?([0-9]+)$", "\\1", colnames(data)[idx])
      reps[reps == colnames(data)[idx]] <- 1  # 若无法匹配则设为 1
      
      # 返回结果（保持原始列顺序，不排序）
      list(
        expr = data[, idx, drop = FALSE],
        time = times,
        rep = reps,
        colnames = colnames(data)[idx]
      )
    }
    
    # 拆出时间点和重复
    group1_data <- extract_group_data(groups_order[1], input_data)
    group1_rep_summary <- table(group1_data$time)
    sorted_time1 <- sort(as.numeric(names(group1_rep_summary)))
    group1_str <- paste0(sorted_time1, "(", as.vector(group1_rep_summary[as.character(sorted_time1)]), ")", collapse = ", ")
    
    group2_data <- extract_group_data(groups_order[2], input_data)
    group2_rep_summary <- table(group2_data$time)
    sorted_time2 <- sort(as.numeric(names(group2_rep_summary)))
    group2_str <- paste0(sorted_time2, "(", as.vector(group2_rep_summary[as.character(sorted_time2)]), ")", collapse = ", ")
    # --------构建 summaryTable---------
    summaryTable <- data.frame(
      Metric = c("Samples (Input)", "Genes (Input)", "Group Comparison", "Group1 (time(rep))", "Group2 (time(rep))"),
      Value  = c(sample_num, gene_num, group_str, group1_str, group2_str),
      stringsAsFactors = FALSE
  )
  # Metric 列不折行，Value 列允许折行
  summaryTable$Metric <- paste0("<div style='white-space: nowrap;'>", summaryTable$Metric, "</div>")
  summaryTable$Value <- paste0("<div style='white-space: normal;'>", summaryTable$Value, "</div>")
  summaryTable
  }, colnames = FALSE, sanitize.text.function = function(x) x, width = 300)

#-----------下载示例数据----------
output$downloadData <- downloadHandler(
  filename = function() {
    "example.csv"   # 用户下载时的文件名
  },
  content = function(file) {
    file.copy("data/example.csv", file)
  }
)
# 返回数据对象
return(list(data = data))
}

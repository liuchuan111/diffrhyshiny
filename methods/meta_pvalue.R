# meta_pvalue.R
# 计算单个选定基因的meta p-value（kosts方法）

run_meta_p <- function(selected_gene, input_data,
                       dodr_data, limorhyde_data, circacompare_data, 
                       diffcircadian_data, DiffcircaPipeline_data) {

  # 检查选定的基因是否存在
  gene_names <- input_data[[1]]
  if (!selected_gene %in% gene_names) {
    stop(paste("Gene", selected_gene, "not found in data. Available genes:", 
               paste(head(gene_names), collapse = ", ")))
  }
  
  # 检查数据是否输出
  if (is.null(dodr_data) || is.null(limorhyde_data) || 
      is.null(circacompare_data) || is.null(diffcircadian_data) || 
      is.null(DiffcircaPipeline_data)) {
    stop("All method results must be provided for meta-analysis")
  }
  
  # 确保所有数据都有行名
  if (!"gene_id" %in% colnames(dodr_data)) {
    stop("DODR data must have 'geneid' column")
  }
  rownames(dodr_data) <- dodr_data$gene_id
  
  if (!"gene_id" %in% colnames(limorhyde_data)) {
    stop("LimoRhyde data must have 'geneid' column")
  }
  rownames(limorhyde_data) <- limorhyde_data$gene_id
  
  if (!"gene_id" %in% colnames(circacompare_data)) {
    stop("CircaCompare data must have 'geneid' column")
  }
  rownames(circacompare_data) <- circacompare_data$gene_id
  
  if (!"gene_id" %in% colnames(diffcircadian_data)) {
    stop("diffCircadian data must have 'gene_id' column")
  }
  rownames(diffcircadian_data) <- diffcircadian_data$gene_id
  
  if (!"gene_id" %in% colnames(DiffcircaPipeline_data)) {
    stop("DiffcircaPipeline data must have 'gene_id' column")
  }
  rownames(DiffcircaPipeline_data) <- DiffcircaPipeline_data$gene_id
  
  # 检查选定的基因是否在所有方法的结果中
  if (!selected_gene %in% rownames(dodr_data)) {
    return(NA)
  }
  if (!selected_gene %in% rownames(limorhyde_data)) {
    return(NA)
  }
  if (!selected_gene %in% rownames(circacompare_data)) {
    return(NA)
  }
  if (!selected_gene %in% rownames(diffcircadian_data)) {
    return(NA)
  }
  if (!selected_gene %in% rownames(DiffcircaPipeline_data)) {
    return(NA)
  }
  
  # 提取该基因在各个方法中的p值
  gene_pvals <- list()
  
  # DODR p值（使用meta.p.val.BH）
  if (selected_gene %in% rownames(dodr_data) && "meta.p.val.BH" %in% colnames(dodr_data)) {
    gene_pvals$dodr <- dodr_data[selected_gene, "meta.p.val.BH"]
  }
  
  # LimoRhyde p值
  if (selected_gene %in% rownames(limorhyde_data) && "p.overall_diff" %in% colnames(limorhyde_data)) {
    gene_pvals$limorhyde <- limorhyde_data[selected_gene, "p.overall_diff"]
  }
  
  # circacompare p值
  if (selected_gene %in% rownames(circacompare_data)) {
    if ("p.value_diff_amp" %in% colnames(circacompare_data)) {
      gene_pvals$circacompare_amp <- circacompare_data[selected_gene, "p.value_diff_amp"]
    }
    if ("p.value_diff_phase" %in% colnames(circacompare_data)) {
      gene_pvals$circacompare_phase <- circacompare_data[selected_gene, "p.value_diff_phase"]
    }
  }
  
  # diffcircadian p值
  if (selected_gene %in% rownames(diffcircadian_data)) {
    if ("p.value_diff_amp" %in% colnames(diffcircadian_data)) {
      gene_pvals$diffcircadian_amp <- diffcircadian_data[selected_gene, "p.value_diff_amp"]
    }
    if ("p.value_diff_phase" %in% colnames(diffcircadian_data)) {
      gene_pvals$diffcircadian_phase <- diffcircadian_data[selected_gene, "p.value_diff_phase"]
    }
  }
  
  # DCP p值
  if (selected_gene %in% rownames(DiffcircaPipeline_data)) {
    if ("p.value_diff_R2" %in% colnames(DiffcircaPipeline_data)) {
      gene_pvals$DCP_fit <- DiffcircaPipeline_data[selected_gene, "p.value_diff_R2"]
    }
    if ("p.value_diff_all_parameter" %in% colnames(DiffcircaPipeline_data)) {
      gene_pvals$DCP_parameter <- DiffcircaPipeline_data[selected_gene, "p.value_diff_all_parameter"]
    }
  }
  
  # 移除NA值
  gene_pvals <- gene_pvals[!sapply(gene_pvals, is.na)]
  
  # 如果可用的p值少于2个，无法计算meta p值
  if (length(gene_pvals) < 2) {
    return(NA)
  }
  
  # 为了计算相关性矩阵，我们需要所有基因的数据
  # 获取所有方法共有的基因
  common_genes <- Reduce(intersect, list(
    rownames(dodr_data),
    rownames(limorhyde_data),
    rownames(circacompare_data),
    rownames(diffcircadian_data),
    rownames(DiffcircaPipeline_data)
  ))
  
  if (length(common_genes) < 10) {
    return(NA)
  }
  
  # 从所有基因中提取p值构建矩阵
  p_matrix <- data.frame(
    dodr = dodr_data[common_genes, "meta.p.val.BH"],
    limorhyde = limorhyde_data[common_genes, "p.overall_diff"],
    circacompare_amp = circacompare_data[common_genes, "p.value_diff_amp"],
    circacompare_phase = circacompare_data[common_genes, "p.value_diff_phase"],
    diffcircadian_amp = diffcircadian_data[common_genes, "p.value_diff_amp"],
    diffcircadian_phase = diffcircadian_data[common_genes, "p.value_diff_phase"],
    DCP_fit = DiffcircaPipeline_data[common_genes, "p.value_diff_R2"],
    DCP_parameter = DiffcircaPipeline_data[common_genes, "p.value_diff_all_parameter"],
    stringsAsFactors = FALSE
  )
  
  rownames(p_matrix) <- common_genes
  
  # 移除包含NA的行
  p_matrix_complete <- na.omit(p_matrix)
  
  # 如果剩余的行太少，无法计算相关性
  if (nrow(p_matrix_complete) < 10) {
    return(NA)
  }
  
  # 计算相关性矩阵
  p_to_z <- function(p) {
    p_truncated <- pmax(p, 1e-15)
    p_truncated <- pmin(p_truncated, 1)
    qnorm(1 - p_truncated / 2)
  }
  
  z_mat <- apply(p_matrix_complete, 2, p_to_z)
  
  # 提取选定基因可用的方法
  valid_pvals <- unlist(gene_pvals)
  available_methods <- intersect(names(gene_pvals), colnames(z_mat))
  
  if (length(available_methods) < 2) {
    return(NA)
  }
  
  valid_pvals_subset <- valid_pvals[available_methods]
  
  # kostsMethod需要的是原始数据矩阵（行=方法，列=基因），
  # 函数内部会自行计算方法间的相关性并用Kost多项式拟合协方差，
  # 不能传入预先计算好的相关系数矩阵
  data_mat_for_kost <- t(z_mat[, available_methods, drop = FALSE])
  
  # 使用kosts方法计算综合p值
  tryCatch({
    meta_pvalue <- kostsMethod(data_mat_for_kost, valid_pvals_subset, extra_info = FALSE)
    return(meta_pvalue)
  }, error = function(e) {
    # 备选方案：使用Fisher方法
    tryCatch({
      chi_squared <- -2 * sum(log(valid_pvals_subset))
      df <- 2 * length(valid_pvals_subset)
      fisher_p <- pchisq(chi_squared, df, lower.tail = FALSE)
      return(fisher_p)
    }, error = function(e2) {
      return(NA)
    })
  })
}
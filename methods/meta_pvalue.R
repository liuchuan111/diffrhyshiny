# meta_pvalue.R
# 计算单个选定基因的meta p-value（kosts方法）
#
# results_list: 命名列表，包含已运行方法的结果数据框，未运行的方法传 NULL。
#   支持的键名及对应p值列：
#     $DODR            -> meta.p.val.BH
#     $LimoRhyde       -> p.overall_diff
#     $circacompare    -> p.value_diff_amp, p.value_diff_phase
#     $diffcircadian   -> p.value_diff_amp, p.value_diff_phase
#     $DiffcircaPipeline (full_merged) -> p.value_diff_R2, p.value_diff_all_parameter
#   至少有2个方法有该基因的有效p值即可计算meta P值。

run_meta_p <- function(selected_gene, input_data, results_list) {

  # 检查选定的基因是否存在
  gene_names <- as.character(input_data[[1]])
  if (!selected_gene %in% gene_names) {
    stop(paste("Gene", selected_gene, "not found in data. Available genes:", 
               paste(head(gene_names), collapse = ", ")))
  }

  # 定义各方法从结果数据框中提取p值的规则
  # 每个元素：list(data = <df或NULL>, cols = <列名向量>, keys = <对应gene_pvals键名向量>)
  method_specs <- list(
    list(name = "DODR",
         data = results_list$DODR,
         cols = "meta.p.val.BH",
         keys = "dodr"),
    list(name = "LimoRhyde",
         data = results_list$LimoRhyde,
         cols = "p.overall_diff",
         keys = "limorhyde"),
    list(name = "circacompare",
         data = results_list$circacompare,
         cols = c("p.value_diff_amp", "p.value_diff_phase"),
         keys = c("circacompare_amp", "circacompare_phase")),
    list(name = "diffcircadian",
         data = results_list$diffcircadian,
         cols = c("p.value_diff_amp", "p.value_diff_phase"),
         keys = c("diffcircadian_amp", "diffcircadian_phase")),
    list(name = "DiffcircaPipeline",
         data = results_list$DiffcircaPipeline,
         cols = c("p.value_diff_R2", "p.value_diff_all_parameter"),
         keys = c("DCP_fit", "DCP_parameter"))
  )

  # 只保留非NULL的方法，并确保有gene_id列，设置行名
  active_specs <- list()
  for (spec in method_specs) {
    df <- spec$data
    if (is.null(df)) next
    if (!"gene_id" %in% colnames(df)) next
    df <- as.data.frame(df, stringsAsFactors = FALSE)
    rownames(df) <- as.character(df$gene_id)
    spec$data <- df
    active_specs[[length(active_specs) + 1]] <- spec
  }

  if (length(active_specs) < 2) {
    return(NA)
  }

  # 提取该基因在各方法中的p值
  gene_pvals <- list()
  for (spec in active_specs) {
    df <- spec$data
    if (!selected_gene %in% rownames(df)) next
    for (i in seq_along(spec$cols)) {
      col <- spec$cols[i]
      key <- spec$keys[i]
      if (col %in% colnames(df)) {
        val <- df[selected_gene, col, drop = TRUE]
        if (!is.na(val)) {
          gene_pvals[[key]] <- val
        }
      }
    }
  }

  # 如果可用的p值少于2个，无法计算meta p值
  if (length(gene_pvals) < 2) {
    return(NA)
  }

  # 构建所有活跃方法共有基因的p值矩阵（用于Kost方法估计方法间相关性）
  gene_sets <- lapply(active_specs, function(spec) rownames(spec$data))
  common_genes <- Reduce(intersect, gene_sets)

  if (length(common_genes) < 10) {
    return(NA)
  }

  # 从公共基因中提取各方法对应列，构建p值矩阵
  p_cols <- list()
  for (spec in active_specs) {
    df <- spec$data
    for (i in seq_along(spec$cols)) {
      col <- spec$cols[i]
      key <- spec$keys[i]
      if (col %in% colnames(df)) {
        p_cols[[key]] <- df[common_genes, col, drop = TRUE]
      }
    }
  }

  p_matrix <- as.data.frame(p_cols, stringsAsFactors = FALSE)
  rownames(p_matrix) <- common_genes

  # 只保留gene_pvals中实际使用的列（两者取交集）
  shared_keys <- intersect(names(gene_pvals), colnames(p_matrix))
  if (length(shared_keys) < 2) {
    return(NA)
  }
  p_matrix <- p_matrix[, shared_keys, drop = FALSE]

  # 移除包含NA的行
  p_matrix_complete <- na.omit(p_matrix)

  # 如果剩余的行太少，无法可靠估计相关性
  if (nrow(p_matrix_complete) < 10) {
    return(NA)
  }

  # p值转z分数
  p_to_z <- function(p) {
    p_truncated <- pmax(p, 1e-15)
    p_truncated <- pmin(p_truncated, 1)
    qnorm(1 - p_truncated / 2)
  }

  z_mat <- apply(p_matrix_complete, 2, p_to_z)

  valid_pvals_subset <- unlist(gene_pvals[shared_keys])

  # kostsMethod需要的是原始数据矩阵（行=方法，列=基因），
  # 函数内部会自行计算方法间的相关性并用Kost多项式拟合协方差，
  # 不能传入预先计算好的相关系数矩阵
  data_mat_for_kost <- t(z_mat[, shared_keys, drop = FALSE])

  # 使用kosts方法计算综合p值
  tryCatch({
    meta_pvalue <- EmpiricalBrownsMethod::kostsMethod(data_mat_for_kost, valid_pvals_subset, extra_info = FALSE)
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


# 批量计算所有基因的 meta p-value
#
# 参数与 run_meta_p 相同：
#   input_data: 上传的原始表达矩阵（第一列为 gene_id）
#   results_list: 命名列表，键名为 DODR / LimoRhyde / circacompare / diffcircadian / DiffcircaPipeline
#
# 返回值：一个宽表 data.frame
#   列包括：gene_id, meta_pvalue,
#          以及每个活跃方法中提取的参数 p 值列（列名保持原方法输出列名并加方法前缀，避免冲突）
run_meta_p_all <- function(input_data, results_list) {
  gene_names <- as.character(input_data[[1]])

  if (length(gene_names) == 0) {
    return(NULL)
  }

  # 定义每个方法要提取的 p 值列（原始列名 -> 输出列名）
  method_pvalue_map <- list(
    DODR = c("meta.p.val.BH" = "DODR_meta.p.val.BH"),
    LimoRhyde = c("p.overall_diff" = "LimoRhyde_p.overall_diff"),
    circacompare = c(
      "p.value_diff_amp" = "CircaCompare_p.value_diff_amp",
      "p.value_diff_phase" = "CircaCompare_p.value_diff_phase"
    ),
    diffcircadian = c(
      "p.value_diff_amp" = "diffCircadian_p.value_diff_amp",
      "p.value_diff_phase" = "diffCircadian_p.value_diff_phase"
    ),
    DiffcircaPipeline = c(
      "p.value_diff_R2" = "DiffCircaPipeline_p.value_diff_R2",
      "p.value_diff_all_parameter" = "DiffCircaPipeline_p.value_diff_all_parameter"
    )
  )

  # 过滤非 NULL 方法
  active_methods <- names(method_pvalue_map)[
    sapply(names(method_pvalue_map), function(m) !is.null(results_list[[m]]))
  ]

  if (length(active_methods) < 2) {
    return(NULL)
  }

  # 确保每个方法数据框有 gene_id 列并设置行名
  for (m in active_methods) {
    df <- results_list[[m]]
    if (!"gene_id" %in% colnames(df)) next
    df <- as.data.frame(df, stringsAsFactors = FALSE)
    rownames(df) <- as.character(df$gene_id)
    results_list[[m]] <- df
  }

  # 初始化结果表
  result <- data.frame(
    gene_id = gene_names,
    meta_pvalue = NA_real_,
    stringsAsFactors = FALSE
  )
  rownames(result) <- gene_names

  # 加入各方法的参数 p 值列
  for (m in active_methods) {
    df <- results_list[[m]]
    map <- method_pvalue_map[[m]]
    for (col in names(map)) {
      if (col %in% colnames(df)) {
        new_col <- map[[col]]
        matched_vals <- df[gene_names, col, drop = TRUE]
        result[[new_col]] <- matched_vals
      }
    }
  }

  # 逐个基因计算 meta-pvalue
  meta_pvalues <- sapply(gene_names, function(g) {
    tryCatch(
      run_meta_p(g, input_data, results_list),
      error = function(e) NA_real_
    )
  }, USE.NAMES = TRUE)

  result$meta_pvalue <- meta_pvalues[gene_names]

  # 移除全 NA 的参数列（如果存在）
  result <- result[, !sapply(result, function(x) all(is.na(x))), drop = FALSE]

  return(result)
}
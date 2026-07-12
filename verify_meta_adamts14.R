#!/usr/bin/env Rscript
# 复算 Adamts14 的 meta p-value，验证算法正确性
suppressMessages({
  library(DODR)
  library(circacompare)
  library(diffCircadian)
  library(dryR)
  library(limorhyde)
  library(limorhyde2)
  library(compareRhythms)
  library(DiffCircaPipeline)
  library(EmpiricalBrownsMethod)
  library(data.table)
  library(stringr)
  library(limma)
  library(tidyverse)
  library(dplyr)
  library(tidyr)
  library(nloptr)
  library(ggplot2)
})

setwd("/home/liuc/papers/DiffRhyShiny")

source("methods/dodr.R")
source("methods/limorhyde.R")
source("methods/circacompare.R")
source("methods/diffcircadian.R")
source("methods/DiffcircaPipeline.R")
source("methods/meta_pvalue.R")

input_data <- read.csv("data/example.csv", header = TRUE, check.names = FALSE)
cat("Genes:", nrow(input_data), " Cols:", ncol(input_data), "\n")

gene <- "Adamts14"

cat("Running DODR...\n")
res_dodr <- run_dodr(input_data = input_data, period = 24, method = "robust")

cat("Running LimoRhyde...\n")
res_limo <- run_limorhyde(input_data = input_data, period = 24, nKnots = 3)

cat("Running circacompare...\n")
res_cc <- run_circacompare(input_data = input_data, period = 24)

cat("Running diffcircadian...\n")
res_dcc <- run_diffcircadian(input_data = input_data, period = 24, method = "LR", type = "all")

cat("Running DiffcircaPipeline...\n")
res_dcp <- run_DiffcircaPipeline(input_data = input_data, period = 24,
                                 method = "Sidak_FS", alpha = 0.05, alpha.FDR = 0.05,
                                 Par = "A&phase&M", TOJR = "DCP_result$rhythm.joint$TOJR")

results_list <- list(
  DODR             = res_dodr,
  LimoRhyde        = res_limo,
  circacompare     = res_cc,
  diffcircadian    = res_dcc,
  DiffcircaPipeline = res_dcp$full_merged
)

cat("\n==== Per-method p-values for", gene, "====\n")
show_row <- function(name, df, cols) {
  df <- as.data.frame(df)
  rownames(df) <- as.character(df$gene_id)
  if (!(gene %in% rownames(df))) { cat(name, ": gene not found\n"); return() }
  for (col in cols) {
    if (col %in% colnames(df)) cat(sprintf("  %-20s %-28s = %s\n", name, col, format(df[gene, col, drop=TRUE], digits=4)))
  }
}
show_row("DODR", res_dodr, "meta.p.val.BH")
show_row("LimoRhyde", res_limo, "p.overall_diff")
show_row("circacompare", res_cc, c("p.value_diff_amp","p.value_diff_phase"))
show_row("diffcircadian", res_dcc, c("p.value_diff_amp","p.value_diff_phase"))
show_row("DiffcircaPipeline", res_dcp$full_merged, c("p.value_diff_R2","p.value_diff_all_parameter"))

cat("\n==== Computing meta p-value (run_meta_p, Kost's method) ====\n")
meta_p <- run_meta_p(selected_gene = gene, input_data = input_data, results_list = results_list)
cat(sprintf("\nMeta p-value for %s = %s\n", gene, format(meta_p, digits = 6)))
cat(sprintf("Screenshot value                = 9.08e-06\n"))

saveRDS(results_list, "verify_results_list.rds")

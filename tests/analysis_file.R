# Run from the repository root: Rscript tests/analysis_file.R
source("methods/batch_runner.R")
source("methods/analysis_file.R")

local({
  path <- tempfile(fileext = ".diffrhy.json")
  on.exit(unlink(path))

  data <- data.frame(Gene = c("001", "测试基因"), control_CT0 = c(NA_real_, 1.25),
                     treatment_CT0 = c(2L, 1L))
  table <- data.frame(gene_id = data$Gene, score = c(1.123456789012345e-32, NaN),
                      other = c(Inf, -Inf), pass = c(TRUE, NA))
  categorized <- function(key) {
    transform_category(setNames(list(table, data.frame(Arrhy = 1L, RhyI = 1L)), c(key, "category")))
  }
  results <- list(DODR = table, LimoRhyde = table, diffcircadian = table,
                  circacompare = table[0, ], DiffcircaPipeline = categorized("full_merged"),
                  compareRhythms = categorized("results"), dryR = categorized("results"))
  meta <- data.frame(gene_id = data$Gene, meta_pvalue = c(0.03, NA_real_))
  mesor <- data.frame(gene_id = data$Gene, meta_pvalue_mesor = c(0.05, NA_real_))
  write_analysis_file(path, data, results, 24, meta, mesor)
  restored <- read_analysis_file(path)
  stopifnot(restored$period == 24, identical(restored$data, data),
            isTRUE(all.equal(restored$results, results, tolerance = 1e-14)), identical(restored$meta, meta),
            identical(restored$meta_mesor, mesor))
  stopifnot(identical(restored$batch_outcomes, list()))

  batch <- list(dryR = list(status = "completed"),
                compareRhythms = list(status = "failed", detail = "Test failure"),
                DiffcircaPipeline = list(status = "running"),
                diffcircadian = list(status = "queued"))
  write_analysis_file(path, data, results["dryR"], 24, batch_outcomes = batch)
  restored <- read_analysis_file(path)
  stopifnot(identical(names(restored$results), "dryR"),
            identical(restored$batch_outcomes$compareRhythms, batch$compareRhythms),
            identical(restored$batch_outcomes$DiffcircaPipeline$status, "skipped"),
            identical(restored$batch_outcomes$diffcircadian$status, "skipped"),
            identical(batch_method_status("compareRhythms", restored$batch_outcomes, FALSE), "Failed"),
            grepl("1 of 4 selected methods succeeded", batch_outcome_summary(restored$batch_outcomes), fixed = TRUE))

  invalid <- function(text) {
    writeLines(text, path)
    stopifnot(inherits(try(read_analysis_file(path), silent = TRUE), "try-error"))
  }
  invalid("{")
  invalid('{"format":"DiffRhyShiny analysis","version":99}')
  invalid('{"format":"DiffRhyShiny analysis","version":1,"period":24,"expression":{}}')
})

cat("Analysis file round-trip and invalid-file checks passed.\n")
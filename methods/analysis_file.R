# A versioned, data-only JSON format. Never deserialize R objects from uploads.
analysis_file_limit <- 50 * 1024^2
analysis_table_keys <- c(DiffcircaPipeline = "full_merged", compareRhythms = "results", dryR = "results")

pack_analysis_table <- function(table) {
  if (is.null(table)) return(NULL)
  stopifnot(is.data.frame(table))
  list(columns = unname(Map(function(name, values) {
    if (is.factor(values)) values <- as.character(values)
    kind <- typeof(values)
    stopifnot(kind %in% c("logical", "integer", "double", "character"), is.null(dim(values)))
    if (kind == "double" && any(is.infinite(values) | is.nan(values))) {
      special <- which(is.infinite(values) | is.nan(values))
      encoded <- as.list(values)
      encoded[special] <- as.list(as.character(values[special]))
      values <- lapply(encoded, jsonlite::unbox)
    }
    list(name = jsonlite::unbox(name), type = jsonlite::unbox(kind), values = unname(values))
  }, names(table), as.list(table))))
}

unpack_analysis_table <- function(table, required = character()) {
  columns <- table$columns
  if (!is.list(columns) || !is.null(names(columns)) || !length(columns)) stop("Invalid table columns.")
  column_name <- function(column) {
    if (!is.character(column$name) || length(column$name) != 1L || !nzchar(column$name)) stop("Invalid column name.")
    column$name
  }
  names <- vapply(columns, column_name, character(1))
  if (!all(required %in% names) || anyDuplicated(names)) stop("Missing or duplicate table columns.")
  data <- lapply(columns, function(column) {
    kind <- column$type
    values <- column$values
    if (!is.list(values) || !is.null(names(values)) || length(kind) != 1L ||
        !is.character(kind) || !kind %in% c("logical", "integer", "double", "character")) stop("Invalid column type.")
    template <- vector(kind, 1L)
    vapply(values, function(value) {
      if (is.null(value)) return(as(NA, kind))
      if (length(value) != 1L || !is.atomic(value) || is.object(value) || is.na(value)) stop("Invalid cell value.")
      valid <- switch(kind, logical = is.logical(value), character = is.character(value),
                      integer = is.numeric(value) && abs(value) <= .Machine$integer.max && value == trunc(value),
                      double = is.numeric(value) || (is.character(value) && value %in% c("Inf", "-Inf", "NaN")))
      if (!valid) stop("Invalid cell value.")
      if (kind == "double") return(as.double(value))
      if (kind == "integer") return(as.integer(value))
      value
    }, template, USE.NAMES = FALSE)
  })
  if (length(unique(lengths(data))) != 1L) stop("Table columns have different lengths.")
  structure(setNames(data, names), row.names = seq_along(data[[1L]]), class = "data.frame")
}

write_analysis_file <- function(path, data, results, period, meta = NULL, meta_mesor = NULL,
                                batch_outcomes = list()) {
  packed <- lapply(names(results), function(method) {
    if (!method %in% names(method_loader_specs)) stop("Unknown analysis method.")
    result <- results[[method]]
    key <- analysis_table_keys[method][[1L]]
    if (is.na(key)) return(list(table = pack_analysis_table(result)))
    list(table = pack_analysis_table(result[[key]]),
         category = if (length(result$category)) pack_analysis_table(result$category))
  })
  archive <- list(format = jsonlite::unbox("DiffRhyShiny analysis"), version = jsonlite::unbox(1L), period = jsonlite::unbox(period),
                  expression = pack_analysis_table(data), methods = setNames(packed, names(results)),
                  meta = pack_analysis_table(meta), meta_mesor = pack_analysis_table(meta_mesor))
  if (length(batch_outcomes)) {
    archive$batch_outcomes <- lapply(batch_outcomes, function(entry) {
      # A manual download during a run cannot resume queued or in-flight work.
      if (entry$status %in% c("queued", "running")) entry$status <- "skipped"
      lapply(entry, jsonlite::unbox)
    })
  }
  jsonlite::write_json(archive, path, auto_unbox = FALSE, digits = NA, na = "null", null = "null",
                       force = TRUE)
}

read_analysis_file <- function(path) {
  size <- file.info(path)$size
  if (is.na(size) || size == 0 || size > analysis_file_limit) stop("The analysis file must be between 1 byte and 50 MB.")
  file <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  if (!is.list(file) || !identical(file$format, "DiffRhyShiny analysis") ||
      !identical(file$version, 1L)) stop("Not a supported DiffRhyShiny analysis file.")
  period <- file$period
  if (!is.numeric(period) || length(period) != 1L || !is.finite(period) || period <= 0) stop("Invalid analysis period.")

  data <- unpack_analysis_table(file$expression)
  genes <- as.character(data[[1L]])
  if (ncol(data) < 2L || !length(genes) || anyNA(genes) || any(!nzchar(genes)) || anyDuplicated(genes) ||
      !all(vapply(data[-1L], is.numeric, logical(1)))) stop("Invalid expression data in the analysis file.")
  methods <- names(file$methods)
  if (!is.list(file$methods) || !length(methods) || anyDuplicated(methods) ||
      !all(methods %in% names(method_loader_specs))) stop("Invalid or missing analysis methods.")
  results <- lapply(methods, function(method) {
    entry <- file$methods[[method]]
    table <- unpack_analysis_table(entry$table, "gene_id")
    key <- analysis_table_keys[method][[1L]]
    if (is.na(key)) return(table)
    result <- setNames(list(table), key)
    if (!is.null(entry$category)) {
      category <- unpack_analysis_table(entry$category)
      if (nrow(category) != 1L || !all(vapply(category, function(x) is.numeric(x) && is.finite(x) && x >= 0, logical(1)))) {
        stop("Invalid classification counts.")
      }
      result$category <- category
      result <- transform_category(result)
    }
    result
  })
  batch_outcomes <- file$batch_outcomes
  if (is.null(batch_outcomes)) batch_outcomes <- list()
  if (!is.list(batch_outcomes) || (length(batch_outcomes) && is.null(names(batch_outcomes))) ||
      anyDuplicated(names(batch_outcomes)) || !all(names(batch_outcomes) %in% names(batch_method_labels))) {
    stop("Invalid batch outcomes.")
  }
  for (method in names(batch_outcomes)) {
    entry <- batch_outcomes[[method]]
    if (!is.list(entry) || !is.character(entry$status) || length(entry$status) != 1L ||
        !entry$status %in% c("completed", "failed", "skipped") ||
        (entry$status == "completed" && !method %in% methods) ||
        (!is.null(entry$detail) && (!is.character(entry$detail) || length(entry$detail) != 1L))) {
      stop("Invalid method outcome.")
    }
  }
  list(data = data, period = period, results = setNames(results, methods), batch_outcomes = batch_outcomes,
       meta = if (!is.null(file$meta)) unpack_analysis_table(file$meta, c("gene_id", "meta_pvalue")),
       meta_mesor = if (!is.null(file$meta_mesor)) unpack_analysis_table(file$meta_mesor, c("gene_id", "meta_pvalue_mesor")))
}
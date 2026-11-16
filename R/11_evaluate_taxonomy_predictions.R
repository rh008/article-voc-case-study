# Compare blind human taxonomy labels with model predictions.
#
# Defaults evaluate the adjudicated v0.1 labels:
#   Rscript R/11_evaluate_taxonomy_predictions.R
#
# Reuse the same evaluator for another iteration:
#   Rscript R/11_evaluate_taxonomy_predictions.R \
#     HUMAN_LABELS.csv MODEL_OUTPUT.csv TAXONOMY.csv OUTPUT_DIRECTORY

stopifnot(file.exists("Article_VoC.Rproj"))

args <- commandArgs(trailingOnly = TRUE)
human_path <- if (length(args) >= 1L) args[[1]] else file.path(
  "data", "working", "taxonomy_evaluation_human_labels_adjudicated.csv"
)
model_path <- if (length(args) >= 2L) args[[2]] else file.path(
  "data", "working", "taxonomy_evaluation_model_output.csv"
)
taxonomy_path <- if (length(args) >= 3L) args[[3]] else file.path(
  "data", "working", "taxonomy_v0_1.csv"
)
output_dir <- if (length(args) >= 4L) args[[4]] else file.path(
  "outputs", "taxonomy_evaluation_v0_1", "adjudicated"
)

read_character_csv <- function(path) {
  read.csv(
    path,
    colClasses = "character",
    stringsAsFactors = FALSE,
    na.strings = "",
    fileEncoding = "UTF-8",
    check.names = FALSE
  )
}

split_labels <- function(x) {
  if (is.na(x) || trimws(x) == "") return(character())
  sort(unique(trimws(strsplit(x, ";", fixed = TRUE)[[1]])))
}

safe_ratio <- function(numerator, denominator) {
  if (denominator == 0L) return(NA_real_)
  numerator / denominator
}

f1_score <- function(precision, recall) {
  if (
    is.na(precision) || is.na(recall) ||
      (precision + recall) == 0
  ) return(NA_real_)
  2 * precision * recall / (precision + recall)
}

set_text <- function(x) paste(x, collapse = "; ")

stopifnot(all(file.exists(c(human_path, model_path, taxonomy_path))))
human <- read_character_csv(human_path)
model <- read_character_csv(model_path)
taxonomy <- read_character_csv(taxonomy_path)

required_human <- c(
  "journey_candidate_id", "feedback_id", "human_label_ids",
  "human_unknown_or_gap"
)
required_model <- c("feedback_id", "label_ids", "unknown_or_gap")
required_taxonomy <- c(
  "Concept ID", "Provisional parent category",
  "Provisional subcategory / leaf label", "Change needed?"
)
stopifnot(all(required_human %in% names(human)))
stopifnot(all(required_model %in% names(model)))
stopifnot(all(required_taxonomy %in% names(taxonomy)))
stopifnot(!anyDuplicated(human$feedback_id))
stopifnot(!anyDuplicated(model$feedback_id))
stopifnot(setequal(human$feedback_id, model$feedback_id))
stopifnot(all(tolower(human$human_unknown_or_gap) %in% c("yes", "no")))
stopifnot(all(tolower(model$unknown_or_gap) %in% c("yes", "no")))

active_taxonomy <- taxonomy[
  taxonomy[["Change needed?"]] != "Defer",
  ,
  drop = FALSE
]
active_ids <- active_taxonomy[["Concept ID"]]
stopifnot(!anyDuplicated(active_ids))

model <- model[match(human$feedback_id, model$feedback_id), , drop = FALSE]
comparison <- cbind(
  human,
  model[setdiff(names(model), "feedback_id")],
  stringsAsFactors = FALSE
)

human_sets <- lapply(comparison$human_label_ids, split_labels)
model_sets <- lapply(comparison$label_ids, split_labels)
assigned_ids <- unique(c(unlist(human_sets), unlist(model_sets)))
stopifnot(all(assigned_ids %in% active_ids))

per_label <- do.call(
  rbind,
  lapply(
    active_ids,
    function(label) {
      human_has <- vapply(human_sets, function(x) label %in% x, logical(1))
      model_has <- vapply(model_sets, function(x) label %in% x, logical(1))
      tp <- sum(human_has & model_has)
      fp <- sum(!human_has & model_has)
      fn <- sum(human_has & !model_has)
      precision <- safe_ratio(tp, tp + fp)
      recall <- safe_ratio(tp, tp + fn)
      data.frame(
        label_id = label,
        parent_category = active_taxonomy[
          match(label, active_ids), "Provisional parent category"
        ],
        leaf_label = active_taxonomy[
          match(label, active_ids), "Provisional subcategory / leaf label"
        ],
        human_support = sum(human_has),
        model_support = sum(model_has),
        true_positive = tp,
        false_positive = fp,
        false_negative = fn,
        precision = precision,
        recall = recall,
        f1 = f1_score(precision, recall),
        stringsAsFactors = FALSE
      )
    }
  )
)

tp <- sum(per_label$true_positive)
fp <- sum(per_label$false_positive)
fn <- sum(per_label$false_negative)
micro_precision <- safe_ratio(tp, tp + fp)
micro_recall <- safe_ratio(tp, tp + fn)
micro_f1 <- f1_score(micro_precision, micro_recall)

comparison$human_label_ids_normalized <- vapply(
  human_sets, set_text, character(1)
)
comparison$model_label_ids_normalized <- vapply(
  model_sets, set_text, character(1)
)
comparison$exact_label_set_match <- comparison$human_label_ids_normalized ==
  comparison$model_label_ids_normalized
comparison$jaccard_similarity <- vapply(
  seq_len(nrow(comparison)),
  function(i) {
    union_set <- union(human_sets[[i]], model_sets[[i]])
    if (length(union_set) == 0L) return(1)
    length(intersect(human_sets[[i]], model_sets[[i]])) / length(union_set)
  },
  numeric(1)
)
comparison$unknown_gap_match <- tolower(comparison$human_unknown_or_gap) ==
  tolower(comparison$unknown_or_gap)

summary <- data.frame(
  metric = c(
    "records",
    "journey_groups",
    "active_taxonomy_labels",
    "exact_label_set_accuracy",
    "mean_jaccard_similarity",
    "micro_precision",
    "micro_recall",
    "micro_f1",
    "human_active_label_coverage",
    "model_active_label_coverage",
    "human_unknown_gap_rate",
    "model_unknown_gap_rate",
    "unknown_gap_agreement",
    "human_multilabel_rate",
    "model_multilabel_rate",
    "human_mean_labels_per_record",
    "model_mean_labels_per_record"
  ),
  value = c(
    nrow(comparison),
    length(unique(comparison$journey_candidate_id)),
    length(active_ids),
    mean(comparison$exact_label_set_match),
    mean(comparison$jaccard_similarity),
    micro_precision,
    micro_recall,
    micro_f1,
    mean(lengths(human_sets) > 0L),
    mean(lengths(model_sets) > 0L),
    mean(tolower(comparison$human_unknown_or_gap) == "yes"),
    mean(tolower(comparison$unknown_or_gap) == "yes"),
    mean(comparison$unknown_gap_match),
    mean(lengths(human_sets) > 1L),
    mean(lengths(model_sets) > 1L),
    mean(lengths(human_sets)),
    mean(lengths(model_sets))
  ),
  stringsAsFactors = FALSE
)

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
write.csv(
  summary,
  file.path(output_dir, "metrics_summary.csv"),
  row.names = FALSE,
  na = ""
)
write.csv(
  per_label,
  file.path(output_dir, "per_label_metrics.csv"),
  row.names = FALSE,
  na = ""
)
write.csv(
  comparison,
  file.path(output_dir, "record_comparison.csv"),
  row.names = FALSE,
  na = ""
)

cat("Taxonomy evaluation complete.\n")
cat("Human labels:", human_path, "\n")
cat("Model output:", model_path, "\n")
cat("Taxonomy:", taxonomy_path, "\n")
cat("Output:", output_dir, "\n")
print(summary, row.names = FALSE)

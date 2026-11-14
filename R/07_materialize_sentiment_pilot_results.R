# Materialize and validate the first exploratory global-sentiment pilot run.
#
# Run from the project root:
#   Rscript R/07_materialize_sentiment_pilot_results.R
#
# The classifications below were generated in an interactive Codex GPT-5
# session using prompts/sentiment_global_v1.md. This script does not call an
# external model or paid service. It validates and saves the recorded outputs.
# It does not read data/future, modify data/raw, or use ratings.

stopifnot(file.exists("Article_VoC.Rproj"))

sample_path <- file.path("data", "working", "sentiment_pilot_sample.csv")
prompt_path <- file.path("prompts", "sentiment_global_v1.md")
human_labels_path <- file.path("data", "working", "sentiment_pilot_human_labels.csv")
output_path <- file.path("data", "working", "sentiment_pilot_model_output.csv")
stopifnot(file.exists(sample_path), file.exists(prompt_path))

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

is_present <- function(x) !is.na(x) & trimws(x) != ""

sample_input <- read_character_csv(sample_path)
stopifnot(nrow(sample_input) == 10L)
stopifnot(!anyDuplicated(sample_input$feedback_id))
stopifnot(all(is_present(sample_input$text)))
stopifnot(!any(c("rating", "rating_scale_max") %in% names(sample_input)))

run_id <- "sentiment_global_pilot_v1_20261112"
prompt_version <- "sentiment_global_v1"
model_name <- "Codex interactive session model (GPT-5)"
model_snapshot <- "not exposed in interactive session"

model_results <- data.frame(
  feedback_id = c(
    "F0012", "F0098", "F0055", "F0015", "F0105",
    "F0026", "F0102", "F0071", "F0029", "F0074"
  ),
  global_sentiment_label = c(
    "mixed", "positive", "negative", "neutral", "negative",
    "positive", "neutral", "mixed", "mixed", "mixed"
  ),
  polarity_score = c(-0.4, 0.9, -0.7, 0.0, -0.4, 0.7, 0.0, -0.6, -0.4, 0.2),
  evidence = c(
    "First slot was cancelled that morning. Second time nobody came. Third crew was great.",
    "Amazing service after I scratched it moving house.",
    "The cushions slide forward constantly.",
    "Please cancel this one, I ordered the bigger version instead.",
    "Tracking said delivered but it was not here. It turned up the next day.",
    "Clear updates, no problems.",
    "Everything arrived together.",
    "The second delivery was on time, but it did not solve anything.",
    "Pickup was on time. Nobody could tell me where the refund was.",
    "Good quality for the price. The sale started a few days after I bought it though."
  ),
  rationale = c(
    "Two explicit delivery failures and praise for the final crew create mixed sentiment; the failures make the score negative-leaning.",
    "The customer strongly praises the service and helpful support without expressing a negative experience.",
    "A persistent product-use problem is clearly unfavorable; uncertainty about usage does not add positive sentiment.",
    "The customer requests cancellation because they prefer a larger version but expresses neither satisfaction nor dissatisfaction.",
    "The customer reports a tracking and delivery failure; the later arrival is a factual resolution rather than explicit praise.",
    "Clear communication and the absence of problems convey a favorable evaluation without strong intensity.",
    "The statement reports a delivery outcome without evaluative language, so a desirable outcome is not treated as sentiment by itself.",
    "An on-time second delivery is favorable, but the unresolved problem is unfavorable and dominates the polarity score.",
    "An on-time pickup is favorable, while the lack of refund information is unfavorable and dominates the polarity score.",
    "The customer praises value and quality but reacts negatively to the later sale timing, producing positive-leaning mixed sentiment."
  ),
  stringsAsFactors = FALSE
)

allowed_labels <- c(
  "positive", "negative", "mixed", "neutral", "insufficient_evidence"
)

stopifnot(nrow(model_results) == nrow(sample_input))
stopifnot(!anyDuplicated(model_results$feedback_id))
stopifnot(setequal(model_results$feedback_id, sample_input$feedback_id))
stopifnot(all(model_results$global_sentiment_label %in% allowed_labels))
stopifnot(all(
  is.na(model_results$polarity_score) |
    (model_results$polarity_score >= -1 & model_results$polarity_score <= 1)
))
stopifnot(all(
  is.na(model_results$polarity_score) |
    abs(model_results$polarity_score * 10 - round(model_results$polarity_score * 10)) < 1e-9
))
stopifnot(all(is_present(model_results$evidence)))
stopifnot(all(is_present(model_results$rationale)))

sample_match <- match(model_results$feedback_id, sample_input$feedback_id)
evidence_is_verbatim <- mapply(
  function(evidence, text) grepl(evidence, text, fixed = TRUE),
  model_results$evidence,
  sample_input$text[sample_match]
)
stopifnot(all(evidence_is_verbatim))

insufficient <- model_results$global_sentiment_label == "insufficient_evidence"
stopifnot(all(is.na(model_results$polarity_score[insufficient])))
stopifnot(all(!is.na(model_results$polarity_score[!insufficient])))

review_status <- "pending_human_review"
if (file.exists(human_labels_path)) {
  human_labels <- read_character_csv(human_labels_path)
  if (
    setequal(human_labels$feedback_id, sample_input$feedback_id) &&
      all(human_labels$review_status == "adjudicated")
  ) {
    review_status <- "human_review_completed"
  }
}

# Restore the original sample order and attach run-level provenance.
model_results <- model_results[match(sample_input$feedback_id, model_results$feedback_id), ]
model_results <- data.frame(
  run_id = run_id,
  prompt_version = prompt_version,
  prompt_md5 = unname(tools::md5sum(prompt_path)),
  model_name = model_name,
  model_snapshot = model_snapshot,
  sample_position = as.integer(sample_input$sample_position),
  feedback_id = model_results$feedback_id,
  global_sentiment_label = model_results$global_sentiment_label,
  polarity_score = model_results$polarity_score,
  evidence = model_results$evidence,
  rationale = model_results$rationale,
  review_status = review_status,
  stringsAsFactors = FALSE
)

write.csv(
  model_results,
  output_path,
  row.names = FALSE,
  na = "",
  fileEncoding = "UTF-8"
)

round_trip <- read_character_csv(output_path)
stopifnot(identical(round_trip$feedback_id, sample_input$feedback_id))
stopifnot(all(round_trip$review_status == review_status))
stopifnot(all(round_trip$prompt_version == prompt_version))
stopifnot(!any(c("rating", "rating_scale_max") %in% names(round_trip)))

cat("Sentiment pilot outputs materialized and validated.\n")
cat("Run ID:", run_id, "\n")
cat("Model:", model_name, "\n")
cat("Prompt version:", prompt_version, "\n")
cat("Records:", nrow(model_results), "\n")
cat("Labels:\n")
print(table(model_results$global_sentiment_label))
cat("Review status:", review_status, "\n")
cat("Output:", output_path, "\n")

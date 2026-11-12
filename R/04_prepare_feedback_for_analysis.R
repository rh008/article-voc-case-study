# Build the analysis feedback table from immutable raw data and explicit human
# data-quality decisions.
#
# Run from the project root:
#   Rscript R/04_prepare_feedback_for_analysis.R
#
# This script reads data/raw/feedback.csv and the decision register in
# data/working. It does not read data/future or modify data/raw.

stopifnot(file.exists("Article_VoC.Rproj"))

raw_path <- file.path("data", "raw", "feedback.csv")
decisions_path <- file.path("data", "working", "feedback_quality_decisions.csv")
output_path <- file.path("data", "working", "feedback_analysis.csv")
stopifnot(file.exists(raw_path), file.exists(decisions_path))

raw_md5_before <- unname(tools::md5sum(raw_path))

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

feedback <- read_character_csv(raw_path)
decisions <- read_character_csv(decisions_path)

required_decision_fields <- c(
  "feedback_id", "include_in_analysis", "decision_type",
  "canonical_feedback_id", "decision_reason", "evidence",
  "decided_by", "decision_date"
)
stopifnot(identical(names(decisions), required_decision_fields))
stopifnot(!anyDuplicated(feedback$feedback_id))
stopifnot(!anyDuplicated(decisions$feedback_id))
stopifnot(all(decisions$feedback_id %in% feedback$feedback_id))
stopifnot(all(decisions$include_in_analysis %in% c("TRUE", "FALSE")))
stopifnot(all(!is.na(decisions$decision_reason) & trimws(decisions$decision_reason) != ""))
stopifnot(all(!is.na(decisions$decided_by) & trimws(decisions$decided_by) != ""))
stopifnot(all(!is.na(as.Date(decisions$decision_date, format = "%Y-%m-%d"))))

excluded <- decisions$include_in_analysis == "FALSE"
excluded_ids <- decisions$feedback_id[excluded]
stopifnot(length(excluded_ids) > 0L)

blank_text_ids <- decisions$feedback_id[
  decisions$decision_type == "exclude_unusable_blank_text"
]
blank_text_rows <- match(blank_text_ids, feedback$feedback_id)
stopifnot(all(is.na(feedback$text[blank_text_rows]) |
                trimws(feedback$text[blank_text_rows]) == ""))

duplicate_decisions <- decisions[decisions$decision_type == "exclude_exact_duplicate", ]
if (nrow(duplicate_decisions)) {
  stopifnot(all(!is.na(duplicate_decisions$canonical_feedback_id)))
  stopifnot(all(duplicate_decisions$canonical_feedback_id %in% feedback$feedback_id))
  stopifnot(!any(duplicate_decisions$canonical_feedback_id %in% excluded_ids))

  comparison_fields <- setdiff(names(feedback), "feedback_id")
  for (i in seq_len(nrow(duplicate_decisions))) {
    duplicate_row <- feedback[
      feedback$feedback_id == duplicate_decisions$feedback_id[i],
      comparison_fields,
      drop = FALSE
    ]
    canonical_row <- feedback[
      feedback$feedback_id == duplicate_decisions$canonical_feedback_id[i],
      comparison_fields,
      drop = FALSE
    ]
    stopifnot(identical(as.list(duplicate_row), as.list(canonical_row)))
  }
}

analysis_feedback <- feedback[!feedback$feedback_id %in% excluded_ids, , drop = FALSE]
stopifnot(nrow(analysis_feedback) == nrow(feedback) - length(excluded_ids))
stopifnot(!any(analysis_feedback$feedback_id %in% excluded_ids))
stopifnot(!anyDuplicated(analysis_feedback$feedback_id))

write.csv(
  analysis_feedback,
  output_path,
  row.names = FALSE,
  na = "",
  fileEncoding = "UTF-8"
)

round_trip <- read_character_csv(output_path)
stopifnot(identical(
  as.list(feedback[!feedback$feedback_id %in% excluded_ids, ]),
  as.list(round_trip)
))
stopifnot(identical(raw_md5_before, unname(tools::md5sum(raw_path))))

cat("Prepared analysis feedback without modifying raw data.\n")
cat("Raw rows:", nrow(feedback), "\n")
cat("Excluded rows:", length(excluded_ids), "\n")
cat("Analysis rows:", nrow(analysis_feedback), "\n")
cat("Excluded IDs:", paste(excluded_ids, collapse = ", "), "\n")
cat("Output:", output_path, "\n")

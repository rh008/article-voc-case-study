# Build or refresh the editable feedback linkage-exceptions ledger.
#
# Run from the project root:
#   Rscript R/05_build_feedback_exceptions_ledger.R
#
# Static evidence is refreshed from immutable raw feedback and the quality
# decision register. Human investigation fields are preserved on rerun.
# The script does not read data/future or modify data/raw.

stopifnot(file.exists("Article_VoC.Rproj"))

raw_path <- file.path("data", "raw", "feedback.csv")
decisions_path <- file.path("data", "working", "feedback_quality_decisions.csv")
ledger_path <- file.path("data", "working", "feedback_data_exceptions.csv")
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
stopifnot(!anyDuplicated(feedback$feedback_id), !anyDuplicated(decisions$feedback_id))

is_blank <- function(x) is.na(x) | trimws(x) == ""
exception_rows <- is_blank(feedback$order_id) | is_blank(feedback$customer_id)
exceptions <- feedback[exception_rows, , drop = FALSE]

decision_match <- match(exceptions$feedback_id, decisions$feedback_id)
missing_order <- is_blank(exceptions$order_id)
missing_customer <- is_blank(exceptions$customer_id)

exception_type <- ifelse(
  missing_order & missing_customer,
  "missing_order_and_customer",
  ifelse(missing_order, "missing_order_only", "missing_customer_only")
)

observed_issue <- ifelse(
  exception_type == "missing_order_and_customer",
  "order_id and customer_id are blank",
  ifelse(exception_type == "missing_order_only", "order_id is blank", "customer_id is blank")
)

attribution_limit <- ifelse(
  exception_type == "missing_order_and_customer",
  "no customer order product journey or cost attribution",
  ifelse(
    exception_type == "missing_order_only",
    "no order product journey or cost attribution",
    "no customer journey attribution"
  )
)

lookup_decision <- function(field, fallback = "unreviewed") {
  value <- decisions[[field]][decision_match]
  value[is.na(decision_match) | is.na(value) | trimws(value) == ""] <- fallback
  value
}

ledger <- data.frame(
  exception_id = paste0("DQ-FEEDBACK-", exceptions$feedback_id),
  feedback_id = exceptions$feedback_id,
  exception_type = exception_type,
  source = exceptions$source,
  source_record_id = exceptions$source_record_id,
  submitted_at = exceptions$submitted_at,
  order_id = exceptions$order_id,
  customer_id = exceptions$customer_id,
  text = exceptions$text,
  observed_issue = observed_issue,
  working_hypothesis = "possible export or upstream linkage issue; cause unverified",
  include_in_analysis = lookup_decision("include_in_analysis"),
  analysis_disposition = lookup_decision("decision_type"),
  decision_reason = lookup_decision("decision_reason", "not yet reviewed"),
  attribution_limit = attribution_limit,
  investigation_status = "open",
  investigation_owner = "",
  investigation_notes = "",
  resolved_order_id = "",
  resolved_customer_id = "",
  resolution = "",
  resolved_at = "",
  stringsAsFactors = FALSE
)

human_fields <- c(
  "investigation_status", "investigation_owner", "investigation_notes",
  "resolved_order_id", "resolved_customer_id", "resolution", "resolved_at"
)

if (file.exists(ledger_path)) {
  previous <- read_character_csv(ledger_path)
  stopifnot(!anyDuplicated(previous$feedback_id))
  previous_match <- match(ledger$feedback_id, previous$feedback_id)
  for (field in human_fields) {
    if (!field %in% names(previous)) next
    preserve <- !is.na(previous_match)
    ledger[[field]][preserve] <- previous[[field]][previous_match[preserve]]
  }
}

write.csv(
  ledger,
  ledger_path,
  row.names = FALSE,
  na = "",
  fileEncoding = "UTF-8"
)

round_trip <- read_character_csv(ledger_path)
stopifnot(nrow(round_trip) == sum(exception_rows))
stopifnot(!anyDuplicated(round_trip$exception_id))
stopifnot(all(round_trip$feedback_id %in% feedback$feedback_id))
stopifnot(identical(raw_md5_before, unname(tools::md5sum(raw_path))))

cat("Feedback linkage-exceptions ledger refreshed without modifying raw data.\n")
cat("Exception records:", nrow(ledger), "\n")
cat("Missing order only:", sum(ledger$exception_type == "missing_order_only"), "\n")
cat("Missing customer only:", sum(ledger$exception_type == "missing_customer_only"), "\n")
cat("Missing order and customer:", sum(ledger$exception_type == "missing_order_and_customer"), "\n")
cat("Output:", ledger_path, "\n")

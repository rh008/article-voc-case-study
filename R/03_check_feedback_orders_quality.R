# Read-only semantic data-quality checks for discovery feedback and orders.
#
# Run from the project root:
#   Rscript R/03_check_feedback_orders_quality.R
#
# The script reads only data/raw/feedback.csv and data/raw/orders.csv. It does
# not read data/future. Results are written under outputs/ for human review.

stopifnot(file.exists("Article_VoC.Rproj"))

input_paths <- c(
  feedback = file.path("data", "raw", "feedback.csv"),
  orders = file.path("data", "raw", "orders.csv")
)
stopifnot(all(file.exists(input_paths)))

output_dir <- file.path("outputs", "data_quality_feedback_orders")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

input_md5_before <- unname(tools::md5sum(input_paths))
names(input_md5_before) <- names(input_paths)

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

feedback <- read_character_csv(input_paths[["feedback"]])
orders <- read_character_csv(input_paths[["orders"]])

is_blank <- function(x) is.na(x) | trimws(x) == ""

display_value <- function(x) {
  x[is.na(x)] <- "<blank>"
  gsub("[\r\n]+", " ", x)
}

strict_date <- function(x) {
  parsed <- suppressWarnings(as.Date(x, format = "%Y-%m-%d"))
  valid_format <- is_blank(x) | (!is.na(parsed) & format(parsed, "%Y-%m-%d") == x)
  list(value = parsed, invalid = !valid_format)
}

strict_numeric <- function(x) {
  parsed <- suppressWarnings(as.numeric(x))
  list(value = parsed, invalid = !is_blank(x) & is.na(parsed))
}

normalize_text <- function(x) {
  x <- tolower(trimws(ifelse(is.na(x), "", x)))
  trimws(gsub("[^[:alnum:]]+", " ", x))
}

collapse_ids <- function(ids) paste(sort(unique(ids)), collapse = " | ")

issue_template <- data.frame(
  classification = character(),
  check_id = character(),
  table = character(),
  record_id = character(),
  related_record_ids = character(),
  field = character(),
  observed_value = character(),
  basis = character(),
  evidence = character(),
  stringsAsFactors = FALSE
)

make_issues <- function(classification, check_id, table, record_id, field,
                        observed_value, basis, evidence,
                        related_record_ids = "") {
  n <- length(record_id)
  if (n == 0L) return(issue_template)
  recycle <- function(x) rep(x, length.out = n)
  data.frame(
    classification = recycle(classification),
    check_id = recycle(check_id),
    table = recycle(table),
    record_id = display_value(recycle(record_id)),
    related_record_ids = display_value(recycle(related_record_ids)),
    field = recycle(field),
    observed_value = display_value(recycle(observed_value)),
    basis = recycle(basis),
    evidence = display_value(recycle(evidence)),
    stringsAsFactors = FALSE
  )
}

feedback_evidence <- function(i, include_order = FALSE) {
  vapply(i, function(k) {
    base <- paste0(
      "source=", display_value(feedback$source[k]),
      "; source_record_id=", display_value(feedback$source_record_id[k]),
      "; submitted_at=", display_value(feedback$submitted_at[k]),
      "; order_id=", display_value(feedback$order_id[k]),
      "; customer_id=", display_value(feedback$customer_id[k]),
      "; rating=", display_value(feedback$rating[k]),
      "/", display_value(feedback$rating_scale_max[k]),
      "; text=\"", display_value(feedback$text[k]), "\""
    )
    if (!include_order) return(base)
    j <- match(feedback$order_id[k], orders$order_id)
    if (is.na(j)) return(paste0(base, "; linked_order=<none>"))
    paste0(
      base,
      "; order_status=", display_value(orders$status[j]),
      "; order_date=", display_value(orders$order_date[j]),
      "; promised_delivery_date=", display_value(orders$promised_delivery_date[j]),
      "; delivered_date=", display_value(orders$delivered_date[j])
    )
  }, character(1))
}

order_evidence <- function(i) {
  paste0(
    "customer_id=", display_value(orders$customer_id[i]),
    "; product_id=", display_value(orders$product_id[i]),
    "; order_date=", display_value(orders$order_date[i]),
    "; promised_delivery_date=", display_value(orders$promised_delivery_date[i]),
    "; delivered_date=", display_value(orders$delivered_date[i]),
    "; status=", display_value(orders$status[i]),
    "; item_subtotal_cad=", display_value(orders$item_subtotal_cad[i]),
    "; discount_cad=", display_value(orders$discount_cad[i]),
    "; delivery_fee_cad=", display_value(orders$delivery_fee_cad[i]),
    "; product_cogs_cad=", display_value(orders$product_cogs_cad[i]),
    "; original_fulfillment_cost_cad=", display_value(orders$original_fulfillment_cost_cad[i]),
    "; currency=", display_value(orders$currency[i])
  )
}

deterministic <- issue_template
review <- issue_template

add_deterministic <- function(rows) {
  deterministic <<- rbind(deterministic, rows)
}

add_review <- function(rows) {
  review <<- rbind(review, rows)
}

# Parsed fields used by several checks.
feedback_date <- strict_date(feedback$submitted_at)
order_date <- strict_date(orders$order_date)
promised_date <- strict_date(orders$promised_delivery_date)
delivered_date <- strict_date(orders$delivered_date)
order_match <- match(feedback$order_id, orders$order_id)
has_order_link <- !is_blank(feedback$order_id)
matched_order <- has_order_link & !is.na(order_match)

order_numeric_fields <- c(
  "item_subtotal_cad", "discount_cad", "delivery_fee_cad",
  "product_cogs_cad", "original_fulfillment_cost_cad"
)
order_numeric <- setNames(lapply(orders[order_numeric_fields], strict_numeric), order_numeric_fields)
rating <- strict_numeric(feedback$rating)
rating_max <- strict_numeric(feedback$rating_scale_max)

# ---------------------------------------------------------------------------
# Deterministic failures: exact rule violations or unusable required content.
# ---------------------------------------------------------------------------

required_feedback <- c("feedback_id", "source", "submitted_at", "text")
for (field in required_feedback) {
  idx <- which(is_blank(feedback[[field]]))
  check_id <- paste0("feedback_missing_", field)
  basis <- if (field == "text") {
    "A blank narrative is unusable for semantic feedback analysis; this does not infer why it is blank."
  } else {
    paste0(field, " is required to identify and interpret an exported feedback row.")
  }
  add_deterministic(make_issues(
    "deterministic_failure", check_id, "feedback", feedback$feedback_id[idx],
    field, feedback[[field]][idx], basis, feedback_evidence(idx)
  ))
}

idx <- which(duplicated(feedback$feedback_id) | duplicated(feedback$feedback_id, fromLast = TRUE))
add_deterministic(make_issues(
  "deterministic_failure", "feedback_duplicate_id", "feedback", feedback$feedback_id[idx],
  "feedback_id", feedback$feedback_id[idx], "feedback_id must be unique.", feedback_evidence(idx),
  related_record_ids = collapse_ids(feedback$feedback_id[idx])
))

idx <- which(duplicated(feedback) | duplicated(feedback, fromLast = TRUE))
add_deterministic(make_issues(
  "deterministic_failure", "feedback_exact_duplicate_row", "feedback", feedback$feedback_id[idx],
  "all_fields", "exact row duplicate", "Exact duplicate rows cannot represent distinct exports without another distinguishing field.",
  feedback_evidence(idx)
))

allowed_sources <- c("product_review", "post_delivery_survey", "customer_care", "claim")
idx <- which(is_blank(feedback$source) | !feedback$source %in% allowed_sources)
add_deterministic(make_issues(
  "deterministic_failure", "feedback_invalid_source", "feedback", feedback$feedback_id[idx],
  "source", feedback$source[idx], paste("Allowed sources:", paste(allowed_sources, collapse = ", ")), feedback_evidence(idx)
))

idx <- which(feedback_date$invalid)
add_deterministic(make_issues(
  "deterministic_failure", "feedback_invalid_submitted_date", "feedback", feedback$feedback_id[idx],
  "submitted_at", feedback$submitted_at[idx], "Nonblank dates must be valid ISO YYYY-MM-DD dates.", feedback_evidence(idx)
))

idx <- which(!is.na(feedback_date$value) & feedback_date$value > as.Date("2026-09-30"))
add_deterministic(make_issues(
  "deterministic_failure", "feedback_after_discovery_cutoff", "feedback", feedback$feedback_id[idx],
  "submitted_at", feedback$submitted_at[idx], "The documented discovery cutoff is 2026-09-30.", feedback_evidence(idx)
))

idx <- which(has_order_link & is.na(order_match))
add_deterministic(make_issues(
  "deterministic_failure", "feedback_order_not_found", "feedback", feedback$feedback_id[idx],
  "order_id", feedback$order_id[idx], "Every nonblank feedback order_id must match orders.order_id.", feedback_evidence(idx)
))

idx <- which(matched_order & !is_blank(feedback$customer_id) &
               feedback$customer_id != orders$customer_id[order_match])
add_deterministic(make_issues(
  "deterministic_failure", "feedback_order_customer_mismatch", "feedback", feedback$feedback_id[idx],
  "customer_id", feedback$customer_id[idx], "A linked feedback customer_id must match the customer_id on its order.",
  feedback_evidence(idx, include_order = TRUE)
))

idx <- which(matched_order & !is.na(feedback_date$value) &
               !is.na(order_date$value[order_match]) &
               feedback_date$value < order_date$value[order_match])
add_deterministic(make_issues(
  "deterministic_failure", "feedback_submitted_before_order", "feedback", feedback$feedback_id[idx],
  "submitted_at", feedback$submitted_at[idx], "Linked feedback cannot be submitted before the recorded order date without a wrong date or link.",
  feedback_evidence(idx, include_order = TRUE)
))

idx <- which(rating$invalid | rating_max$invalid)
add_deterministic(make_issues(
  "deterministic_failure", "feedback_rating_not_numeric", "feedback", feedback$feedback_id[idx],
  "rating/rating_scale_max", paste(feedback$rating[idx], feedback$rating_scale_max[idx], sep = "/"),
  "Nonblank rating fields must be numeric metadata. Ratings are not used as sentiment labels.", feedback_evidence(idx)
))

idx <- which(xor(is.na(rating$value), is.na(rating_max$value)))
add_deterministic(make_issues(
  "deterministic_failure", "feedback_rating_pair_incomplete", "feedback", feedback$feedback_id[idx],
  "rating/rating_scale_max", paste(feedback$rating[idx], feedback$rating_scale_max[idx], sep = "/"),
  "rating and rating_scale_max must either both be present or both be blank.", feedback_evidence(idx)
))

idx <- which(!is.na(rating$value) & !is.na(rating_max$value) &
               (rating$value < 0 | rating_max$value <= 0 | rating$value > rating_max$value))
add_deterministic(make_issues(
  "deterministic_failure", "feedback_rating_out_of_range", "feedback", feedback$feedback_id[idx],
  "rating/rating_scale_max", paste(feedback$rating[idx], feedback$rating_scale_max[idx], sep = "/"),
  "A numeric rating must be between 0 and its positive scale maximum. This is a range check, not sentiment inference.",
  feedback_evidence(idx)
))

idx <- which(feedback$source == "product_review" & is.na(rating$value))
add_deterministic(make_issues(
  "deterministic_failure", "product_review_missing_rating", "feedback", feedback$feedback_id[idx],
  "rating", feedback$rating[idx], "The data guide defines ratings as review metadata and unrated sources as blank.", feedback_evidence(idx)
))

idx <- which(feedback$source != "product_review" & !is.na(rating$value))
add_deterministic(make_issues(
  "deterministic_failure", "rating_on_unrated_source", "feedback", feedback$feedback_id[idx],
  "rating", feedback$rating[idx], "The data guide defines non-review sources as unrated. This does not interpret rating sentiment.", feedback_evidence(idx)
))

required_orders <- c(
  "order_id", "customer_id", "product_id", "order_date", "promised_delivery_date",
  "status", order_numeric_fields, "currency"
)
for (field in required_orders) {
  idx <- which(is_blank(orders[[field]]))
  add_deterministic(make_issues(
    "deterministic_failure", paste0("order_missing_", field), "orders", orders$order_id[idx],
    field, orders[[field]][idx], paste0(field, " is required for the recorded order grain and supplied accounting fields."),
    order_evidence(idx)
  ))
}

idx <- which(duplicated(orders$order_id) | duplicated(orders$order_id, fromLast = TRUE))
add_deterministic(make_issues(
  "deterministic_failure", "order_duplicate_id", "orders", orders$order_id[idx],
  "order_id", orders$order_id[idx], "order_id must be unique.", order_evidence(idx),
  related_record_ids = collapse_ids(orders$order_id[idx])
))

idx <- which(duplicated(orders) | duplicated(orders, fromLast = TRUE))
add_deterministic(make_issues(
  "deterministic_failure", "order_exact_duplicate_row", "orders", orders$order_id[idx],
  "all_fields", "exact row duplicate", "Exact duplicate order rows conflict with one-row-per-order grain.", order_evidence(idx)
))

allowed_statuses <- c("delivered", "returned", "cancelled")
idx <- which(is_blank(orders$status) | !orders$status %in% allowed_statuses)
add_deterministic(make_issues(
  "deterministic_failure", "order_invalid_status", "orders", orders$order_id[idx],
  "status", orders$status[idx], paste("Allowed statuses:", paste(allowed_statuses, collapse = ", ")), order_evidence(idx)
))

for (field in c("order_date", "promised_delivery_date", "delivered_date")) {
  parsed <- switch(field,
    order_date = order_date,
    promised_delivery_date = promised_date,
    delivered_date = delivered_date
  )
  idx <- which(parsed$invalid)
  add_deterministic(make_issues(
    "deterministic_failure", paste0("order_invalid_", field), "orders", orders$order_id[idx],
    field, orders[[field]][idx], "Nonblank dates must be valid ISO YYYY-MM-DD dates.", order_evidence(idx)
  ))
}

idx <- which(!is.na(order_date$value) & !is.na(promised_date$value) & promised_date$value < order_date$value)
add_deterministic(make_issues(
  "deterministic_failure", "order_promised_before_order", "orders", orders$order_id[idx],
  "promised_delivery_date", orders$promised_delivery_date[idx], "promised_delivery_date cannot precede order_date.", order_evidence(idx)
))

idx <- which(!is.na(order_date$value) & !is.na(delivered_date$value) & delivered_date$value < order_date$value)
add_deterministic(make_issues(
  "deterministic_failure", "order_delivered_before_order", "orders", orders$order_id[idx],
  "delivered_date", orders$delivered_date[idx], "delivered_date cannot precede order_date.", order_evidence(idx)
))

idx <- which(orders$status %in% c("delivered", "returned") & is_blank(orders$delivered_date))
add_deterministic(make_issues(
  "deterministic_failure", "order_completed_status_missing_delivery_date", "orders", orders$order_id[idx],
  "delivered_date", orders$delivered_date[idx], "Delivered and returned orders require a recorded delivered_date in this extract.", order_evidence(idx)
))

idx <- which(orders$status == "cancelled" & !is_blank(orders$delivered_date))
add_deterministic(make_issues(
  "deterministic_failure", "cancelled_order_has_delivery_date", "orders", orders$order_id[idx],
  "delivered_date", orders$delivered_date[idx], "The documented cancelled orders are cancelled before shipping and should have no delivered_date.", order_evidence(idx)
))

for (field in order_numeric_fields) {
  parsed <- order_numeric[[field]]
  idx <- which(parsed$invalid)
  add_deterministic(make_issues(
    "deterministic_failure", paste0("order_non_numeric_", field), "orders", orders$order_id[idx],
    field, orders[[field]][idx], "Nonblank monetary fields must be numeric.", order_evidence(idx)
  ))
  idx <- which(!is.na(parsed$value) & parsed$value < 0)
  add_deterministic(make_issues(
    "deterministic_failure", paste0("order_negative_", field), "orders", orders$order_id[idx],
    field, orders[[field]][idx], "Order monetary fields are stored as nonnegative magnitudes.", order_evidence(idx)
  ))
}

idx <- which(order_numeric$discount_cad$value > order_numeric$item_subtotal_cad$value)
add_deterministic(make_issues(
  "deterministic_failure", "order_discount_exceeds_subtotal", "orders", orders$order_id[idx],
  "discount_cad", orders$discount_cad[idx], "Booked discount cannot exceed booked item subtotal without an undocumented convention.", order_evidence(idx)
))

idx <- which(!is_blank(orders$currency) & orders$currency != "CAD")
add_deterministic(make_issues(
  "deterministic_failure", "order_currency_not_cad", "orders", orders$order_id[idx],
  "currency", orders$currency[idx], "The discovery data guide defines all order currency as CAD.", order_evidence(idx)
))

idx <- which(orders$status == "cancelled" &
               (order_numeric$product_cogs_cad$value != 0 |
                  order_numeric$original_fulfillment_cost_cad$value != 0))
add_deterministic(make_issues(
  "deterministic_failure", "cancelled_order_has_fulfillment_cost", "orders", orders$order_id[idx],
  "product_cogs_cad/original_fulfillment_cost_cad",
  paste(orders$product_cogs_cad[idx], orders$original_fulfillment_cost_cad[idx], sep = "/"),
  "The cost notes define cancelled-before-shipping orders as having zero COGS and fulfillment cost.", order_evidence(idx)
))

# ---------------------------------------------------------------------------
# Review flags: plausible ambiguity or incomplete context, not proven errors.
# ---------------------------------------------------------------------------

idx <- which(is_blank(feedback$order_id))
add_review(make_issues(
  "judgment_review", "feedback_missing_order_link", "feedback", feedback$feedback_id[idx],
  "order_id", feedback$order_id[idx],
  "Blank order links are allowed, but they limit journey, chronology, product, and cost linkage. Do not invent a match.",
  feedback_evidence(idx)
))

idx <- which(is_blank(feedback$customer_id))
add_review(make_issues(
  "judgment_review", "feedback_missing_customer_link", "feedback", feedback$feedback_id[idx],
  "customer_id", feedback$customer_id[idx],
  "Blank customer links are allowed, but they limit journey-level review. Do not infer identity from narrative text.",
  feedback_evidence(idx)
))

# Same source record, order, date, source, and normalized text: strong duplicate
# candidate, but retained as review because repeated exports are documented as possible.
normalized_feedback_text <- normalize_text(feedback$text)
duplicate_export_key <- paste(
  feedback$source, feedback$source_record_id, feedback$submitted_at,
  feedback$order_id, normalized_feedback_text, sep = "\u001f"
)
duplicate_export_idx <- which(
  !is_blank(feedback$source_record_id) &
    (duplicated(duplicate_export_key) | duplicated(duplicate_export_key, fromLast = TRUE))
)
if (length(duplicate_export_idx)) {
  for (key in unique(duplicate_export_key[duplicate_export_idx])) {
    group_idx <- which(duplicate_export_key == key)
    ids <- collapse_ids(feedback$feedback_id[group_idx])
    add_review(make_issues(
      "judgment_review", "possible_duplicate_export", "feedback", feedback$feedback_id[group_idx],
      "source_record_id/order_id/submitted_at/text", feedback$source_record_id[group_idx],
      "The same source record, order, date, source, and normalized text recur. Confirm export logic before deduplicating.",
      feedback_evidence(group_idx), related_record_ids = ids
    ))
  }
}

# Exact normalized text reused across different source records may be templated
# language rather than duplication. Keep every record and ask for human review.
text_groups <- split(seq_len(nrow(feedback)), normalized_feedback_text)
for (group_idx in text_groups) {
  group_idx <- group_idx[normalized_feedback_text[group_idx] != ""]
  if (length(group_idx) < 2L) next
  source_ids <- unique(feedback$source_record_id[group_idx])
  source_ids <- source_ids[!is_blank(source_ids)]
  if (length(source_ids) < 2L) next
  ids <- collapse_ids(feedback$feedback_id[group_idx])
  add_review(make_issues(
    "judgment_review", "reused_exact_text_across_source_records", "feedback", feedback$feedback_id[group_idx],
    "text", feedback$text[group_idx],
    "Exact normalized text appears under different source_record_id values. It may be boilerplate, sparse genuine feedback, or duplication.",
    feedback_evidence(group_idx), related_record_ids = ids
  ))
}

idx <- which(matched_order & feedback$source == "product_review" & orders$status[order_match] == "cancelled")
add_review(make_issues(
  "judgment_review", "product_review_linked_to_cancelled_order", "feedback", feedback$feedback_id[idx],
  "source/order_status", paste(feedback$source[idx], orders$status[order_match[idx]], sep = "/"),
  "The data guide says a review export may mention a cancelled order; source does not prove product use. Review context without treating rating as sentiment truth.",
  feedback_evidence(idx, include_order = TRUE)
))

idx <- which(matched_order & feedback$source %in% c("product_review", "post_delivery_survey") &
               !is.na(feedback_date$value) & !is.na(delivered_date$value[order_match]) &
               feedback_date$value < delivered_date$value[order_match])
add_review(make_issues(
  "judgment_review", "review_or_survey_before_recorded_delivery", "feedback", feedback$feedback_id[idx],
  "submitted_at/delivered_date", paste(feedback$submitted_at[idx], orders$delivered_date[order_match[idx]], sep = "/"),
  "Review or post-delivery survey predates the linked delivered_date. Confirm source timing or linkage.",
  feedback_evidence(idx, include_order = TRUE)
))

delivery_disruption_pattern <- paste0(
  "reschedul|missed[[:space:]]+(delivery[[:space:]]+)?(appointment|slot)|",
  "nobody[[:space:]]+came|first[[:space:]]+slot[[:space:]]+was[[:space:]]+cancelled|",
  "second[[:space:]]+time[[:space:]]+nobody[[:space:]]+came"
)
idx <- which(
  matched_order & grepl(delivery_disruption_pattern, normalized_feedback_text, perl = TRUE) &
    orders$status[order_match] == "delivered" &
    !is.na(promised_date$value[order_match]) & !is.na(delivered_date$value[order_match]) &
    delivered_date$value[order_match] == promised_date$value[order_match]
)
add_review(make_issues(
  "judgment_review", "narrative_delivery_disruption_vs_on_time_dates", "feedback", feedback$feedback_id[idx],
  "text/promised_delivery_date/delivered_date",
  paste(feedback$text[idx], orders$promised_delivery_date[order_match[idx]], orders$delivered_date[order_match[idx]], sep = " | "),
  "Narrative describes a missed, cancelled, or rescheduled delivery attempt while the only structured dates are equal. This may reflect missing event history, not a false narrative.",
  feedback_evidence(idx, include_order = TRUE)
))

estimate_change_pattern <- "estimate[[:space:]]+(moved|changed)|shipment[[:space:]]+estimate[[:space:]]+changed"
idx <- which(matched_order & grepl(estimate_change_pattern, normalized_feedback_text, perl = TRUE))
add_review(make_issues(
  "judgment_review", "narrative_estimate_change_not_represented", "feedback", feedback$feedback_id[idx],
  "text/promised_delivery_date", paste(feedback$text[idx], orders$promised_delivery_date[order_match[idx]], sep = " | "),
  "Narrative refers to a changed estimate, but orders contains only one promised_delivery_date. Earlier promises cannot be verified from these two tables.",
  feedback_evidence(idx, include_order = TRUE)
))

idx <- which(grepl("different[[:space:]]+shop", normalized_feedback_text, perl = TRUE))
add_review(make_issues(
  "judgment_review", "narrative_possible_external_purchase", "feedback", feedback$feedback_id[idx],
  "source/text", paste(feedback$source[idx], feedback$text[idx], sep = " | "),
  "Narrative explicitly refers to a purchase from a different shop. Confirm whether it belongs in this feedback export.",
  feedback_evidence(idx)
))

idx <- which(normalized_feedback_text %in% c("n a", "na", "none", "not applicable"))
add_review(make_issues(
  "judgment_review", "feedback_low_information_sentinel_text", "feedback", feedback$feedback_id[idx],
  "text", feedback$text[idx], "Sentinel-like text is nonblank but may not contain classifiable customer feedback.", feedback_evidence(idx)
))

use_unclear_pattern <- "have[[:space:]]+not[[:space:]]+opened|haven.t[[:space:]]+opened|not[[:space:]]+opened[[:space:]]+the[[:space:]]+box"
idx <- which(feedback$source == "product_review" & grepl(use_unclear_pattern, normalized_feedback_text, perl = TRUE))
add_review(make_issues(
  "judgment_review", "product_review_without_confirmed_product_use", "feedback", feedback$feedback_id[idx],
  "source/text", paste(feedback$source[idx], feedback$text[idx], sep = " | "),
  "The narrative says the box has not been opened. A product_review source is not proof that the product was used.", feedback_evidence(idx)
))

# Possible order duplicates use a conservative fingerprint. A match is a review
# candidate because a customer can legitimately place two identical orders.
order_fingerprint_fields <- c(
  "customer_id", "product_id", "order_date", "item_subtotal_cad",
  "discount_cad", "delivery_fee_cad"
)
order_fingerprint <- do.call(paste, c(orders[order_fingerprint_fields], sep = "\u001f"))
idx <- which(duplicated(order_fingerprint) | duplicated(order_fingerprint, fromLast = TRUE))
if (length(idx)) {
  for (key in unique(order_fingerprint[idx])) {
    group_idx <- which(order_fingerprint == key)
    ids <- collapse_ids(orders$order_id[group_idx])
    add_review(make_issues(
      "judgment_review", "possible_duplicate_order_fingerprint", "orders", orders$order_id[group_idx],
      paste(order_fingerprint_fields, collapse = "/"), key,
      "Customer, product, order date, and booked amounts match. Confirm whether these are separate orders before deduplicating.",
      order_evidence(group_idx), related_record_ids = ids
    ))
  }
}

# Contextual missingness summaries preserve the source/status denominator.
missingness_rows <- list()
summarize_missingness <- function(data, table_name, context_field, context_value) {
  subset <- if (context_value == "<all>") {
    rep(TRUE, nrow(data))
  } else {
    !is_blank(data[[context_field]]) & data[[context_field]] == context_value
  }
  n <- sum(subset)
  data.frame(
    table = table_name,
    context_field = context_field,
    context_value = context_value,
    field = names(data),
    row_count = n,
    missing_count = vapply(data, function(x) sum(is_blank(x[subset])), integer(1)),
    missing_pct = if (n == 0L) NA_real_ else vapply(data, function(x) mean(is_blank(x[subset])), numeric(1)),
    stringsAsFactors = FALSE
  )
}

for (context in c("<all>", sort(unique(feedback$source[!is_blank(feedback$source)])))) {
  missingness_rows[[length(missingness_rows) + 1L]] <-
    summarize_missingness(feedback, "feedback", "source", context)
}
for (context in c("<all>", sort(unique(orders$status[!is_blank(orders$status)])))) {
  missingness_rows[[length(missingness_rows) + 1L]] <-
    summarize_missingness(orders, "orders", "status", context)
}
missingness <- do.call(rbind, missingness_rows)

# A compact catalogue includes zero-count checks so a clean result is visible.
catalog <- unique(rbind(
  deterministic[c("classification", "check_id", "table", "basis")],
  review[c("classification", "check_id", "table", "basis")]
))

expected_checks <- data.frame(
  classification = c(
    rep("deterministic_failure", 10),
    rep("judgment_review", 10)
  ),
  check_id = c(
    "feedback_duplicate_id", "feedback_exact_duplicate_row", "feedback_order_not_found",
    "feedback_order_customer_mismatch", "feedback_submitted_before_order",
    "order_duplicate_id", "order_exact_duplicate_row", "order_promised_before_order",
    "order_delivered_before_order", "cancelled_order_has_fulfillment_cost",
    "feedback_missing_order_link", "feedback_missing_customer_link", "possible_duplicate_export",
    "reused_exact_text_across_source_records", "product_review_linked_to_cancelled_order",
    "review_or_survey_before_recorded_delivery", "narrative_delivery_disruption_vs_on_time_dates",
    "narrative_estimate_change_not_represented", "narrative_possible_external_purchase",
    "possible_duplicate_order_fingerprint"
  ),
  table = c(rep("feedback", 5), rep("orders", 5), rep("feedback", 9), "orders"),
  basis = c(
    "feedback_id uniqueness", "whole-row uniqueness", "nonblank feedback order link integrity",
    "feedback-order customer consistency", "feedback cannot precede linked order",
    "order_id uniqueness", "whole-row uniqueness", "promised date cannot precede order date",
    "delivery date cannot precede order date", "cancelled-before-shipping cost convention",
    "contextual linkage review", "contextual linkage review", "possible repeated export review",
    "possible boilerplate or duplicate text review", "source/status context review",
    "source timing review", "narrative versus simplified structured-date review",
    "narrative versus single promised-date review", "possible out-of-scope narrative review",
    "conservative duplicate-order review"
  ),
  stringsAsFactors = FALSE
)

expected_checks <- rbind(
  expected_checks,
  data.frame(
    classification = "deterministic_failure",
    check_id = c(
      paste0("feedback_missing_", required_feedback),
      "feedback_invalid_source", "feedback_invalid_submitted_date",
      "feedback_after_discovery_cutoff", "feedback_rating_not_numeric",
      "feedback_rating_pair_incomplete", "feedback_rating_out_of_range",
      "product_review_missing_rating", "rating_on_unrated_source"
    ),
    table = "feedback",
    basis = "Required-field, category, date, cutoff, or rating-metadata rule executed; see the script for the exact boundary.",
    stringsAsFactors = FALSE
  ),
  data.frame(
    classification = "deterministic_failure",
    check_id = c(
      paste0("order_missing_", required_orders),
      "order_invalid_status", "order_invalid_order_date",
      "order_invalid_promised_delivery_date", "order_invalid_delivered_date",
      "order_completed_status_missing_delivery_date", "cancelled_order_has_delivery_date",
      paste0("order_non_numeric_", order_numeric_fields),
      paste0("order_negative_", order_numeric_fields),
      "order_discount_exceeds_subtotal", "order_currency_not_cad"
    ),
    table = "orders",
    basis = "Required-field, category, date, status-context, numeric, or currency rule executed; see the script for the exact boundary.",
    stringsAsFactors = FALSE
  ),
  data.frame(
    classification = "judgment_review",
    check_id = c(
      "feedback_low_information_sentinel_text",
      "product_review_without_confirmed_product_use"
    ),
    table = "feedback",
    basis = "Narrative context requires human review; the flag is not an automatic correction.",
    stringsAsFactors = FALSE
  )
)

catalog <- rbind(catalog, expected_checks)
catalog_key <- paste(catalog$classification, catalog$check_id, catalog$table, sep = "\u001f")
catalog <- catalog[!duplicated(catalog_key), ]
all_issues <- rbind(deterministic, review)
issue_counts <- if (nrow(all_issues)) {
  aggregate(record_id ~ classification + check_id + table, all_issues, length)
} else {
  data.frame(classification = character(), check_id = character(), table = character(), record_id = integer())
}
names(issue_counts)[names(issue_counts) == "record_id"] <- "affected_row_count"

record_ids_by_check <- if (nrow(all_issues)) {
  aggregate(record_id ~ classification + check_id + table, all_issues, collapse_ids)
} else {
  data.frame(classification = character(), check_id = character(), table = character(), record_id = character())
}
names(record_ids_by_check)[names(record_ids_by_check) == "record_id"] <- "record_ids"

summary <- merge(catalog, issue_counts, by = c("classification", "check_id", "table"), all.x = TRUE)
summary <- merge(summary, record_ids_by_check, by = c("classification", "check_id", "table"), all.x = TRUE)
summary$affected_row_count[is.na(summary$affected_row_count)] <- 0L
summary$record_ids[is.na(summary$record_ids)] <- ""
summary <- summary[order(summary$classification, -summary$affected_row_count, summary$check_id), ]

write.csv(summary, file.path(output_dir, "check_summary.csv"), row.names = FALSE, na = "")
write.csv(deterministic, file.path(output_dir, "deterministic_failures.csv"), row.names = FALSE, na = "")
write.csv(review, file.path(output_dir, "review_flags.csv"), row.names = FALSE, na = "")
write.csv(missingness, file.path(output_dir, "missingness_by_context.csv"), row.names = FALSE, na = "")

metadata <- data.frame(
  input = names(input_paths),
  path = unname(input_paths),
  rows = c(nrow(feedback), nrow(orders)),
  md5 = input_md5_before,
  stringsAsFactors = FALSE
)
write.csv(metadata, file.path(output_dir, "input_metadata.csv"), row.names = FALSE, na = "")

format_issue_section <- function(title, data) {
  lines <- c(paste0("## ", title), "")
  if (!nrow(data)) return(c(lines, "No affected records.", ""))
  groups <- split(data, data$check_id)
  for (check_id in names(groups)) {
    group <- groups[[check_id]]
    lines <- c(
      lines,
      paste0("### `", check_id, "` (", nrow(group), " affected rows)"),
      "",
      paste0("Basis: ", group$basis[[1]]),
      "",
      paste0("Record IDs: ", collapse_ids(group$record_id)),
      ""
    )
    for (i in seq_len(nrow(group))) {
      related <- if (group$related_record_ids[i] == "") "" else paste0(" Related: ", group$related_record_ids[i], ".")
      lines <- c(lines, paste0("- `", group$record_id[i], "`: ", group$evidence[i], ".", related))
    }
    lines <- c(lines, "")
  }
  lines
}

report_lines <- c(
  "# Feedback and orders semantic data-quality check",
  "",
  "This is a read-only check of `data/raw/feedback.csv` and `data/raw/orders.csv`.",
  "The script does not read `data/future`. It does not change raw data.",
  "Ratings are checked only as structured metadata and are not treated as sentiment truth.",
  "",
  "## Inputs and boundaries",
  "",
  paste0("- Feedback rows: ", nrow(feedback), "; MD5: `", input_md5_before[["feedback"]], "`."),
  paste0("- Order rows: ", nrow(orders), "; MD5: `", input_md5_before[["orders"]], "`."),
  "- Deterministic failures are exact rule violations or content unusable for this semantic analysis.",
  "- Judgment review flags are candidates for human review. They are not corrections and should not be dropped automatically.",
  "- Narrative-versus-date flags can reflect missing event history because orders contains only one promised date and one delivered date.",
  "- Missing links remain missing; no order or customer is inferred from narrative text.",
  "",
  "## Result totals",
  "",
  paste0("- Deterministic failure rows: ", nrow(deterministic), "."),
  paste0("- Judgment review flag rows: ", nrow(review), "."),
  paste0("- Distinct feedback records with any judgment review flag: ",
         length(unique(review$record_id[review$table == "feedback"])), "."),
  paste0("- Distinct feedback records with any deterministic failure: ",
         length(unique(deterministic$record_id[deterministic$table == "feedback"])), "."),
  paste0("- Distinct order records with any deterministic failure: ",
         length(unique(deterministic$record_id[deterministic$table == "orders"])), "."),
  "",
  format_issue_section("Deterministic failures", deterministic),
  format_issue_section("Judgment-based review flags", review),
  "## Files",
  "",
  "- `check_summary.csv` includes both positive and zero-count checks.",
  "- `deterministic_failures.csv` contains record-level hard failures and evidence.",
  "- `review_flags.csv` contains record-level review candidates and evidence.",
  "- `missingness_by_context.csv` reports field missingness overall and by feedback source or order status.",
  "- `input_metadata.csv` records row counts and input MD5 hashes."
)
writeLines(report_lines, file.path(output_dir, "REPORT.md"), useBytes = TRUE)

input_md5_after <- unname(tools::md5sum(input_paths))
names(input_md5_after) <- names(input_paths)
stopifnot(identical(input_md5_before, input_md5_after))

cat("Read-only data-quality check complete.\n")
cat("Feedback rows:", nrow(feedback), "\n")
cat("Order rows:", nrow(orders), "\n")
cat("Deterministic failure rows:", nrow(deterministic), "\n")
cat("Judgment review flag rows:", nrow(review), "\n")
cat("Results:", output_dir, "\n")

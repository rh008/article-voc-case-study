# Build the journey-candidate list for taxonomy discovery sampling.
#
# Run from the project root:
#   Rscript R/08_build_taxonomy_journey_candidates.R
#
# The output groups records using available customer and order identifiers and
# reports which direct, care, and claim records are available. It deliberately
# excludes feedback text and taxonomy suggestions. The script does not read
# data/future or modify data/raw.

stopifnot(file.exists("Article_VoC.Rproj"))

input_path <- file.path("data", "working", "feedback_analysis.csv")
output_path <- file.path("data", "working", "taxonomy_journey_candidates.csv")
stopifnot(file.exists(input_path))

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
collapse_present <- function(x) paste(unique(x[is_present(x)]), collapse = "|")
collapse_ids <- function(x) paste(x, collapse = "|")

input_md5_before <- unname(tools::md5sum(input_path))
feedback <- read_character_csv(input_path)

required_fields <- c("feedback_id", "source", "order_id", "customer_id")
stopifnot(all(required_fields %in% names(feedback)))
stopifnot(!anyDuplicated(feedback$feedback_id))

direct_sources <- c("product_review", "post_delivery_survey")
internal_sources <- c("customer_care", "claim")
stopifnot(all(feedback$source %in% c(direct_sources, internal_sources)))

# Customer ID links the three known cases where a direct record is missing its
# order ID. Order ID is the fallback when customer ID is unavailable. If both
# are unavailable, the record remains a provisional standalone case.
feedback$journey_proxy <- ifelse(
  is_present(feedback$customer_id),
  paste0("customer:", feedback$customer_id),
  ifelse(
    is_present(feedback$order_id),
    paste0("order:", feedback$order_id),
    paste0("feedback:", feedback$feedback_id)
  )
)

direct_feedback <- feedback[feedback$source %in% direct_sources, , drop = FALSE]
candidate_keys <- unique(direct_feedback$journey_proxy)

summarize_candidate <- function(key) {
  journey_rows <- feedback[feedback$journey_proxy == key, , drop = FALSE]
  direct_rows <- journey_rows[journey_rows$source %in% direct_sources, , drop = FALSE]
  care_rows <- journey_rows[journey_rows$source == "customer_care", , drop = FALSE]
  claim_rows <- journey_rows[journey_rows$source == "claim", , drop = FALSE]

  direct_has_customer <- is_present(direct_rows$customer_id)
  direct_has_order <- is_present(direct_rows$order_id)

  linkage_strength <- if (
    all(direct_has_customer) && all(direct_has_order)
  ) {
    "order_and_customer_linked"
  } else if (
    all(direct_has_customer) && any(!direct_has_order)
  ) {
    "customer_link_recovers_missing_order"
  } else if (
    all(!direct_has_customer) && all(!direct_has_order) && nrow(direct_rows) == 1L
  ) {
    "unlinked_provisional_singleton"
  } else {
    "other_incomplete_linkage"
  }

  coverage_group <- if (nrow(care_rows) > 0L && nrow(claim_rows) > 0L) {
    "direct feedback + care + claim"
  } else if (nrow(care_rows) > 0L && nrow(direct_rows) >= 2L) {
    "two direct feedback records + care only"
  } else if (nrow(care_rows) > 0L && nrow(direct_rows) == 1L) {
    "one direct feedback record + care only"
  } else if (nrow(care_rows) == 0L && nrow(claim_rows) == 0L) {
    "direct feedback only"
  } else {
    "other source coverage"
  }

  data.frame(
    journey_proxy = key,
    coverage_group = coverage_group,
    linkage_strength = linkage_strength,
    order_ids = collapse_present(journey_rows$order_id),
    customer_ids = collapse_present(journey_rows$customer_id),
    direct_feedback_count = nrow(direct_rows),
    product_review_count = sum(direct_rows$source == "product_review"),
    post_delivery_survey_count = sum(direct_rows$source == "post_delivery_survey"),
    customer_care_count = nrow(care_rows),
    claim_count = nrow(claim_rows),
    total_touchpoint_count = nrow(journey_rows),
    direct_feedback_ids = collapse_ids(direct_rows$feedback_id),
    customer_care_ids = collapse_ids(care_rows$feedback_id),
    claim_ids = collapse_ids(claim_rows$feedback_id),
    stringsAsFactors = FALSE
  )
}

candidates <- do.call(rbind, lapply(candidate_keys, summarize_candidate))

group_order <- c(
  "direct feedback + care + claim",
  "two direct feedback records + care only",
  "one direct feedback record + care only",
  "direct feedback only",
  "other source coverage"
)
candidates$coverage_group_order <- match(candidates$coverage_group, group_order)
candidates <- candidates[
  order(candidates$coverage_group_order, candidates$journey_proxy),
  setdiff(names(candidates), "coverage_group_order"),
  drop = FALSE
]
rownames(candidates) <- NULL
candidates <- data.frame(
  journey_candidate_id = sprintf("TJ%03d", seq_len(nrow(candidates))),
  candidates,
  stringsAsFactors = FALSE
)

expected_group_counts <- c(
  "direct feedback + care + claim" = 16L,
  "two direct feedback records + care only" = 14L,
  "one direct feedback record + care only" = 2L,
  "direct feedback only" = 5L
)
observed_group_counts <- table(factor(
  candidates$coverage_group,
  levels = names(expected_group_counts)
))

stopifnot(nrow(candidates) == 37L)
stopifnot(!anyDuplicated(candidates$journey_candidate_id))
stopifnot(!anyDuplicated(candidates$journey_proxy))
stopifnot(identical(
  as.integer(observed_group_counts),
  as.integer(expected_group_counts)
))
stopifnot(sum(candidates$direct_feedback_count) == 67L)
stopifnot(!any(c("text", "taxonomy", "sentiment") %in% names(candidates)))

write.csv(
  candidates,
  output_path,
  row.names = FALSE,
  na = "",
  fileEncoding = "UTF-8"
)

round_trip <- read_character_csv(output_path)
stopifnot(identical(round_trip$journey_candidate_id, candidates$journey_candidate_id))
stopifnot(identical(round_trip$journey_proxy, candidates$journey_proxy))
stopifnot(identical(input_md5_before, unname(tools::md5sum(input_path))))

cat("Taxonomy journey-candidate list created without modifying the analysis input.\n")
cat("Candidate journeys:", nrow(candidates), "\n")
cat("Direct feedback records represented:", sum(candidates$direct_feedback_count), "\n")
cat("Coverage groups:\n")
print(observed_group_counts)
cat("Output:", output_path, "\n")

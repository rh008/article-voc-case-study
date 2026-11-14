# Select a reproducible pilot sample for exploratory global sentiment review.
#
# Run from the project root:
#   Rscript R/06_sample_sentiment_pilot.R
#
# The eligible population is limited to direct customer-language sources in the
# prepared analysis dataset. The script does not read data/future, modify
# data/raw, or use ratings for selection.

stopifnot(file.exists("Article_VoC.Rproj"))

input_path <- file.path("data", "working", "feedback_analysis.csv")
output_path <- file.path("data", "working", "sentiment_pilot_sample.csv")
stopifnot(file.exists(input_path))

random_seed <- 20261112L
sample_size <- 10L
source_quota <- c(
  product_review = 5L,
  post_delivery_survey = 5L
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

is_present <- function(x) !is.na(x) & trimws(x) != ""

input_md5_before <- unname(tools::md5sum(input_path))
feedback <- read_character_csv(input_path)

required_fields <- c(
  "feedback_id", "source", "source_record_id", "submitted_at",
  "order_id", "customer_id", "text"
)
stopifnot(all(required_fields %in% names(feedback)))
stopifnot(!anyDuplicated(feedback$feedback_id))

eligible_sources <- names(source_quota)
# In this synthetic sample, customer_id is the broadest available journey link.
# If it is missing, order_id is the fallback. If both are missing, the record is
# a provisional singleton; the script does not invent a relationship.
feedback$journey_key <- ifelse(
  is_present(feedback$customer_id),
  paste0("customer:", feedback$customer_id),
  ifelse(
    is_present(feedback$order_id),
    paste0("order:", feedback$order_id),
    paste0("feedback:", feedback$feedback_id)
  )
)

eligible <- feedback[feedback$source %in% eligible_sources, , drop = FALSE]

# These expected counts make an upstream population change visible instead of
# silently changing the pilot sample.
expected_source_counts <- c(
  product_review = 36L,
  post_delivery_survey = 31L
)
observed_source_counts <- table(factor(eligible$source, levels = eligible_sources))
stopifnot(nrow(eligible) == 67L)
stopifnot(identical(as.integer(observed_source_counts), as.integer(expected_source_counts)))
stopifnot(all(is_present(eligible$text)))

eligible$journey_linkage_basis <- ifelse(
  is_present(eligible$customer_id),
  "customer_id",
  ifelse(is_present(eligible$order_id), "order_id", "provisional_singleton")
)

journey_members <- split(eligible$feedback_id, eligible$journey_key)
eligible$eligible_journey_record_count <- as.integer(
  lengths(journey_members)[eligible$journey_key]
)
eligible$related_eligible_feedback_ids <- vapply(
  seq_len(nrow(eligible)),
  function(i) {
    related <- setdiff(journey_members[[eligible$journey_key[i]]], eligible$feedback_id[i])
    paste(related, collapse = "|")
  },
  character(1)
)

analysis_journey_rows <- split(seq_len(nrow(feedback)), feedback$journey_key)
eligible$analysis_journey_record_count <- as.integer(
  lengths(analysis_journey_rows)[eligible$journey_key]
)
eligible$related_analysis_touchpoints <- vapply(
  seq_len(nrow(eligible)),
  function(i) {
    related_rows <- analysis_journey_rows[[eligible$journey_key[i]]]
    related_rows <- related_rows[feedback$feedback_id[related_rows] != eligible$feedback_id[i]]
    paste0(
      feedback$feedback_id[related_rows],
      " (", feedback$source[related_rows], ")",
      collapse = "|"
    )
  },
  character(1)
)

# Constrained random sample:
# - five records from each direct-VoC source;
# - ten distinct journey keys, so one journey cannot dominate the pilot.
# Rejection sampling preserves randomness among samples that meet both rules.
set.seed(random_seed)
attempt <- 0L
max_attempts <- 100000L
repeat {
  attempt <- attempt + 1L
  sampled_index <- unlist(
    lapply(
      eligible_sources,
      function(source_name) {
        source_index <- which(eligible$source == source_name)
        sample(source_index, source_quota[[source_name]], replace = FALSE)
      }
    ),
    use.names = FALSE
  )

  if (length(unique(eligible$journey_key[sampled_index])) == sample_size) break
  stopifnot(attempt < max_attempts)
}

# Randomize display order after the constrained selection.
sampled_index <- sample(sampled_index, length(sampled_index), replace = FALSE)
pilot <- eligible[sampled_index, , drop = FALSE]

pilot <- data.frame(
  sample_position = seq_len(nrow(pilot)),
  feedback_id = pilot$feedback_id,
  source = pilot$source,
  source_record_id = pilot$source_record_id,
  submitted_at = pilot$submitted_at,
  order_id = pilot$order_id,
  customer_id = pilot$customer_id,
  journey_key = pilot$journey_key,
  journey_linkage_basis = pilot$journey_linkage_basis,
  eligible_journey_record_count = pilot$eligible_journey_record_count,
  related_eligible_feedback_ids = pilot$related_eligible_feedback_ids,
  analysis_journey_record_count = pilot$analysis_journey_record_count,
  related_analysis_touchpoints = pilot$related_analysis_touchpoints,
  text = pilot$text,
  random_seed = random_seed,
  sampling_method = paste0(
    "constrained random sample: 5 per source; distinct journey keys; ",
    "rejection attempt ", attempt
  ),
  stringsAsFactors = FALSE
)

stopifnot(nrow(pilot) == sample_size)
stopifnot(!anyDuplicated(pilot$feedback_id))
stopifnot(!anyDuplicated(pilot$journey_key))
stopifnot(all(table(pilot$source) == source_quota[names(table(pilot$source))]))
stopifnot(!any(c("rating", "rating_scale_max") %in% names(pilot)))

write.csv(
  pilot,
  output_path,
  row.names = FALSE,
  na = "",
  fileEncoding = "UTF-8"
)

round_trip <- read_character_csv(output_path)
stopifnot(identical(round_trip$feedback_id, pilot$feedback_id))
stopifnot(all(as.integer(round_trip$random_seed) == random_seed))
stopifnot(identical(input_md5_before, unname(tools::md5sum(input_path))))

order_counts <- table(eligible$order_id[is_present(eligible$order_id)])
journey_counts <- table(eligible$journey_key)

cat("Sentiment pilot sample created without modifying the analysis input.\n")
cat("Eligible direct-VoC records:", nrow(eligible), "\n")
cat("Product reviews:", observed_source_counts[["product_review"]], "\n")
cat("Post-delivery surveys:", observed_source_counts[["post_delivery_survey"]], "\n")
cat("Orders with multiple eligible records:", sum(order_counts > 1L), "\n")
cat("Journey groups with multiple eligible records:", sum(journey_counts > 1L), "\n")
cat("Provisional singleton records:", sum(eligible$journey_linkage_basis == "provisional_singleton"), "\n")
cat("Random seed:", random_seed, "\n")
cat("Rejection-sampling attempt:", attempt, "\n")
cat("Selected IDs:", paste(pilot$feedback_id, collapse = ", "), "\n")
cat("Output:", output_path, "\n")

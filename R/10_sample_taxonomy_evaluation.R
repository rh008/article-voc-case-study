# Select a fresh, journey-grouped sample for taxonomy v0.1 evaluation.
#
# Run from the project root:
#   Rscript R/10_sample_taxonomy_evaluation.R
#
# The script uses only prepared discovery-stage files. It does not read
# data/future, modify data/raw, or use ratings for selection.

stopifnot(file.exists("Article_VoC.Rproj"))

random_seed <- 20261116L
journey_sample_size <- 5L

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

candidate_path <- file.path("data", "working", "taxonomy_journey_candidates.csv")
feedback_path <- file.path("data", "working", "feedback_analysis.csv")
discovery_path <- file.path("data", "working", "taxonomy_discovery_journey_sample.csv")
sentiment_path <- file.path("data", "working", "sentiment_pilot_sample.csv")
sample_path <- file.path("data", "working", "taxonomy_evaluation_sample.csv")
human_path <- file.path(
  "data", "working", "taxonomy_evaluation_human_labels_template.csv"
)

stopifnot(all(file.exists(c(
  candidate_path, feedback_path, discovery_path, sentiment_path
))))

input_md5_before <- tools::md5sum(c(
  candidate_path, feedback_path, discovery_path, sentiment_path
))

candidates <- read_character_csv(candidate_path)
feedback <- read_character_csv(feedback_path)
discovery <- read_character_csv(discovery_path)
sentiment <- read_character_csv(sentiment_path)

# Require a complete two-record direct-VoC journey: one product review and one
# post-delivery survey. Exclude every journey previously used for taxonomy
# discovery or the sentiment pilot.
eligible <- candidates[
  as.integer(candidates$direct_feedback_count) == 2L &
    as.integer(candidates$product_review_count) == 1L &
    as.integer(candidates$post_delivery_survey_count) == 1L &
    !candidates$journey_candidate_id %in% discovery$journey_candidate_id &
    !candidates$journey_proxy %in% unique(sentiment$journey_key),
  ,
  drop = FALSE
]

stopifnot(nrow(eligible) >= journey_sample_size)

set.seed(random_seed)
selected <- eligible[
  sample(seq_len(nrow(eligible)), journey_sample_size, replace = FALSE),
  ,
  drop = FALSE
]

expanded <- do.call(
  rbind,
  lapply(
    seq_len(nrow(selected)),
    function(i) {
      ids <- strsplit(selected$direct_feedback_ids[i], "|", fixed = TRUE)[[1]]
      rows <- feedback[match(ids, feedback$feedback_id), , drop = FALSE]
      stopifnot(!any(is.na(rows$feedback_id)))
      data.frame(
        journey_position = i,
        journey_candidate_id = selected$journey_candidate_id[i],
        journey_proxy = selected$journey_proxy[i],
        coverage_group = selected$coverage_group[i],
        rows[c(
          "feedback_id", "source", "source_record_id", "submitted_at",
          "order_id", "customer_id", "text"
        )],
        stringsAsFactors = FALSE,
        check.names = FALSE
      )
    }
  )
)

expanded$touchpoint_position <- ave(
  seq_len(nrow(expanded)),
  expanded$journey_candidate_id,
  FUN = seq_along
)

sample_output <- data.frame(
  sample_position = seq_len(nrow(expanded)),
  random_seed = random_seed,
  sampling_method = paste0(
    "random sample of 5 fresh two-record journeys; ",
    "all direct records retained; prior discovery and sentiment journeys excluded"
  ),
  expanded[c(
    "journey_position", "touchpoint_position", "journey_candidate_id",
    "journey_proxy", "coverage_group", "feedback_id", "source",
    "source_record_id", "submitted_at", "order_id", "customer_id", "text"
  )],
  stringsAsFactors = FALSE,
  check.names = FALSE
)

stopifnot(nrow(sample_output) == 10L)
stopifnot(length(unique(sample_output$journey_candidate_id)) == 5L)
stopifnot(all(table(sample_output$journey_candidate_id) == 2L))
stopifnot(identical(
  as.integer(table(factor(
    sample_output$source,
    levels = c("product_review", "post_delivery_survey")
  ))),
  c(5L, 5L)
))
stopifnot(!any(sample_output$feedback_id %in% unlist(
  strsplit(discovery$direct_feedback_ids, "|", fixed = TRUE)
)))
stopifnot(!any(c("rating", "rating_scale_max") %in% names(sample_output)))

write.csv(
  sample_output,
  sample_path,
  row.names = FALSE,
  na = "",
  fileEncoding = "UTF-8"
)

human_template <- sample_output[c(
  "sample_position", "journey_candidate_id", "feedback_id", "source", "text"
)]
human_template$human_label_ids <- ""
human_template$human_leaf_labels <- ""
human_template$human_unknown_or_gap <- ""
human_template$human_evidence <- ""
human_template$human_notes <- ""

write.csv(
  human_template,
  human_path,
  row.names = FALSE,
  na = "",
  fileEncoding = "UTF-8"
)

stopifnot(identical(
  unname(input_md5_before),
  unname(tools::md5sum(c(
    candidate_path, feedback_path, discovery_path, sentiment_path
  )))
))

cat("Taxonomy evaluation sample created.\n")
cat("Eligible fresh two-record journeys:", nrow(eligible), "\n")
cat("Selected journey IDs:", paste(selected$journey_candidate_id, collapse = ", "), "\n")
cat("Selected feedback IDs:", paste(sample_output$feedback_id, collapse = ", "), "\n")
cat("Random seed:", random_seed, "\n")
cat("Sample output:", sample_path, "\n")
cat("Human-label template:", human_path, "\n")

# Select a reproducible journey sample for taxonomy discovery.
#
# Run from the project root:
#   Rscript R/09_sample_taxonomy_discovery_journeys.R
#
# The sample uses the human-approved coverage balance and randomly selects
# within each group. It includes one direct-only provisional standalone case.
# The script does not read feedback text, data/future, or data/raw.

stopifnot(file.exists("Article_VoC.Rproj"))

input_path <- file.path("data", "working", "taxonomy_journey_candidates.csv")
output_path <- file.path("data", "working", "taxonomy_discovery_journey_sample.csv")
stopifnot(file.exists(input_path))

random_seed <- 20261114L
group_quota <- c(
  "direct feedback + care + claim" = 4L,
  "two direct feedback records + care only" = 3L,
  "one direct feedback record + care only" = 1L,
  "direct feedback only" = 1L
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

input_md5_before <- unname(tools::md5sum(input_path))
candidates <- read_character_csv(input_path)

required_fields <- c(
  "journey_candidate_id", "journey_proxy", "coverage_group",
  "linkage_strength", "direct_feedback_ids", "customer_care_ids", "claim_ids"
)
stopifnot(all(required_fields %in% names(candidates)))
stopifnot(!anyDuplicated(candidates$journey_candidate_id))
stopifnot(!anyDuplicated(candidates$journey_proxy))
stopifnot(all(names(group_quota) %in% candidates$coverage_group))

set.seed(random_seed)
selected_rows <- unlist(
  lapply(
    names(group_quota),
    function(group_name) {
      eligible_rows <- which(candidates$coverage_group == group_name)
      stopifnot(length(eligible_rows) >= group_quota[[group_name]])
      sample(eligible_rows, group_quota[[group_name]], replace = FALSE)
    }
  ),
  use.names = FALSE
)

# Randomize presentation order after meeting the approved group quotas.
selected_rows <- sample(selected_rows, length(selected_rows), replace = FALSE)
sampled <- candidates[selected_rows, , drop = FALSE]

sampled <- data.frame(
  sample_position = seq_len(nrow(sampled)),
  random_seed = random_seed,
  sampling_method = "random within approved 4/3/1/1 source-coverage groups",
  sampled,
  stringsAsFactors = FALSE
)

observed_counts <- table(factor(
  sampled$coverage_group,
  levels = names(group_quota)
))

stopifnot(nrow(sampled) == sum(group_quota))
stopifnot(!anyDuplicated(sampled$journey_candidate_id))
stopifnot(!anyDuplicated(sampled$journey_proxy))
stopifnot(identical(as.integer(observed_counts), as.integer(group_quota)))
stopifnot(sum(sampled$coverage_group == "direct feedback only") == 1L)
stopifnot(all(
  sampled$linkage_strength[sampled$coverage_group == "direct feedback only"] ==
    "unlinked_provisional_singleton"
))
stopifnot(!any(c("text", "taxonomy", "sentiment") %in% names(sampled)))

write.csv(
  sampled,
  output_path,
  row.names = FALSE,
  na = "",
  fileEncoding = "UTF-8"
)

round_trip <- read_character_csv(output_path)
stopifnot(identical(round_trip$journey_candidate_id, sampled$journey_candidate_id))
stopifnot(all(as.integer(round_trip$random_seed) == random_seed))
stopifnot(identical(input_md5_before, unname(tools::md5sum(input_path))))

cat("Taxonomy discovery journey sample created without reading feedback text.\n")
cat("Random seed:", random_seed, "\n")
cat("Selected journey candidates:", nrow(sampled), "\n")
cat("Coverage groups:\n")
print(observed_counts)
cat(
  "Selected IDs:",
  paste(sampled$journey_candidate_id, collapse = ", "),
  "\n"
)
cat("Output:", output_path, "\n")

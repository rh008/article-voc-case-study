# Reproducible taxonomy evaluation

This project evaluates two different things:

1. **Classifier performance:** whether model labels match independently created
   human labels for concepts already represented in the taxonomy.
2. **Taxonomy coverage:** whether the taxonomy can represent the substantive
   topics that humans observe.

These are not interchangeable. A classifier can apply existing labels
accurately while the taxonomy still misses important customer needs.

The review trail is preserved in three layers:

- `taxonomy_evaluation_human_labels_raw.csv` is Rui's blind first review.
- `taxonomy_evaluation_adjudication_decisions.csv` records every approved
  change and its reason.
- `taxonomy_evaluation_human_labels_adjudicated.csv` is the revised reference
  used for the post-review comparison.

## Reproduce the v0.1 evaluation

Generate the fixed journey-grouped sample:

```sh
Rscript R/10_sample_taxonomy_evaluation.R
```

Recalculate the raw human-versus-model comparison:

```sh
Rscript R/11_evaluate_taxonomy_predictions.R \
  data/working/taxonomy_evaluation_human_labels_raw.csv \
  data/working/taxonomy_evaluation_model_output.csv \
  data/working/taxonomy_v0_1.csv \
  outputs/taxonomy_evaluation_v0_1/raw
```

Recalculate the approved adjudicated comparison:

```sh
Rscript R/11_evaluate_taxonomy_predictions.R \
  data/working/taxonomy_evaluation_human_labels_adjudicated.csv \
  data/working/taxonomy_evaluation_model_output.csv \
  data/working/taxonomy_v0_1.csv \
  outputs/taxonomy_evaluation_v0_1/adjudicated
```

The evaluator accepts the same four inputs for later iterations, so a new
human-label file, model-output file, taxonomy version, and output directory can
be supplied without rewriting the metric logic.

## Metric interpretation

- **Micro precision:** Of all model label assignments, the share confirmed by
  the human reference. Low precision creates false routing and inflated counts.
- **Micro recall:** Of all human label assignments, the share found by the
  model. Low recall hides demand and undercounts customer problems.
- **Micro F1:** Harmonic mean of micro precision and recall.
- **Exact label-set accuracy:** Share of feedback records whose complete
  multi-label set matches. It is intentionally strict.
- **Jaccard similarity:** Partial-credit overlap between the human and model
  label sets for each record.
- **Active-label coverage:** Share of records assigned at least one current
  taxonomy label.
- **Unknown/gap rate:** Share of records containing a substantive uncovered or
  ambiguous aspect. This is a taxonomy-coverage measure, not classifier error.
- **Unknown/gap agreement:** Whether humans and the model agree that a gap is
  present.
- **Per-label support and metrics:** Identifies specific weak boundaries, but
  metrics with zero or very low support should not be generalized.

## Iteration guardrails

- Keep every customer journey in only one development or evaluation split.
- Generate human labels without exposing model outputs.
- Preserve raw human labels separately from adjudicated labels.
- Record every adjudication and taxonomy change.
- Once an evaluation set influences a taxonomy revision, treat it as
  development evidence. Test the revised taxonomy on a new holdout.
- Monitor label prevalence, unknown rate, per-label performance, and human
  agreement over time. Thresholds should reflect downstream business cost, not
  a universal benchmark.

This dataset is synthetic and the ten-record pilot is diagnostic. Its results
must not be presented as Article performance or production accuracy.

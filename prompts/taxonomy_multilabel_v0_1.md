# Taxonomy multi-label classifier v0.1

## Inputs

- One feedback record containing only `feedback_id`, `source`, and `text`.
- The codebook in `data/working/taxonomy_v0_1.csv`.
- Use only rows where `Change needed?` is not `Defer`.

## Task

Assign zero or more active taxonomy labels to the feedback record.

1. Classify only what is explicitly supported by the record text.
2. Do not use ratings as sentiment or taxonomy truth.
3. Do not infer a cause, responsible team, product, order event, or journey context that is absent from the text.
4. Apply multiple labels when distinct supported aspects are present.
5. Follow each label's working definition, inclusion rule, and exclusion rule.
6. If part or all of the feedback describes a substantive topic that no active label covers, set `unknown_or_gap` to `yes` and describe the missing concept.
7. If no active label is supported, return an empty label list. Do not force a nearest label.
8. Quote the shortest exact evidence span supporting each assigned label.

## Output fields

- `feedback_id`
- `label_ids`: semicolon-separated concept IDs, or blank
- `leaf_labels`: semicolon-separated leaf labels in the same order, or blank
- `evidence`: exact text evidence for the assignments
- `rationale`: brief boundary-based explanation
- `unknown_or_gap`: `yes` or `no`
- `gap_description`: blank when no gap is present

## Evaluation guardrail

Model outputs must be generated without access to the human-label columns. Keep
all records from the same journey in the same evaluation split.

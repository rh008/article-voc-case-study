# Taxonomy v0.1 evaluation review

## Scope

- Ten direct-VoC records from five fresh journey groups.
- Both direct records from each selected journey were kept in the evaluation set.
- Discovery and sentiment-pilot journeys were excluded.
- Human labels were completed before model outputs were revealed.
- Classification grain remained one feedback record.

This is a diagnostic pilot on synthetic data, not a production accuracy
estimate or an Article finding.

## Preliminary metrics before adjudication

| Metric | Result |
| --- | ---: |
| Exact label-set accuracy | 0.70 |
| Mean Jaccard similarity | 0.75 |
| Micro precision | 1.00 |
| Micro recall | 0.70 |
| Micro F1 | 0.824 |
| Human unknown/gap rate | 0.70 |
| Model unknown/gap rate | 0.60 |
| Unknown/gap agreement | 0.70 |

## Interpretation

The model made no false-positive active-label assignments relative to the raw
human labels. The three label-set disagreements came from human assignments of
`C16 Product value perception` where the text did not compare price with
quality, benefit, worth, or value. Those records contain generic praise, a
missing component, or an expectation created by product imagery.

Rui approved an adjudication that removes the three unsupported `C16`
assignments, retains the other human labels, and changes the gap flags for
`F0034`, `F0095`, and `F0096`. After adjudication, exact label-set
agreement, Jaccard similarity, micro precision, micro recall, micro F1, and
unknown/gap agreement are all 1.00 on this ten-record diagnostic sample.
This demonstrates rule clarity for the four active labels observed in the
sample, not production-ready accuracy across all 19 active v0.1 labels.

## Approved provisional v0.2 additions

1. Product size or space fit — `F0008`.
2. Product odor or off-gassing — `F0066`; `F0067` is related at journey
   level but remains insufficient at record grain.
3. Missing product component — `F0059` and `F0060`, one customer journey.
4. Product imagery or included-items mismatch — `F0095`.

Each addition is actionable, but each currently appears in only one evaluation
journey. They are therefore provisional and require a new journey-grouped
holdout. Once used to revise the taxonomy, these ten records become development
evidence and cannot remain an independent v0.2 test.

## Business meaning

- Precision protects teams from incorrect routing and inflated issue counts.
- Recall protects the business from missed demand and undercounted problems.
- Unknown/gap rate tests taxonomy coverage rather than classifier accuracy.
- Journey grouping prevents related touchpoints from leaking across
  development and evaluation sets.
- Human-model disagreement can indicate a model error, an unclear definition,
  a human annotation error, or a missing taxonomy concept; these require
  different fixes.
- Per-label metrics must be interpreted with label support. Fifteen of the
  nineteen active v0.1 labels did not occur in this small sample and were not
  evaluated.

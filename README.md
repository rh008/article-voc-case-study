# Making Customer Feedback Actionable

**Voice of Customer taxonomy design, human-in-the-loop LLM evaluation, and customer intelligence**

Independent analytics case study by Rui Huang | November 2026

[Portfolio presentation](https://docs.google.com/presentation/d/1h0yPWRw2qsDCfzcFMcvJRf6WOGJsKncZ1VRzQLDdwD4/edit) · [Supporting evidence workbook](https://docs.google.com/spreadsheets/d/1JxszU-OnMTBJdHaGTghgF2C9G21QiMwhbNaJfckkPT4/edit) · [Evaluation results](outputs/taxonomy_evaluation_v0_1/REVIEW.md)

## The business problem

Customer feedback arrives through product reviews, post-delivery surveys, customer care contacts, and claims. The same journey may generate several records, and each narrative may describe multiple distinct issues. Without consistent classification, teams risk double-counting incidents, misrouting customer concerns, and overlooking emerging product or operational problems.

I designed an evidence-grounded, multi-label taxonomy and a reusable evaluation workflow to investigate how unstructured customer language can become actionable business signals, how classifier errors can be distinguished from annotation errors and taxonomy gaps, and how those signals can inform operational decisions.

## Results at a glance

| Stage | Result |
| --- | --- |
| Source corpus | 144 synthetic feedback records across four touchpoints |
| Quality-reviewed analysis dataset | 140 retained records; documented exclusions |
| Discovery | 16 direct feedback records across nine journey candidates |
| Concept development | 23 open-code assignments consolidated into 20 concepts |
| Taxonomy v0.1 | 19 active labels across five parent categories; one separate quality flag |
| Diagnostic evaluation | 10 fresh records from five journey groups |
| Taxonomy v0.2 | Four provisional additions; 23 active or provisional topic labels |

**Key finding:** A classifier can agree with a reviewer while the taxonomy still misses customer needs. Adjudicated exact label-set agreement reached 100%, but 60% of diagnostic records contained an uncovered or ambiguous topic. These are different measures of quality.

## From raw feedback to operational intelligence

```mermaid
flowchart TD
    A[Raw feedback and operational context] --> B[Data quality and journey proxies]
    B --> C[Human open coding and consolidation]
    C --> D[Taxonomy v0.1]
    D --> E[Blind human and LLM evaluation]
    E --> F[Adjudication and gap analysis]
    F --> G[Provisional taxonomy v0.2]
    G -.-> H[Fresh holdout and business validation]
```

The workflow preserves source records, documents deterministic exclusions separately from judgment flags, and groups related touchpoints during sampling to reduce development/evaluation leakage. Classification remains at feedback-record grain. Labels have definitions, inclusion and exclusion rules, evidence references, and likely business owners; sentiment and data quality remain separate attributes.

### Why multi-label classification matters

A synthetic delivery comment reads:

> Crew could not get it around the stair corner. They were patient about it.

| Evidence | Topic | Business implication |
| --- | --- | --- |
| could not get it around the stair corner | Delivery access constraint | Investigate physical access and delivery planning |
| They were patient about it | Delivery crew performance | Preserve positive evidence about crew conduct |

A delivery difficulty does not automatically imply poor crew performance. Keeping these aspects separate enables more precise investigation.

## Human–AI evaluation

I completed blind human annotation of ten direct feedback records from five journey groups, separate from discovery and sentiment-pilot journeys. Model predictions were generated without access to those human labels. The evaluator validates record and active-label IDs and exports summary metrics, per-label support, and record-level comparisons.

| Metric | Initial comparison | After adjudication |
| --- | ---: | ---: |
| Exact label-set agreement | 70% | 100% |
| Mean Jaccard similarity | 75% | 100% |
| Micro precision | 100% | 100% |
| Micro recall | 70% | 100% |
| Micro F1 | 82.4% | 100% |
| Taxonomy-gap agreement | 70% | 100% |

Review removed three unsupported human applications of the product-value-perception label and corrected three gap flags. **The model outputs did not change.** The improvement reflects reference-label adjudication, not a model improvement.

The adjudicated sample still had a 60% taxonomy-gap rate. Four provisional concepts emerged:

| Provisional concept | Illustrative business opportunity |
| --- | --- |
| Product size or space fit | Investigate product information and fit expectations |
| Product odor or off-gassing | Investigate materials or batches |
| Missing product component | Test packing checks or parts-kit improvements |
| Product imagery or included-items mismatch | Clarify product-page imagery and included quantities |

These are hypotheses for future validation, not measured interventions or realized savings.

## Technical implementation

**Tools and methods:** R, optional SQLite/SQL, CSV-based artifacts, qualitative open coding, multi-label prompt design, journey-grouped sampling, set-based evaluation metrics, versioned taxonomy governance, and Git.

| Explore | What it demonstrates |
| --- | --- |
| [Data guide](docs/DATA_GUIDE.md) | Source provenance, grain, relationships, attribution limitations |
| [Data quality report](outputs/data_quality_feedback_orders/REPORT.md) | Deterministic failures, review flags, documented exclusions |
| [Open coding](data/working/taxonomy_open_codes_pass1.csv) and [consolidation](data/working/taxonomy_code_consolidation_pass2.csv) | Traceable concept discovery and normalization |
| [Taxonomy v0.1](data/working/taxonomy_v0_1.csv) / [v0.2](data/working/taxonomy_v0_2.csv) | Versioned definitions, boundaries, evidence |
| [Classification prompt](prompts/taxonomy_multilabel_v0_1.md) | Multi-label rules, evidence requirements, gap handling |
| [Decision log](docs/DECISION_LOG.md) | Design choices, alternatives, uncertainty, revision triggers |
| [R evaluation script](R/11_evaluate_taxonomy_predictions.R) | Reusable metrics and record-level comparison |
| [Evaluation review](outputs/taxonomy_evaluation_v0_1/REVIEW.md) | Adjudication rationale, metrics, coverage findings |

## Reproduce the evaluation

Clone the repository and run from its root with R installed. The evaluator uses base R; DBI and RSQLite are optional for SQL exploration.

```sh
git clone https://github.com/rh008/article-voc-case-study.git
cd article-voc-case-study
Rscript R/00_check_environment.R
```

Recalculate the initial comparison using saved annotations and model outputs:

```sh
Rscript R/11_evaluate_taxonomy_predictions.R \
  data/working/taxonomy_evaluation_human_labels_raw.csv \
  data/working/taxonomy_evaluation_model_output.csv \
  data/working/taxonomy_v0_1.csv \
  outputs/taxonomy_evaluation_v0_1/raw
```

Recalculate the adjudicated comparison using the same model outputs:

```sh
Rscript R/11_evaluate_taxonomy_predictions.R \
  data/working/taxonomy_evaluation_human_labels_adjudicated.csv \
  data/working/taxonomy_evaluation_model_output.csv \
  data/working/taxonomy_v0_1.csv \
  outputs/taxonomy_evaluation_v0_1/adjudicated
```

See the [evaluation guide](docs/TAXONOMY_EVALUATION.md) for the fixed sampling command, metric definitions, and iteration guardrails. These commands reproduce metric calculations from saved outputs; they do not call an LLM or regenerate predictions. Human coding and adjudication are documented review steps, not automated model training.

## Limitations and next steps

- All records are fictional, synthetic, and AI-authored. This independent work sample is inspired by furniture e-commerce customer experience, not Article company data, findings, or a company-sponsored analysis.
- The ten-record diagnostic sample contains only four of 19 active v0.1 labels. Post-adjudication agreement is not independent production accuracy; the same interactive model assisted taxonomy drafting and adjudication.
- The four v0.2 additions are provisional, each supported by one evaluation journey. That sample now serves as development evidence; a fresh journey-grouped holdout and a second independent reviewer are needed.
- To operationalize the framework, monitor label coverage, per-label support, human agreement, and drift. Link validated themes to orders, claims, handling cost, and responsible teams only at an appropriate analytical grain.

The objective is not a perfect score on a small sample. It is a transparent process for learning where customer intelligence breaks down, improving the semantic framework, and translating trustworthy signals into business decisions.

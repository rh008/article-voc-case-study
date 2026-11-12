# Data reference

## Scope and provenance

Fully synthetic, AI-authored customer narratives with generated fictional identifiers and operational records. Built 2026-11-12 for Rui's independent learning project. No external customer reviews, personal information, company data, or supplied taxonomy labels. Product names are invented. A fixed seed was used for supporting operational variation; exact delivered files are preserved by SHA-256 checksums in `docs/SHA256SUMS.txt`. The private authoring script is not included because its construction choices would preempt discovery. Keep this initial artifact or Git commit to reproduce the input bytes.

The corpus is intentionally enriched for varied situations, ambiguity, service recovery, and cross-touchpoint journeys. It is not a probability sample or an independent real-world model benchmark. A model may perform unusually well on model-authored text; results establish practice on this sandbox, not deployment readiness. Larger samples drawn from actual operations would be needed for credible estimates of classification performance and business prevalence.

## Files, grain, and relationships

| Table | Grain / unique identifier | Relationships |
|---|---|---|
| feedback | One exported feedback row / feedback_id | Many rows can refer to one order or source record |
| orders | One order with exactly one product / order_id | customer_id → customers; product_id → products |
| customers | One customer / customer_id | A customer may have multiple observed orders |
| products | One product / product_id | Fictional catalog |
| contacts | One care contact / contact_id | order_id and customer_id |
| claims | One case / claim_id | order_id and customer_id |
| financial_events | One financial entry / transaction_id | order_id; optional claim_id |
| cost_assumptions | One analyst-adjustable assumption / assumption_id | No automatic join key |

Feedback exported from `customer_care` links `source_record_id` to `contacts.contact_id` when the source record is present. Feedback from `claim` links to `claims.claim_id`. Review and survey source IDs are opaque. Some unmatched care exports have no underlying contact record. Repeated source IDs can indicate duplicate exports. Blank means unavailable or not applicable; the meaning requires context. IDs are text, not numbers.

Contacts and claims carry their original narratives as well as appearing in the feedback export. Do not append their text to feedback and treat it as additional independent evidence. Cross-touchpoint rows may refer to the same underlying problem; a follow-up contact need not represent another incident.

All date fields are ISO `YYYY-MM-DD`, at daily rather than timestamp precision. The observation cutoff is 2026-09-30 for discovery; future files contain nonoverlapping October records to append by table, not replacement snapshots. Reuse customers and products from raw. No revised snapshots of existing orders are supplied in the future folder. Background orders with no feedback remain important denominator context, but the feedback cohort was selected synthetically.

## Field dictionary

### feedback.csv

| Field | Meaning |
|---|---|
| feedback_id | Unique export row identifier; not necessarily a unique incident |
| source | product_review, post_delivery_survey, customer_care, or claim |
| source_record_id | Underlying source identifier where available |
| submitted_at | Exported feedback submission date |
| order_id / customer_id | Optional order/customer links; do not invent missing links |
| rating / rating_scale_max | Review rating and maximum; blank for unrated sources |
| text | Original authored free text; may contain mixed aspects or sparse context |

Ratings are not human sentiment labels. A review export can mention a cancelled order. Source labels describe the export stream, not proof that a product was used. Surveys omit the known cancelled-before-shipping orders in this sample.

### orders.csv

| Field | Meaning |
|---|---|
| order_id / customer_id / product_id | Text keys |
| order_date | Order booking date |
| promised_delivery_date / delivered_date | Scheduled and actual date; actual may be blank |
| status | delivered, returned, or cancelled at extraction |
| item_subtotal_cad | Booked item value before discounts, refunds, and tax |
| discount_cad | Discount at booking |
| delivery_fee_cad | Delivery fee at booking |
| product_cogs_cad | Original product cost; see returns limitation in cost notes |
| original_fulfillment_cost_cad | Original fulfillment expense; excludes later remedies |
| currency | CAD |

Dates and status are simplified system fields. Narratives can describe reschedules, attempts, or shipment states absent from these fields. No event-level delivery-attempt table is supplied. Do not reconstruct missing attempts as verified facts. Promised dates on cancelled orders represent the pre-cancellation plan.

### customers.csv / products.csv

| Field | Meaning |
|---|---|
| customer_id | Fictional customer key |
| first_order_date | Profile's first purchase date; may precede this extract |
| market | CA throughout this sandbox |
| acquisition_channel | Fictional acquisition attribution, including Unknown |
| product_id | Fictional catalog key |
| product_name / category / material | Catalog attributes, not feedback taxonomy labels |
| list_price_cad | Fictional unit list price |

### contacts.csv / claims.csv

| Field | Meaning |
|---|---|
| contact_id | Unique support contact key |
| order_id / customer_id | Operational linkage |
| contact_date / channel | Contact date and email, chat, or phone |
| handling_minutes | Agent handling time; excludes customer wait time |
| interaction_text | Agent-style summary, potentially containing several actions |
| claim_id | Unique claim case key |
| opened_date / closed_date | Case dates; blank closed date means still open in the extract |
| claim_text | Claim narrative; no supplied standardized reason code |

### financial_events.csv / cost_assumptions.csv

| Field | Meaning |
|---|---|
| transaction_id | Unique financial entry key |
| order_id / claim_id | Order link and optional case link |
| transaction_date | Entry posting date |
| entry_type | Financial accounting category; direction defined in COST_NOTES.md |
| amount_cad / currency | Positive magnitude in CAD |
| assumption_id / name | Adjustable assumption identifier and description |
| value / unit / basis | Numeric rate, measurement unit, and fictional basis |

## Working templates

All three are header-only; no answer labels have been supplied. Modify fields to suit your design. `annotation_template.csv` supports human judgments, evidence, uncertainty, reviewer and taxonomy version. `taxonomy_template.csv` supports label definitions, boundaries and business purpose. `predictions_template.csv` supports model outputs, evidence, review routing, run and version metadata. Multiple aspects can occupy multiple rows per feedback ID; define your evaluation grain before measuring performance.

A future chronological batch is different from a held-out human-labeled evaluation set. Near-duplicate rows and multiple records from the same journey can leak information across a random row split. Keep related evidence in mind when deciding how you will assess generalization. A human annotation is a reasoned judgment under a code frame, not an automatically objective fact.

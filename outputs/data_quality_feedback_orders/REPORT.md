# Feedback and orders semantic data-quality check

This is a read-only check of `data/raw/feedback.csv` and `data/raw/orders.csv`.
The script does not read `data/future`. It does not change raw data.
Ratings are checked only as structured metadata and are not treated as sentiment truth.

## Inputs and boundaries

- Feedback rows: 144; MD5: `b6794daf1327b1d709a3755fc9397a05`.
- Order rows: 272; MD5: `940feb6f8e4c185edbfba66174f06ebe`.
- Deterministic failures are exact rule violations or content unusable for this semantic analysis.
- Judgment review flags are candidates for human review. They are not corrections and should not be dropped automatically.
- Narrative-versus-date flags can reflect missing event history because orders contains only one promised date and one delivered date.
- Missing links remain missing; no order or customer is inferred from narrative text.

## Result totals

- Deterministic failure rows: 1.
- Judgment review flag rows: 62.
- Distinct feedback records with any judgment review flag: 45.
- Distinct feedback records with any deterministic failure: 1.
- Distinct order records with any deterministic failure: 0.

## Deterministic failures

### `feedback_missing_text` (1 affected rows)

Basis: A blank narrative is unusable for semantic feedback analysis; this does not infer why it is blank.

Record IDs: F0168

- `F0168`: source=post_delivery_survey; source_record_id=EXT0168; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="<blank>".

## Judgment-based review flags

### `feedback_low_information_sentinel_text` (1 affected rows)

Basis: Sentinel-like text is nonblank but may not contain classifiable customer feedback.

Record IDs: F0175

- `F0175`: source=post_delivery_survey; source_record_id=EXT0175; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="N/A".

### `feedback_missing_customer_link` (10 affected rows)

Basis: Blank customer links are allowed, but they limit journey-level review. Do not infer identity from narrative text.

Record IDs: F0167 | F0168 | F0169 | F0170 | F0171 | F0172 | F0173 | F0174 | F0175 | F0176

- `F0167`: source=product_review; source_record_id=EXT0167; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=3/5; text="Fine.".
- `F0168`: source=post_delivery_survey; source_record_id=EXT0168; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="<blank>".
- `F0169`: source=product_review; source_record_id=EXT0169; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=4/5; text="Delivery: 5/5. Product: not sure yet.".
- `F0170`: source=customer_care; source_record_id=EXT0170; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="Please cancel it.".
- `F0171`: source=customer_care; source_record_id=EXT0171; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="Can you send the dimensions in centimetres?".
- `F0172`: source=post_delivery_survey; source_record_id=EXT0172; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="The survey link would not load on my phone.".
- `F0173`: source=product_review; source_record_id=EXT0173; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=3/5; text="Have not opened the box yet.".
- `F0174`: source=customer_care; source_record_id=EXT0174; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="Thanks, that solved it!".
- `F0175`: source=post_delivery_survey; source_record_id=EXT0175; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="N/A".
- `F0176`: source=product_review; source_record_id=EXT0176; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=1/5; text="I need help with a purchase from a different shop.".

### `feedback_missing_order_link` (13 affected rows)

Basis: Blank order links are allowed, but they limit journey, chronology, product, and cost linkage. Do not invent a match.

Record IDs: F0021 | F0063 | F0095 | F0167 | F0168 | F0169 | F0170 | F0171 | F0172 | F0173 | F0174 | F0175 | F0176

- `F0021`: source=product_review; source_record_id=SRC0021; submitted_at=2026-04-30; order_id=<blank>; customer_id=C0007; rating=2/5; text="Six weeks in and a seam on the arm has opened. We barely use this room.".
- `F0063`: source=product_review; source_record_id=SRC0063; submitted_at=2026-06-17; order_id=<blank>; customer_id=C0019; rating=5/5; text="I bought this after seeing it at a friend’s place. Happy with it.".
- `F0095`: source=product_review; source_record_id=SRC0095; submitted_at=2026-07-23; order_id=<blank>; customer_id=C0028; rating=3/5; text="I thought this came with two chairs. Apparently that was just the lifestyle photo.".
- `F0167`: source=product_review; source_record_id=EXT0167; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=3/5; text="Fine.".
- `F0168`: source=post_delivery_survey; source_record_id=EXT0168; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="<blank>".
- `F0169`: source=product_review; source_record_id=EXT0169; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=4/5; text="Delivery: 5/5. Product: not sure yet.".
- `F0170`: source=customer_care; source_record_id=EXT0170; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="Please cancel it.".
- `F0171`: source=customer_care; source_record_id=EXT0171; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="Can you send the dimensions in centimetres?".
- `F0172`: source=post_delivery_survey; source_record_id=EXT0172; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="The survey link would not load on my phone.".
- `F0173`: source=product_review; source_record_id=EXT0173; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=3/5; text="Have not opened the box yet.".
- `F0174`: source=customer_care; source_record_id=EXT0174; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="Thanks, that solved it!".
- `F0175`: source=post_delivery_survey; source_record_id=EXT0175; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=<blank>/<blank>; text="N/A".
- `F0176`: source=product_review; source_record_id=EXT0176; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=1/5; text="I need help with a purchase from a different shop.".

### `narrative_delivery_disruption_vs_on_time_dates` (4 affected rows)

Basis: Narrative describes a missed, cancelled, or rescheduled delivery attempt while the only structured dates are equal. This may reflect missing event history, not a false narrative.

Record IDs: F0012 | F0013 | F0014 | F0178

- `F0012`: source=post_delivery_survey; source_record_id=SRC0012; submitted_at=2026-04-14; order_id=O00004; customer_id=C0004; rating=<blank>/<blank>; text="First slot was cancelled that morning. Second time nobody came. Third crew was great."; order_status=delivered; order_date=2026-03-16; promised_delivery_date=2026-03-30; delivered_date=2026-03-30.
- `F0013`: source=customer_care; source_record_id=CT0005; submitted_at=2026-04-13; order_id=O00004; customer_id=C0004; rating=<blank>/<blank>; text="Customer contacted us twice about rescheduled delivery. Carrier could not confirm why the second appointment was missed. Refunded delivery fee."; order_status=delivered; order_date=2026-03-16; promised_delivery_date=2026-03-30; delivered_date=2026-03-30.
- `F0014`: source=claim; source_record_id=CL0004; submitted_at=2026-04-13; order_id=O00004; customer_id=C0004; rating=<blank>/<blank>; text="Delivery fee reimbursement requested following two missed appointments. Fee refunded; no product replacement."; order_status=delivered; order_date=2026-03-16; promised_delivery_date=2026-03-30; delivered_date=2026-03-30.
- `F0178`: source=post_delivery_survey; source_record_id=SRC0012; submitted_at=2026-04-14; order_id=O00004; customer_id=C0004; rating=<blank>/<blank>; text="First slot was cancelled that morning. Second time nobody came. Third crew was great."; order_status=delivered; order_date=2026-03-16; promised_delivery_date=2026-03-30; delivered_date=2026-03-30.

### `narrative_estimate_change_not_represented` (2 affected rows)

Basis: Narrative refers to a changed estimate, but orders contains only one promised_delivery_date. Earlier promises cannot be verified from these two tables.

Record IDs: F0032 | F0033

- `F0032`: source=product_review; source_record_id=SRC0032; submitted_at=2026-05-12; order_id=O00010; customer_id=C0010; rating=1/5; text="The website said it was in stock. Then the estimate moved by a month."; order_status=cancelled; order_date=2026-04-09; promised_delivery_date=2026-04-23; delivered_date=<blank>.
- `F0033`: source=customer_care; source_record_id=CT0017; submitted_at=2026-05-07; order_id=O00010; customer_id=C0010; rating=<blank>/<blank>; text="Customer asked to cancel after shipment estimate changed. Offered an alternative in stock; customer declined and requested a refund."; order_status=cancelled; order_date=2026-04-09; promised_delivery_date=2026-04-23; delivered_date=<blank>.

### `narrative_possible_external_purchase` (1 affected rows)

Basis: Narrative explicitly refers to a purchase from a different shop. Confirm whether it belongs in this feedback export.

Record IDs: F0176

- `F0176`: source=product_review; source_record_id=EXT0176; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=1/5; text="I need help with a purchase from a different shop.".

### `possible_duplicate_export` (4 affected rows)

Basis: The same source record, order, date, source, and normalized text recur. Confirm export logic before deduplicating.

Record IDs: F0002 | F0012 | F0177 | F0178

- `F0002`: source=post_delivery_survey; source_record_id=SRC0002; submitted_at=2026-04-02; order_id=O00001; customer_id=C0001; rating=<blank>/<blank>; text="Easy to book and they arrived within the window. Still deciding about the comfort.". Related: F0002 | F0177.
- `F0177`: source=post_delivery_survey; source_record_id=SRC0002; submitted_at=2026-04-02; order_id=O00001; customer_id=C0001; rating=<blank>/<blank>; text="Easy to book and they arrived within the window. Still deciding about the comfort.". Related: F0002 | F0177.
- `F0012`: source=post_delivery_survey; source_record_id=SRC0012; submitted_at=2026-04-14; order_id=O00004; customer_id=C0004; rating=<blank>/<blank>; text="First slot was cancelled that morning. Second time nobody came. Third crew was great.". Related: F0012 | F0178.
- `F0178`: source=post_delivery_survey; source_record_id=SRC0012; submitted_at=2026-04-14; order_id=O00004; customer_id=C0004; rating=<blank>/<blank>; text="First slot was cancelled that morning. Second time nobody came. Third crew was great.". Related: F0012 | F0178.

### `product_review_linked_to_cancelled_order` (2 affected rows)

Basis: The data guide says a review export may mention a cancelled order; source does not prove product use. Review context without treating rating as sentiment truth.

Record IDs: F0015 | F0032

- `F0015`: source=product_review; source_record_id=SRC0015; submitted_at=2026-04-22; order_id=O00005; customer_id=C0005; rating=5/5; text="Please cancel this one, I ordered the bigger version instead."; order_status=cancelled; order_date=2026-03-20; promised_delivery_date=2026-04-03; delivered_date=<blank>.
- `F0032`: source=product_review; source_record_id=SRC0032; submitted_at=2026-05-12; order_id=O00010; customer_id=C0010; rating=1/5; text="The website said it was in stock. Then the estimate moved by a month."; order_status=cancelled; order_date=2026-04-09; promised_delivery_date=2026-04-23; delivered_date=<blank>.

### `product_review_without_confirmed_product_use` (1 affected rows)

Basis: The narrative says the box has not been opened. A product_review source is not proof that the product was used.

Record IDs: F0173

- `F0173`: source=product_review; source_record_id=EXT0173; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=3/5; text="Have not opened the box yet.".

### `reused_exact_text_across_source_records` (24 affected rows)

Basis: Exact normalized text appears under different source_record_id values. It may be boilerplate, sparse genuine feedback, or duplication.

Record IDs: F0075 | F0139 | F0140 | F0141 | F0142 | F0143 | F0144 | F0145 | F0146 | F0147 | F0148 | F0149 | F0150 | F0151 | F0152 | F0153 | F0154 | F0155 | F0156 | F0157 | F0158 | F0159 | F0160 | F0167

- `F0140`: source=customer_care; source_record_id=CT0006; submitted_at=2026-04-14; order_id=O00004; customer_id=C0004; rating=<blank>/<blank>; text="Customer followed up asking for an update on the existing case. No new issue recorded.". Related: F0140 | F0144 | F0148 | F0154 | F0156 | F0157.
- `F0144`: source=customer_care; source_record_id=CT0015; submitted_at=2026-05-04; order_id=O00009; customer_id=C0009; rating=<blank>/<blank>; text="Customer followed up asking for an update on the existing case. No new issue recorded.". Related: F0140 | F0144 | F0148 | F0154 | F0156 | F0157.
- `F0148`: source=customer_care; source_record_id=CT0025; submitted_at=2026-05-28; order_id=O00015; customer_id=C0015; rating=<blank>/<blank>; text="Customer followed up asking for an update on the existing case. No new issue recorded.". Related: F0140 | F0144 | F0148 | F0154 | F0156 | F0157.
- `F0154`: source=customer_care; source_record_id=CT0037; submitted_at=2026-06-22; order_id=O00021; customer_id=C0021; rating=<blank>/<blank>; text="Customer followed up asking for an update on the existing case. No new issue recorded.". Related: F0140 | F0144 | F0148 | F0154 | F0156 | F0157.
- `F0156`: source=customer_care; source_record_id=CT0042; submitted_at=2026-07-03; order_id=O00024; customer_id=C0024; rating=<blank>/<blank>; text="Customer followed up asking for an update on the existing case. No new issue recorded.". Related: F0140 | F0144 | F0148 | F0154 | F0156 | F0157.
- `F0157`: source=customer_care; source_record_id=CT0045; submitted_at=2026-07-11; order_id=O00026; customer_id=C0026; rating=<blank>/<blank>; text="Customer followed up asking for an update on the existing case. No new issue recorded.". Related: F0140 | F0144 | F0148 | F0154 | F0156 | F0157.
- `F0139`: source=customer_care; source_record_id=CT0003; submitted_at=2026-04-06; order_id=O00002; customer_id=C0002; rating=<blank>/<blank>; text="Customer referred to the earlier conversation and asked when the next step would happen.". Related: F0139 | F0143 | F0149 | F0150 | F0152 | F0159.
- `F0143`: source=customer_care; source_record_id=CT0012; submitted_at=2026-04-26; order_id=O00007; customer_id=C0007; rating=<blank>/<blank>; text="Customer referred to the earlier conversation and asked when the next step would happen.". Related: F0139 | F0143 | F0149 | F0150 | F0152 | F0159.
- `F0149`: source=customer_care; source_record_id=CT0026; submitted_at=2026-05-29; order_id=O00015; customer_id=C0015; rating=<blank>/<blank>; text="Customer referred to the earlier conversation and asked when the next step would happen.". Related: F0139 | F0143 | F0149 | F0150 | F0152 | F0159.
- `F0150`: source=customer_care; source_record_id=CT0029; submitted_at=2026-06-05; order_id=O00017; customer_id=C0017; rating=<blank>/<blank>; text="Customer referred to the earlier conversation and asked when the next step would happen.". Related: F0139 | F0143 | F0149 | F0150 | F0152 | F0159.
- `F0152`: source=customer_care; source_record_id=CT0034; submitted_at=2026-06-17; order_id=O00020; customer_id=C0020; rating=<blank>/<blank>; text="Customer referred to the earlier conversation and asked when the next step would happen.". Related: F0139 | F0143 | F0149 | F0150 | F0152 | F0159.
- `F0159`: source=customer_care; source_record_id=CT0052; submitted_at=2026-07-31; order_id=O00031; customer_id=C0031; rating=<blank>/<blank>; text="Customer referred to the earlier conversation and asked when the next step would happen.". Related: F0139 | F0143 | F0149 | F0150 | F0152 | F0159.
- `F0075`: source=post_delivery_survey; source_record_id=SRC0075; submitted_at=2026-06-25; order_id=O00022; customer_id=C0022; rating=<blank>/<blank>; text="Fine.". Related: F0075 | F0167.
- `F0167`: source=product_review; source_record_id=EXT0167; submitted_at=2026-09-20; order_id=<blank>; customer_id=<blank>; rating=3/5; text="Fine.". Related: F0075 | F0167.
- `F0141`: source=customer_care; source_record_id=CT0007; submitted_at=2026-04-15; order_id=O00004; customer_id=C0004; rating=<blank>/<blank>; text="Follow-up on the same request. Agent reviewed previous notes and sent the current status.". Related: F0141 | F0142 | F0145 | F0146 | F0147 | F0151 | F0153 | F0155 | F0158 | F0160.
- `F0142`: source=customer_care; source_record_id=CT0010; submitted_at=2026-04-22; order_id=O00006; customer_id=C0006; rating=<blank>/<blank>; text="Follow-up on the same request. Agent reviewed previous notes and sent the current status.". Related: F0141 | F0142 | F0145 | F0146 | F0147 | F0151 | F0153 | F0155 | F0158 | F0160.
- `F0145`: source=customer_care; source_record_id=CT0016; submitted_at=2026-05-05; order_id=O00009; customer_id=C0009; rating=<blank>/<blank>; text="Follow-up on the same request. Agent reviewed previous notes and sent the current status.". Related: F0141 | F0142 | F0145 | F0146 | F0147 | F0151 | F0153 | F0155 | F0158 | F0160.
- `F0146`: source=customer_care; source_record_id=CT0020; submitted_at=2026-05-16; order_id=O00012; customer_id=C0012; rating=<blank>/<blank>; text="Follow-up on the same request. Agent reviewed previous notes and sent the current status.". Related: F0141 | F0142 | F0145 | F0146 | F0147 | F0151 | F0153 | F0155 | F0158 | F0160.
- `F0147`: source=customer_care; source_record_id=CT0023; submitted_at=2026-05-24; order_id=O00014; customer_id=C0014; rating=<blank>/<blank>; text="Follow-up on the same request. Agent reviewed previous notes and sent the current status.". Related: F0141 | F0142 | F0145 | F0146 | F0147 | F0151 | F0153 | F0155 | F0158 | F0160.
- `F0151`: source=customer_care; source_record_id=CT0031; submitted_at=2026-06-09; order_id=O00018; customer_id=C0018; rating=<blank>/<blank>; text="Follow-up on the same request. Agent reviewed previous notes and sent the current status.". Related: F0141 | F0142 | F0145 | F0146 | F0147 | F0151 | F0153 | F0155 | F0158 | F0160.
- `F0153`: source=customer_care; source_record_id=CT0036; submitted_at=2026-06-21; order_id=O00021; customer_id=C0021; rating=<blank>/<blank>; text="Follow-up on the same request. Agent reviewed previous notes and sent the current status.". Related: F0141 | F0142 | F0145 | F0146 | F0147 | F0151 | F0153 | F0155 | F0158 | F0160.
- `F0155`: source=customer_care; source_record_id=CT0040; submitted_at=2026-06-29; order_id=O00023; customer_id=C0023; rating=<blank>/<blank>; text="Follow-up on the same request. Agent reviewed previous notes and sent the current status.". Related: F0141 | F0142 | F0145 | F0146 | F0147 | F0151 | F0153 | F0155 | F0158 | F0160.
- `F0158`: source=customer_care; source_record_id=CT0050; submitted_at=2026-07-27; order_id=O00030; customer_id=C0030; rating=<blank>/<blank>; text="Follow-up on the same request. Agent reviewed previous notes and sent the current status.". Related: F0141 | F0142 | F0145 | F0146 | F0147 | F0151 | F0153 | F0155 | F0158 | F0160.
- `F0160`: source=customer_care; source_record_id=CT0053; submitted_at=2026-08-01; order_id=O00031; customer_id=C0031; rating=<blank>/<blank>; text="Follow-up on the same request. Agent reviewed previous notes and sent the current status.". Related: F0141 | F0142 | F0145 | F0146 | F0147 | F0151 | F0153 | F0155 | F0158 | F0160.

## Files

- `check_summary.csv` includes both positive and zero-count checks.
- `deterministic_failures.csv` contains record-level hard failures and evidence.
- `review_flags.csv` contains record-level review candidates and evidence.
- `missingness_by_context.csv` reports field missingness overall and by feedback source or order status.
- `input_metadata.csv` records row counts and input MD5 hashes.

# Decision log

Blank workspace for your own reasoning. Add entries only as you make decisions.

## Entry template

- Date / version:
- Question or ambiguity:
- Evidence inspected:
- Decision and reason:
- Alternative considered / trade-off:
- Remaining uncertainty:
- What would cause me to revise this:

## Discovery data-quality exclusions

- Date / version: 2026-11-12 / discovery preparation v1
- Question or ambiguity: How should an unusable blank narrative and two exact duplicate exports be handled without altering the source data?
- Evidence inspected: `F0168` has blank `text`. `F0177` matches `F0002` on every field except `feedback_id`. `F0178` matches `F0012` on every field except `feedback_id`.
- Decision and reason: Keep `data/raw/feedback.csv` unchanged. Exclude `F0168` from the derived analysis table because no semantic content is available. Exclude `F0177` and `F0178` as exact duplicates, retaining the first lower-ID records `F0002` and `F0012` as canonical records.
- Alternative considered / trade-off: Keeping all rows would preserve export volume but would count identical exported content twice. Deleting raw rows would lose provenance and reproducibility.
- Remaining uncertainty: These decisions apply only to the three reviewed records. Repeated generic text under different source records is not automatically a duplicate.
- What would cause me to revise this: Recovering source text for `F0168`, or source-system evidence that either duplicate export represents a distinct event that must be counted separately.

## Judgment review batch 1: sparse and questionable-scope feedback

- Date / version: 2026-11-12 / discovery preparation v2
- Question or ambiguity: Should `F0175`, `F0176`, and `F0173` remain eligible for analysis when their text is empty-like, possibly out of scope, or does not establish product use?
- Evidence inspected: `F0175` contains only `N/A`. `F0176` says the purchase was from a different shop and has no order or customer link. `F0173` says the box has not been opened and has no order or customer link.
- Decision and reason: Exclude `F0175` from semantic analysis because it contains no substantive feedback, while retaining it in the quality-decision register as a pipeline and survey-engagement exception. Retain `F0176` for future analysis but keep its business scope and attribution under investigation. Retain `F0173` in the analysis dataset, while recording that it does not establish product use and may not support meaningful product-experience sentiment or taxonomy insight.
- Alternative considered / trade-off: Excluding all three would create a cleaner semantic corpus but would hide potentially useful signals about scope control, survey completion, and the difference between an export source and an experienced product. Including all three without limitations would overstate their interpretability.
- Remaining uncertainty: The sandbox provides no source-system evidence to resolve whether `F0176` belongs to this business. Sentiment and taxonomy eligibility rules have not yet been designed, so retention in the analysis dataset does not predetermine later classification treatment.
- What would cause me to revise this: Source-system confirmation of `F0176` attribution, recovered substantive survey text for `F0175`, or a later documented eligibility rule for sentiment or taxonomy analysis.

## Judgment review batch 2: substantive feedback with customer but no order link

- Date / version: 2026-11-12 / discovery preparation v3
- Question or ambiguity: Can substantive feedback support text analysis when `customer_id` is present but `order_id` is missing?
- Evidence inspected: `F0021`, `F0063`, and `F0095` are the only current records with a blank `order_id`, a nonblank `customer_id`, and substantive non-sentinel text. Their narratives contain usable feedback, but no order can be verified from these two fields.
- Decision and reason: Retain all three records for taxonomy and sentiment analysis with an `include_with_limitation` quality disposition. Do not use them for order-, product-, journey-, or cost-level attribution. In a real source system, route them for linkage recovery rather than inferring an order from narrative content.
- Alternative considered / trade-off: Excluding them would produce a fully order-linked corpus but discard substantive customer language. Including them without a limitation could cause unsupported operational or financial attribution.
- Remaining uncertainty: The correct order and product are unavailable in this sandbox. Retention for text analysis does not authorize filling those missing fields.
- What would cause me to revise this: Verified source-system linkage, evidence that the text is out of scope, or a later analysis whose unit of observation requires complete order linkage.

## Judgment review batch 3: missing customer and order linkage

- Date / version: 2026-11-12 / discovery preparation v4
- Question or ambiguity: How should `F0167`, `F0169`, `F0170`, `F0171`, `F0172`, and `F0174` be handled when both `customer_id` and `order_id` are blank?
- Evidence inspected: Each record contains nonblank customer language but has no customer or order linkage. `F0170`, for example, contains a cancellation request but cannot be connected to an order in the supplied tables.
- Decision and reason: Retain all six records in taxonomy and sentiment scope with an `include_with_linkage_exception` quality disposition. Do not infer missing identifiers or use the records for customer-, order-, product-, journey-, or cost-level attribution. Add them to an exceptions ledger for investigation. Treat a pipeline or export linkage problem as a working hypothesis rather than an observed cause.
- Alternative considered / trade-off: Excluding the records would remove potentially useful customer language and hide an operational data-quality problem. Including them without limitations would create unsupported attribution and an incomplete end-to-end analysis.
- Remaining uncertainty: Missing linkage could result from an integration defect, source configuration, anonymous feedback, timing, or another process not represented in this sandbox. Taxonomy and sentiment eligibility does not guarantee that every record will contain enough evidence for a non-neutral classification.
- What would cause me to revise this: Recovered customer or order links, confirmation that a record is intentionally anonymous or out of scope, or a later documented eligibility rule that excludes a specific type of interaction.

## Judgment review batch 4: product-review exports for cancelled orders

- Date / version: 2026-11-12 / discovery preparation v5
- Question or ambiguity: Should `F0015` and `F0032` remain eligible when their source is `product_review` but their linked orders were cancelled before delivery?
- Evidence inspected: `F0015` contains a request to cancel one item after ordering a larger version and links to cancelled order `O00005`. `F0032` describes an in-stock expectation followed by a one-month estimate change and links to cancelled order `O00010`. Neither order has a delivered date.
- Decision and reason: Retain both records in taxonomy and sentiment scope because the cancellation intent and pre-delivery order experience are informative. Do not treat the source label or rating as proof of product use or product-experience sentiment. Preserve their order linkage for possible later operational analysis.
- Alternative considered / trade-off: Excluding them would make the review source more consistent with product-use feedback but would discard useful evidence about the purchase and cancellation journey. Including them without a boundary could misattribute order-experience feedback to product performance.
- Remaining uncertainty: The current sandbox can support linked descriptive analysis later, but the narratives alone do not establish complete operational cost, causality, preventability, or savings. Real-world cost analysis would require complete event and accounting data at the correct grain.
- What would cause me to revise this: Evidence that either export is out of scope, a later sentiment eligibility rule specific to product use, or a later analysis whose defined population excludes cancelled orders.

## Judgment review batch 5: narrative delivery history beyond structured dates

- Date / version: 2026-11-12 / discovery preparation v6
- Question or ambiguity: Should `F0012`, `F0013`, `F0014`, `F0032`, and `F0033` remain eligible when their narratives describe missed appointments or changed estimates that the single structured promised and delivered dates cannot reconstruct?
- Evidence inspected: `F0012`, `F0013`, and `F0014` all link to order `O00004` and describe the same broader delivery journey across survey, care, and claim touchpoints. `F0032` and `F0033` link to cancelled order `O00010` and describe a changed estimate. The order table contains only one promised date and, where applicable, one delivered date; it contains no attempt-level history.
- Decision and reason: Retain all five records in taxonomy and sentiment scope. Treat their narratives as evidence of the reported customer experience while recording that the structured order dates cannot verify or reconstruct every delivery attempt or prior estimate. Once a taxonomy exists, its outputs may help prioritize linked claims or operational records for further investigation.
- Alternative considered / trade-off: Excluding these records would privilege simplified structured fields over richer customer narratives. Treating every row as an independent incident would inflate the apparent frequency of problems described across the same journey.
- Remaining uncertainty: The exact attempt sequence and earlier promises cannot be verified from these two tables. `F0012`, `F0013`, and `F0014` are separate touchpoints but not necessarily separate underlying failures. Taxonomy signals can support investigation but do not prove a claim cause or operational defect.
- What would cause me to revise this: Access to event-level delivery history, evidence of incorrect linkage, or later analysis rules that define a different incident or journey grain.

## Judgment review batch 6: repeated text across distinct source records

- Date / version: 2026-11-12 / discovery preparation v7
- Question or ambiguity: Should exact repeated text under different source records be deduplicated or retained?
- Evidence inspected: Twenty-three unresolved records share exact normalized text with another record, but their source records and, for the care summaries, their linked orders differ. Twenty-two are agent-style care follow-up summaries using three repeated phrases. `F0075` is a sparse direct survey response (`Fine.`) that matches unlinked review `F0167`.
- Decision and reason: Retain all records as separate touchpoints and flag them as template-like or sparse repeated text. Do not automatically deduplicate them because the source records and journeys differ. Do not treat the repeated rows as independent underlying incidents without journey review. Exclude the agent-authored care summaries from the first direct-customer sentiment run while retaining them for later operational taxonomy and journey analysis.
- Alternative considered / trade-off: Deduplicating by text would reduce boilerplate volume but would erase distinct operational touchpoints. Treating every repeated row as an independent issue would inflate incident and theme frequency.
- Remaining uncertainty: Identical wording could reflect templates, separate legitimate follow-ups, or an export process not fully represented in the sandbox. The exact incident relationship must be resolved at the journey or source-record grain, not from text equality alone.
- What would cause me to revise this: Source-system evidence that any records are duplicate exports, or a later analysis definition that intentionally excludes template-like summaries from its population.

## Exploratory global-sentiment pilot and scope decision

- Date / version: 2026-11-14 / sentiment pilot v1
- Question or ambiguity: Should the exploratory global-sentiment workflow be expanded to all 67 direct-VoC records before taxonomy design?
- Evidence inspected: A reproducible pilot sampled five product reviews and five post-delivery surveys from ten distinct journey proxies. The model produced categorical sentiment, polarity, verbatim evidence, and rationale without ratings or journey context. Human review exposed boundary questions involving mixed versus neutral sentiment, factual expected-service outcomes, cancellation requests, and polarity intensity.
- Decision and reason: Finalize the ten pilot records with adjudicated human labels, exact evidence, and rationale, but do not expand global-sentiment review to all 67 direct-VoC records at this stage. Treat sentiment as an attribute that may later accompany taxonomy labels, not as a taxonomy branch or a prerequisite for taxonomy discovery. Move next to taxonomy design because identifying what customers discuss is more actionable for the learning objective than scaling a single global sentiment label.
- Alternative considered / trade-off: Running and reviewing all 67 records could provide a larger sentiment distribution and more prompt feedback, but without a defined business use case or held-out evaluation set it would add review effort without establishing model accuracy or an actionable taxonomy.
- Remaining uncertainty: The pilot is too small to estimate sentiment prevalence or model performance, and it did not test an `insufficient_evidence` example. The numeric polarity scale remains a heuristic rather than a calibrated measure.
- What would cause me to revise this: A later business question requiring sentiment monitoring, aspect-level sentiment, escalation prioritization, or formal model evaluation against journey-grouped human labels.

## Direct-VoC open coding pass 1

- Date / version: 2026-11-15 / taxonomy discovery open coding v1
- Question or ambiguity: How should the first direct-customer open codes be cleaned without turning exploratory observations into a final taxonomy or embedding sentiment and unsupported causes in the labels?
- Evidence inspected: Sixteen direct-VoC records from nine sampled journey candidates produced 23 cleaned code rows. The cleaned export was compared with the earlier draft retained in Google Drive revision history and with the exact customer-language evidence in each row.
- Decision and reason: Preserve the cleaned annotations as the human open-coding Pass 1. Keep one row per provisional concept and retain feedback ID, journey ID, customer text, exact evidence, interpretation, uncertainty, and coding status. Remove positive and negative sentiment from topic labels; replace intent-implying language such as `misleading` with evidence-grounded mismatch wording; and mark vague responses as `low_information` rather than inferring a specific experience. Revise `F0088` to the observation-level `uneven_cushion_condition`, revise `F0082` to `delivery_access_constraint` rather than inferring a long handling time, and treat `F0056` as absence of a reported issue rather than proof of delivery performance. Treat these codes as inputs to consolidation, not as approved taxonomy categories.
- Alternative considered / trade-off: Publishing only a polished taxonomy would be simpler but would hide the qualitative reasoning that produced it. Publishing every rough worksheet revision would preserve more history but add noise and could make superseded judgments look current. The chosen approach preserves the cleaned annotations and documents the material revisions.
- Remaining uncertainty: Some provisional codes may still be too broad and will require consolidation decisions. Review flags include `F0055` (`product_experience_complaint`), `F0004` (`product_replacement` and overlapping aesthetic evidence), and `F0005` (`customer_service_experience` and `post_delivery`). The operational timing question attached to `F0082` remains a possible future measure, not an observed duration. Possible operational causes recorded in interpretations remain hypotheses, not observed findings.
- What would cause me to revise this: A consolidation pass that merges, splits, renames, or excludes a provisional code; separate review of linked care and claim records; evidence from additional journeys; or a documented taxonomy rule that changes the appropriate concept grain.

## Direct-VoC code consolidation pass 2

- Date / version: 2026-11-15 / taxonomy code consolidation v1
- Question or ambiguity: How should the 23 provisional open-code assignments be standardized before designing a taxonomy hierarchy, while preserving Rui's judgments and the evidence behind them?
- Evidence inspected: Twenty-three Pass 1 code assignments across sixteen direct-VoC records and nine journey candidates, including exact excerpts, interpretations, uncertainties, decisions, rationales, and supported business questions.
- Decision and reason: Approve Pass 2 as the reviewed consolidation checkpoint. The 23 assignments resolve to 20 normalized concepts through 14 renames, 3 merges, and 6 keeps. Preserve every assignment as a row so each normalized concept remains traceable to its journey, feedback ID, evidence, and decision rationale. This checkpoint standardizes the working concepts but does not establish a final hierarchy or taxonomy.
- Alternative considered / trade-off: Continuing to refine wording could improve consistency at the margins, but it would delay the main learning objective. Moving forward now allows definitions, inclusion rules, and exclusion rules to expose which names or grains still need revision through use.
- Remaining uncertainty: `P2-08` supports an observed stock-availability mismatch, not a verified inventory or availability-system error. The 20 concepts come from a small synthetic sample and are not an exhaustive representation of Article customers or operations.
- What would cause me to revise this: Ambiguous application during taxonomy design or testing, additional direct-VoC evidence that requires a merge or split, or later operational context that changes the appropriate concept grain.

## Taxonomy v0.1 design approval

- Date / version: 2026-11-16 / taxonomy v0.1
- Question or ambiguity: How should the 20 consolidated concepts be organized into an actionable first taxonomy while keeping topic, sentiment, ownership, and data quality distinct?
- Evidence inspected: The reviewed Pass 2 concepts, their supporting feedback excerpts and journey IDs, Rui's proposed parent and leaf groupings, and definition-level boundary review.
- Decision and reason: Approve a five-parent working hierarchy covering Customer Care, Delivery, Product Experience, Shopping Experience, and Feedback Collection. Retain 19 concepts as testable taxonomy labels and defer `low_information_survey_response` as a data-quality or eligibility flag. Preserve definitions, inclusion rules, exclusion rules, likely owners, ambiguity notes, and source record IDs for each concept. Rui explicitly approved the five remaining boundary decisions before the version was marked ready to test.
- Alternative considered / trade-off: A smaller three-parent structure was simpler but grouped unrelated customer-care, availability, and survey-collection topics under CS Operations. A more detailed hierarchy could improve ownership precision but would overfit this small synthetic discovery sample.
- Remaining uncertainty: Taxonomy v0.1 has not yet been evaluated on fresh journey-grouped records. Its coverage, boundary clarity, and model reproducibility cannot be inferred from the discovery examples used to design it.
- What would cause me to revise this: Repeated human-model disagreement, low label coverage, overlapping definitions, a high unknown rate, or new customer language that does not fit an existing concept.

## Taxonomy v0.1 evaluation and v0.2 iteration

- Date / version: 2026-11-16 / taxonomy evaluation v0.1 and taxonomy v0.2
- Question or ambiguity: Did v0.1 provide clear classifier boundaries and sufficient coverage on fresh direct-VoC journeys?
- Evidence inspected: Ten direct-VoC records from five randomly selected fresh journey groups, blind human labels, separate model outputs, exact evidence, reviewer notes, raw and adjudicated comparisons, and unknown/gap flags.
- Decision and reason: Preserve the raw human review, then record a separate approved adjudication. Three uses of `C16 Product value perception` were removed because price-to-value evidence was absent, and three gap flags were corrected. The adjudicated sample achieved complete human-model agreement for the active labels that appeared, while both reviewers identified a 60% unknown/gap rate. Treat this as evidence that represented label boundaries were clear in this small sample but v0.1 coverage was narrow.
- Alternative considered / trade-off: Reporting only the raw 0.824 micro-F1 would mix annotation-boundary corrections with model error. Reporting the adjudicated 1.00 metrics without the raw review would hide the learning process and overstate confidence.
- Remaining uncertainty: The sample contains only ten records, five journeys, and four of nineteen active v0.1 labels. The same interactive model helped draft the taxonomy and review adjudication, so the result is not an independent production benchmark.
- What would cause me to revise this: A new journey-grouped holdout, a second independent annotator, lower per-label performance, or additional feedback that changes the value of the provisional concepts.

- Date / version: 2026-11-16 / taxonomy v0.2
- Question or ambiguity: Which uncovered topics should become provisional concepts rather than be forced into existing labels?
- Evidence inspected: `F0008`, `F0066`, `F0059`, `F0060`, and `F0095`, with `F0067` retained as insufficient at feedback-record grain.
- Decision and reason: Add four provisional concepts: Product size or space fit; Product odor or off-gassing; Missing product component; and Product imagery or included-items mismatch. Keep them provisional because each is supported by only one held-out journey, although each has a plausible action owner and business use.
- Alternative considered / trade-off: Leaving all four in an unknown bucket would avoid overfitting but would not demonstrate how coverage evidence feeds taxonomy iteration. Treating them as fully validated would overstate the synthetic sample.
- Remaining uncertainty: The additions have not been tested on a new holdout and should not be included in a production performance claim.
- What would cause me to revise this: New examples that validate, broaden, merge, split, or retire a provisional label.

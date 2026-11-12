# Cost and commercial evidence boundaries

All amounts are fictional CAD. Taxes are omitted throughout. These are practice accounting conventions, not Article's unit economics.

## What each number means

- Orders contain booked item subtotal before discount, delivery fees, initial product COGS, and initial fulfillment cost. The initial fulfillment cost is a deliberately simplified flat assumption for delivered orders. Cancelled-before-shipping orders have zero COGS and fulfillment cost. Order amounts are not net revenue and do not include later ledger entries.
- Financial events are positive magnitudes. Their `entry_type` determines direction. `item_refund`, `partial_item_refund`, `delivery_fee_refund`, `price_adjustment`, and `goodwill_credit` reduce revenue in this exercise. `return_fee_collected` increases revenue. `remedy_cost` and `reverse_logistics_cost` are additional expenses, beyond original fulfillment and product COGS.
- A remedy entry is a bundled incremental amount for the remedy recorded, potentially including replacement goods, shipping, a part, or a service visit. Its components are unavailable. Do not add another assumed replacement COGS or shipping amount to that same bundle.
- Contacts record handling minutes. The separate fictional loaded support rate is CAD 0.80/minute. Support cost may be estimated as minutes multiplied by that rate. Support cost is NOT already in the financial ledger. It is an estimate, not a recorded payout, and varying the rate is appropriate.
- Missing financial entries mean no entry is present in this toy ledger. They do not prove that an issue has no economic consequence, especially if a claim is still open.

## Avoid misleading totals

Refunds and support expenses are different financial concepts. If you combine them, label the measure explicitly (for example, recorded revenue concessions plus incremental expense); do not call every dollar operational cost. Price adjustments may be commercially appropriate and are not automatically failure costs. A refunded sale and the original sale must not both be counted as lost revenue.

The data lacks inventory recovery, resale proceeds, tax, payment fees, customer acquisition expense, and fixed overhead. Returned-item COGS has not been reversed and recovered inventory value is unknown. You cannot claim full net profitability. For cancelled orders, the ledger refunds the item amount only; delivery-fee reconciliation is incomplete. Flag this if attempting complete cash reconciliation.

Multiple feedback rows, contacts, claims, or ledger events can belong to one order. A direct many-to-many join will multiply amounts. Keep each table's grain visible. Do not attribute the full order cost to every feedback theme independently and then sum those theme totals.

## Customer value and intervention trade-offs

Customer identifiers support linking the observed orders in this extract. This is a partial order window, not a complete customer history. `first_order_date` is profile metadata and may predate the extract. Observed revenue, observed repeat purchase, and estimated future lifetime value are different measures. The pack supplies no authoritative CLV, retention effect, or causal savings estimate.

Any future-value estimate, intervention cost, expected reduction in failures, or retention uplift would be an analyst assumption requiring a stated basis and sensitivity range. No intervention experiment is present. No observed difference proves causation. If you propose an intervention, distinguish the problem's observed financial burden from the portion plausibly preventable by that intervention.

The enriched feedback sample, tiny product catalog, simplified finances, and authored text support demonstrating a method. They cannot establish Article's actual issue rates, supplier performance, costs, customer value, or expected savings.

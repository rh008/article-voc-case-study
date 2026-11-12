# Build validation

- feedback: unique feedback_id; 144 rows
- contacts: unique contact_id; 54 rows
- customers: unique customer_id; 160 rows
- cost_assumptions: unique assumption_id; 1 rows
- orders: unique order_id; 272 rows
- claims: unique claim_id; 16 rows
- financial_events: unique transaction_id; 21 rows
- products: unique product_id; 8 rows
- Nonblank foreign keys valid in discovery and combined data.
- October append rows have disjoint primary keys and respect the cutoff.
- Basic order and case chronology valid.
- SQLite integrity check passed; all database row counts match CSV.
- R scripts not executed: Rscript unavailable in preparation environment.

These checks verify packaging and structural integrity, not taxonomy correctness or operational realism. Financial completeness limitations are documented in COST_NOTES.md.

# Runbook: monthly reconciliation

Deeper month-over-month reconciliation across all fee categories, including statement-vs-ledger
checks. This is the primary discrepancy-catching run.

## Steps

1. **Set scope:** the latest closed month vs. baseline = prior month **and** trailing
   3-month average. See [period-over-period](../reconciliation/period-over-period.md).
2. **Gather sources** — for the monthly run, try to use **all** available, because
   cross-source mismatch is the strongest signal:
   - Ledger view: [Analytics / dbt](../data-sources/analytics-dbt.md) or
     [Snowflake](../data-sources/snowflake.md)
   - Billed view: [statement files](../data-sources/statement-files.md) in `data/<partner>/`
3. **Canonicalize** every billed invoice line into the
   [canonical Wise taxonomy](../domain/wise-taxonomy.md) via each partner's
   [crosswalk](../data-sources/invoice-mapping.md) (`map-invoice` skill). Collect **unmapped**
   lines separately. This is what makes the billed and ledger views comparable.
4. **Aggregate** by `partner` × `wise_category` × `wise_subcategory` × `wise_fee_type` ×
   `currency`. Normalise variable fees; keep flat fees absolute
   ([fee classes](../domain/fee-taxonomy.md)).
5. **Period-over-period flag** every group against [thresholds](../reconciliation/thresholds.md).
6. **Statement vs. ledger** — per partner, reconcile billed totals against ledger totals **in
   canonical space**; flag mismatches as **high** severity.
7. **Line-item diff** every candidate to find and quantify the drivers
   ([line-item diff](../reconciliation/line-item-diff.md)).
8. **Report:** write `reports/YYYY-MM-DD-monthly.md` + terminal summary via `fee-report`.
   Sort flags by severity; include evidence + inferred cause; include the unmapped-lines section.

## Quality checks before finalising

- Did any closed prior month change since last run (late-arriving rows)? Note it.
- Are all partners in the [registry](../domain/partner-banks.md) represented? A missing partner
  may mean missing data, not zero fees.
- How many lines were **unmapped**? High unmapped coverage means the
  [crosswalk](../data-sources/invoice-mapping.md) needs extending before trusting totals.

Related: [daily recon](daily-recon.md), [triage](triage-flagged-item.md).

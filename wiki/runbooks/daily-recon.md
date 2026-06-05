# Runbook: daily reconciliation

Quick day-over-day check to catch immediate anomalies in daily-charged fees.

## Steps

1. **Set scope:** today (or the latest closed day) vs. baseline = same weekday in prior weeks
   + trailing average. See [period-over-period](../reconciliation/period-over-period.md).
2. **Pick data source** (in priority order, use what's available):
   1. [Analytics / dbt](../data-sources/analytics-dbt.md)
   2. [Snowflake](../data-sources/snowflake.md)
   3. [Statement files](../data-sources/statement-files.md) in `data/<partner>/`
   If none available → write a report saying so and stop (see step 7).
3. **Canonicalize** raw invoice lines into the
   [canonical Wise taxonomy](../domain/wise-taxonomy.md) using each partner's
   [crosswalk](../data-sources/invoice-mapping.md) (the `map-invoice` skill). Collect
   **unmapped** lines separately — surface, don't drop. (Ledger sources may already be
   canonical; statement PDFs always need this step.)
4. **Aggregate** daily fees by `wise_category` × `wise_subcategory` × `wise_fee_type` ×
   `currency`. Normalise variable fees by [volume driver](../domain/glossary.md).
5. **Compare & flag** using [thresholds](../reconciliation/thresholds.md). Daily run focuses
   on variable fee types — wire / per-txn / FX ([fee classes](../domain/fee-taxonomy.md)).
6. **Explain candidates** with [line-item diff](../reconciliation/line-item-diff.md)
   (keep it brief on daily runs — top drivers only).
7. **Report:** write `reports/YYYY-MM-DD-daily.md` and print a terminal summary via the
   `fee-report` skill. Include the unmapped-lines section. Always produce a report, even if
   "no flags" or "no data".

## Time budget

Daily is meant to be fast — prefer a shallow line-item pass; defer deep investigation to
[triage](triage-flagged-item.md) when the banker asks.

Related: [monthly recon](monthly-recon.md), [method overview](../reconciliation/method-overview.md).

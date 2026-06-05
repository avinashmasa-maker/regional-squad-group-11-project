# Runbook: triage a flagged item

Deep-dive a single flagged discrepancy — either from a report or because the banker points at
a specific bank/fee.

## Steps

1. **Restate the flag:** bank, fee_type, currency, period, the observed vs. baseline numbers,
   and severity from [thresholds](../reconciliation/thresholds.md).
2. **Confirm it's real, not a data artifact:**
   - late-arriving rows in a closed period?
   - mapping/taxonomy change ([fee taxonomy](../domain/fee-taxonomy.md))?
   - currency/FX conversion effect?
   - one source incomplete?
3. **Full [line-item diff](../reconciliation/line-item-diff.md)** — exhaustive, not just top
   drivers. Bucket into new / dropped / changed and quantify each.
4. **Compare to contract expectation:** check the bank's expected profile / contractual rates
   in [partner-banks](../domain/partner-banks.md). Is the new rate contractually allowed?
5. **Cross-source confirm:** statement vs. ledger
   ([statement files](../data-sources/statement-files.md) vs.
   [Snowflake](../data-sources/snowflake.md) / [dbt](../data-sources/analytics-dbt.md)).
6. **Conclude** with one of: *expected (explain)* / *likely over-charge (evidence)* /
   *needs bank follow-up (what to ask)*. Include the escalation contact from
   [partner-banks](../domain/partner-banks.md) if follow-up is needed.
7. **Record** the conclusion in the report and, if it changes how we should flag in future,
   note it in the [thresholds tuning log](../reconciliation/thresholds.md).

Related: [method overview](../reconciliation/method-overview.md), [monthly recon](monthly-recon.md).

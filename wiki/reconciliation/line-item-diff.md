# Reconciliation: line-item difference

Drill into individual fee line items to explain a candidate discrepancy from
[period-over-period](period-over-period.md) — or to investigate a specific bank/fee on demand.

## Goal

Turn "Bank A SWIFT fees up 40% MoM" into a concrete cause: *which* line items changed, by how
much, and likely why.

## Procedure

1. **Scope** to the flagged `bank` × `fee_type` × `currency` and the two periods being
   compared (current vs. baseline).
2. **Pull line items** for both periods from the [data source](../data-sources/analytics-dbt.md).
   Prefer the most granular available (raw descriptions / codes).
3. **Match line items across periods.** Group by a stable key — `description`/code, or
   normalised fee-type. Produce three buckets:
   - **New** — present this period, absent in baseline
   - **Dropped** — present in baseline, absent now
   - **Changed** — present in both, amount or per-unit rate differs beyond
     [tolerance](thresholds.md)
4. **Quantify** each bucket's contribution to the total delta (so the biggest drivers surface
   first).
5. **Infer likely cause** for the top drivers:
   - rate change (per-unit up, volume flat)
   - volume change (per-unit flat, count up)
   - new charge type / duplicate charge
   - one-off ad-hoc / investigation fee
   - currency / FX effect
6. **Cross-check sources** where possible: statement vs. ledger
   ([statement files](../data-sources/statement-files.md) vs.
   [Snowflake](../data-sources/snowflake.md)). A figure that disagrees between sources is the
   strongest discrepancy signal.

## Output per driver

line-item description, period A amount, period B amount, Δ, % of total Δ, inferred cause,
confidence. Feeds `fee-report` and [triage](../runbooks/triage-flagged-item.md).

Related: [method overview](method-overview.md), [analytics/dbt](../data-sources/analytics-dbt.md).

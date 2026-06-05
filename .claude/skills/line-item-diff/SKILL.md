---
name: line-item-diff
description: Drill into individual banking-fee line items to explain a flagged discrepancy — find new/dropped/changed charges and infer the cause (rate change, volume, duplicate, ad-hoc). Use when asked to investigate why a fee changed, break down a fee difference, or analyze line-item differences for a bank/fee type.
---

# Line-item diff

Explanation step. Given a candidate (a `bank` × `fee_type` × `currency` flagged by
`period-compare`, or one named by the banker), find the specific line items driving the
difference.

## Procedure

Follow [`wiki/reconciliation/line-item-diff.md`](../../../wiki/reconciliation/line-item-diff.md):

1. Scope to the candidate and the two periods (current vs. baseline).
2. Pull the most granular line items for both periods from the
   [data source](../../../wiki/data-sources/analytics-dbt.md) — prefer dbt models, else
   [Snowflake](../../../wiki/data-sources/snowflake.md), else
   [statements](../../../wiki/data-sources/statement-files.md).
3. Match line items across periods → buckets: **new**, **dropped**, **changed** (beyond
   [tolerance](../../../wiki/reconciliation/thresholds.md)).
4. Quantify each item's contribution to the total Δ; sort biggest first.
5. Infer likely cause per top driver (rate change / volume / new or duplicate charge / ad-hoc /
   FX) with a confidence level.
6. Where two sources exist, cross-check statement vs. ledger — disagreement is the strongest
   signal.

## Output

Per driver: description, period-A amount, period-B amount, Δ, % of total Δ, inferred cause,
confidence. Return for the report; don't write the report here. For deep single-item
investigations, follow [triage](../../../wiki/runbooks/triage-flagged-item.md).

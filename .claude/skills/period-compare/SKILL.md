---
name: period-compare
description: Compare banking fees across periods (month-over-month or day-over-day) to flag candidate fee discrepancies by bank and fee type. Use when asked to compare fees between periods, run a MoM/DoD fee comparison, or surface fees that moved beyond tolerance.
---

# Period compare (MoM / DoD)

Period-over-period comparison step. Produces a list of candidate discrepancies for the
`line-item-diff` skill to explain.

## Procedure

Follow [`wiki/reconciliation/period-over-period.md`](../../../wiki/reconciliation/period-over-period.md):

<!-- 1. Pull aggregated fees grouped by `bank` × `fee_type` × `currency` × `period` from the chosen
   [data source](../../../wiki/data-sources/snowflake.md), for the current period + baseline
   history. -->
1. Normalise **variable** fees by their volume driver; keep **flat** fees absolute. (Which is
   which: [fee taxonomy](../../../wiki/domain/fee-taxonomy.md).)
2. Compute abs Δ and % Δ vs. the baseline (default: prior period **and** trailing 3-period avg).
3. Apply [thresholds](../../../wiki/reconciliation/thresholds.md); emit candidates that breach
   tolerance, plus any new/dropped `bank`×`fee_type` combos.
4. Classify each candidate's signal type and assign severity.

## Output

A table of candidates: `bank`, `fee_type`, `currency`, current, baseline, abs Δ, % Δ, signal,
severity. Return this for downstream steps; do not write the report here.

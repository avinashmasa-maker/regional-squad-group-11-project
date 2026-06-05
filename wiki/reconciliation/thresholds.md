# Reconciliation: thresholds & tolerances

What counts as a discrepancy worth flagging. Tuned to avoid alert fatigue (too low → noise)
and misses (too high → real over-charges slip through).

> TODO: confirm all numbers with the banker. Values below are **defaults** for the scaffold.

## Default tolerances

| Fee class | Flag when… |
|---|---|
| **Flat** fees (maintenance, minimums) | any change ≠ 0 (after rounding) |
| **Variable** fees (per-txn, wire, FX) | per-unit rate change > **5%** OR abs change > **TODO currency amount** |
| **New** bank×fee_type combo | always flag |
| **Dropped** bank×fee_type combo | always flag |
| **Ad-hoc / investigation** fees | any occurrence > **TODO amount** |

## Materiality floor

Ignore deltas below an absolute floor to suppress rounding noise:

> TODO: set per currency, e.g. ignore abs Δ < 1.00 USD-equivalent.

## Confidence & severity

Each flagged item gets a **severity** the report sorts by:

- **High** — flat fee changed, new charge type, or statement-vs-ledger mismatch
- **Medium** — variable rate change beyond tolerance with no volume explanation
- **Low** — small or partially-explained movement, shown for awareness

## Tuning log

> Record threshold changes here with date + reason, so tuning is auditable.
> - 2026-06-05 — initial defaults set (scaffold).

Related: [period-over-period](period-over-period.md), [line-item diff](line-item-diff.md).

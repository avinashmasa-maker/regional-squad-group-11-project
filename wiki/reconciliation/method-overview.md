# Reconciliation: method overview

Two complementary strategies for finding fee discrepancies. Use both: the first finds *where*
something looks wrong fast; the second explains *what* and *why*.

## 1. Period-over-period (the fast indicator)

Compare aggregated fees for the current period against prior periods (MoM / DoD). Any
category or bank whose total moves beyond [tolerance](thresholds.md) is a candidate. Cheap,
catches gross anomalies immediately. Details: [period-over-period](period-over-period.md).

## 2. Line-item difference (the explanation)

For each candidate from step 1 — or on demand — drill into individual line items to find the
specific charges that drive the difference: new fee types, rate changes, duplicate charges,
volume spikes. Details: [line-item diff](line-item-diff.md).

## When to use which

| Situation | Strategy |
|---|---|
| Routine daily / monthly run | Period-over-period first, then line-item on candidates |
| Banker points at a specific suspicious bank/fee | Go straight to line-item diff |
| Statement vs. ledger mismatch | Line-item diff across the two sources |

## Normalisation rule

Before comparing a **variable** fee across periods, normalise by its volume driver (e.g.
fee-per-transaction), so growth in volume isn't mistaken for a fee hike. Flat fees are
compared directly. See [fee taxonomy](../domain/fee-taxonomy.md) for which is which.

## Output

Every method feeds the same report — see the `fee-report` skill and
[runbooks](../runbooks/daily-recon.md). A flagged item is always a **candidate for human
review** with evidence attached, never an asserted error.

Related: [thresholds](thresholds.md), [triage](../runbooks/triage-flagged-item.md).

# Reconciliation: period-over-period (MoM / DoD)

Compare aggregated fees for the current period against prior periods to surface immediate
indicators of discrepancy.

## Inputs

Aggregated fees grouped by `bank` × `fee_type` × `currency` × `period`, from any
[data source](../data-sources/analytics-dbt.md). Pull enough history for a stable baseline:

- **Monthly (MoM):** current month + at least the prior 12 months.
- **Daily (DoD):** current day vs. same weekday in prior weeks (fees are often weekly-seasonal)
  and vs. the trailing average.

## Procedure

1. **Aggregate** current and comparison periods to the same grain.
2. **Normalise variable fees** by their [volume driver](../domain/glossary.md) →
   compute fee-per-unit. Flat fees stay as absolute totals.
   (Which is which: [fee taxonomy](../domain/fee-taxonomy.md).)
3. **Compute deltas** per group: absolute change and % change vs. the chosen baseline
   (prior period and/or trailing average).
4. **Apply [thresholds](thresholds.md).** Anything exceeding tolerance → candidate.
5. **Classify the signal**, e.g.:
   - Flat fee changed at all → high suspicion
   - New `bank`×`fee_type` combo that didn't exist before → flag
   - A combo that disappeared → flag (under-billing or mapping change)
   - Fee-per-unit jumped while volume flat → likely rate change
6. **Hand candidates to [line-item diff](line-item-diff.md)** for explanation.

## Baseline choice

> TODO: confirm preferred baseline with the banker — prior single period, trailing N-period
> average, or both. Default below.

Default: compare against **both** the immediately prior period **and** the trailing
3-period average; flag if either comparison breaches tolerance.

## Output per candidate

`bank`, `fee_type`, `currency`, current value, baseline value, abs Δ, % Δ, signal type. This
is what `fee-report` tabulates.

Related: [method overview](method-overview.md), [thresholds](thresholds.md).

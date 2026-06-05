# Fee taxonomy notes

Companion to the [canonical Wise taxonomy](wise-taxonomy.md). The authoritative list of
`wise_category / wise_subcategory / wise_fee_type` lives there. **This page** covers the one
cross-cutting property the reconciliation logic needs: each fee type's **class** (flat vs.
variable) and why it matters.

> Mapping *raw partner line items* onto canonical fee types is **not** done here — that lives
> in the per-partner [crosswalk CSVs](../data-sources/invoice-mapping.md). This page is about
> how to *treat* a canonical fee type once a line has been mapped.

## Fee classes

| Class | Examples (`wise_fee_type`) | Behaviour | How reconciliation treats it |
|---|---|---|---|
| **Flat** | `account_maintenance`, `min_balance_shortfall` | Stable per period | Compare absolute totals; any change is suspicious |
| **Variable** | `swift_out`, `swift_in`, `txn_processing`, `fx_spread` | Scales with a volume driver | Normalise by the driver (per-unit) before comparing |
| **Irregular** | `investigation_adhoc` | One-off / sporadic | Any occurrence above the floor is worth a look |

The class per fee type is recorded in the [wise-taxonomy](wise-taxonomy.md) table.

## Why class matters

A *variable* fee should be normalised against its
[volume driver](glossary.md) before a [period-over-period](../reconciliation/period-over-period.md)
comparison, so volume growth isn't mistaken for a rate hike. A *flat* fee that changes at all
is immediately suspicious. See [thresholds](../reconciliation/thresholds.md).

Related: [canonical Wise taxonomy](wise-taxonomy.md),
[invoice mapping](../data-sources/invoice-mapping.md), [glossary](glossary.md).

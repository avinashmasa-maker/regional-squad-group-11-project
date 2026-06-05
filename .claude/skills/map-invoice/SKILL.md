---
name: map-invoice
description: Translate a banking partner's raw invoice line items into Wise's canonical taxonomy (wise_category/subcategory/fee_type) using that partner's crosswalk CSV. Use when canonicalizing a partner statement before reconciliation, or when asked to map/classify invoice lines to Wise fee types. Routes unrecognized lines to an unmapped bucket.
---

# Map invoice (raw → canonical)

The translation step. Given a partner and its extracted invoice line items, apply the
partner's crosswalk to emit canonical rows + a list of unmapped lines. This is the only place
mapping logic lives; `reconcile-fees` calls it before comparison.

## Inputs

- `partner` — slug, e.g. `citi` (locates `mappings/<partner>.csv` and `data/<partner>/`)
- raw line items: `partner_category`, `partner_subcategory`, `description`, `amount`,
  `currency`, optional `volume`, `period` — typically parsed from a PDF per
  [statement files](../../../wiki/data-sources/statement-files.md)

## Procedure

Follow [`wiki/data-sources/invoice-mapping.md`](../../../wiki/data-sources/invoice-mapping.md):

1. **Load** `mappings/<partner>.csv` (skip `#` comment lines). Validate the header matches the
   column contract.
2. **Validate targets:** every `wise_category/subcategory/fee_type` in the CSV must exist in
   [`wiki/domain/wise-taxonomy.md`](../../../wiki/domain/wise-taxonomy.md). Report rows that
   don't — don't use them.
3. **Match each line** to the first crosswalk row that fits (rows are pre-ordered specific →
   broad; first match wins):
   - narrow by `partner_category`/`partner_subcategory` when present;
   - test `partner_line_item_pattern` against `description` per `match_type`
     (`exact` | `contains` | `regex`, case-insensitive).
4. **Emit canonical row** on match: `(partner, wise_category, wise_subcategory, wise_fee_type,
   amount, currency, period, volume?)` — carrying the raw `description` for traceability.
5. **Unmapped** on no match: add to the unmapped list with the raw fields. **Never drop.**

## Output

- `canonical[]` — mapped rows in Wise taxonomy space
- `unmapped[]` — raw lines with no crosswalk match (the banker extends the CSV from these)
- `warnings[]` — invalid-target rows, overlapping/shadowed patterns

Return these to the caller; do not aggregate or write a report here. To add a partner, see
[onboard a partner](../../../wiki/runbooks/onboard-partner.md).

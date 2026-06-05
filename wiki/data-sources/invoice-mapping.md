# Invoice mapping (per-partner crosswalks)

How raw partner invoice lines are translated into the
[canonical Wise taxonomy](../domain/wise-taxonomy.md). This is the layer that lets many
partners — each with its own invoice vocabulary — be reconciled together and linked to Wise's
own fee records.

## One CSV per partner

Each partner has a crosswalk at `mappings/<partner>.csv` (e.g. `mappings/citi.csv`). It maps
that partner's category / subcategory / line-item text onto canonical Wise fields.

## Column contract

The header is fixed (copy from `mappings/_TEMPLATE.csv`):

| Column | Meaning |
|---|---|
| `partner_category` | The partner's top-level category, as printed on the invoice |
| `partner_subcategory` | The partner's subcategory |
| `partner_line_item_pattern` | Text matched against the raw line-item description |
| `match_type` | How to match the pattern: `exact` \| `contains` \| `regex` |
| `wise_category` | Canonical category — must exist in [wise-taxonomy](../domain/wise-taxonomy.md) |
| `wise_subcategory` | Canonical subcategory — must exist in wise-taxonomy |
| `wise_fee_type` | Canonical leaf fee type — must exist in wise-taxonomy |
| `notes` | Free text (contract ref, caveats) |

Lines beginning with `#` are comments and ignored.

## Match semantics

For each extracted invoice line, find the first matching crosswalk row:

1. Narrow by `partner_category` / `partner_subcategory` if the invoice exposes them; otherwise
   match on description alone.
2. Test `partner_line_item_pattern` against the description per `match_type`:
   - `exact` — full string equals (case-insensitive, trimmed)
   - `contains` — substring (case-insensitive)
   - `regex` — regular-expression search
3. **Order matters:** more specific rows should appear above broader ones; first match wins.
4. On match, emit a canonical row:
   `(wise_category, wise_subcategory, wise_fee_type, amount, currency, period)`.

## Unmapped lines — never drop silently

Any invoice line that matches **no** row goes to an **unmapped** bucket. The
[report](../../.claude/skills/fee-report/SKILL.md) lists unmapped lines so the banker extends
the CSV. This is the intended way the mapping grows over time — coverage improves run by run.

## Validation

- Every `wise_*` value in a crosswalk must exist in
  [wise-taxonomy](../domain/wise-taxonomy.md). Flag rows that don't.
- Warn on duplicate/overlapping patterns where a broader row precedes a more specific one
  (the specific one can never win).

## Adding a partner

See [onboard a partner](../runbooks/onboard-partner.md). In short: copy `_TEMPLATE.csv` →
`mappings/<partner>.csv`, fill rows, add a [registry](../domain/partner-banks.md) entry and a
[profile page](../domain/partners/citi.md). No skill/code changes needed.

Related: [statement files](statement-files.md), [wise-taxonomy](../domain/wise-taxonomy.md),
the `map-invoice` skill.

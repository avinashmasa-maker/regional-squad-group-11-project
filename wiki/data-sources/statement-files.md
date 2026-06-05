# Data source: Statement / invoice files (PDF)

Bank statements or fee invoices dropped into [`data/`](../../data/) as files. Use this when
the source of truth is what the bank actually billed (vs. what Wise's ledger expected) — this
is often the **most authoritative** view for catching over-charges.

## Where files go — one folder per partner

`data/<partner>/`, one file per statement. Contents are git-ignored (may be sensitive).

**Naming convention:** `data/<partner>/<partner>_<YYYY-MM>_statement.pdf`

The per-partner folder is how the agent **discovers** partners (alongside
`mappings/<partner>.csv`). To add one, see [onboard a partner](../runbooks/onboard-partner.md).

## Available statements

| Partner | Folder | Period coverage |
|---|---|---|
| Citi | `data/citi/` | 2025-01 … 2025-12 (monthly) |

> Add a row as more partners are onboarded.

## Reading the statements

These are **PDFs**, not structured data — extract, then map to canonical fields:

1. List `data/<partner>/`; pick files for the period being reconciled.
2. Read each PDF (use the Read tool — it extracts PDF text; for many pages pass a page range).
3. Parse the raw fee line items (partner_category / subcategory / description / amount /
   currency / volume as printed).
4. **Canonicalize** each line via the partner's
   [crosswalk](invoice-mapping.md) (the `map-invoice` skill) → `wise_category /
   wise_subcategory / wise_fee_type`. Unmapped lines are surfaced, not dropped.
5. Compare canonical totals against the ledger view ([Snowflake](snowflake.md) /
   [dbt](analytics-dbt.md)) — a mismatch is a prime discrepancy.

## Raw fields to extract per line item

(Before canonicalization — these feed the [crosswalk](invoice-mapping.md).)

- `period` — month the statement covers (from the filename / statement header)
- `partner` — from the folder/filename, e.g. `citi`
- `partner_category`, `partner_subcategory` — as printed, if the invoice exposes them
- `description` — raw line-item text as printed
- `amount`, `currency`
- `volume` — optional driver (count / notional) if the statement breaks it out

## Gotchas

> TODO (confirm against the Citi PDFs): which pages hold the fee schedule vs. cover/legal
> pages; how line items are laid out (table vs. free text); subtotal/footer rows to skip;
> currency; whether OCR is needed if any pages are scanned images rather than text.

Related: [period-over-period](../reconciliation/period-over-period.md),
[triage a flagged item](../runbooks/triage-flagged-item.md).

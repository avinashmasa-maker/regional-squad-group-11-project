# Partner profile: Citi

Invoice-specific knowledge for Citi — how to read its statements and where its crosswalk
lives. The agent reads this before parsing Citi PDFs.

- **Statements:** `data/citi/citi_YYYY-MM_statement.pdf` (monthly).
  Available: 2025-01 … 2025-12.
- **Format:** PDF — extract text/tables with the Read tool before mapping. See
  [statement files](../../data-sources/statement-files.md).
- **Crosswalk:** [`mappings/citi.csv`](../../data-sources/invoice-mapping.md) — Citi terms →
  [canonical Wise taxonomy](../wise-taxonomy.md).

## Invoice layout

Observed from the 2025 statements (account **36468078**, customer **WISE PAYMENTS LTD**,
correspondent `940 US`, invoice currency **USD**):

- Charges are grouped into **product groups**: Funds Transfer Debits, Funds Transfer Credits,
  FT Investigations, ACH Services, CitiDirect, Account Services, Payment Account Services.
- Each line item shows a **unit rate × volume = charge**; totals roll up per group then overall.
- Most fees are **variable** (per txn / item / message / case); `Account Maintenance` and
  `CitiDirect Maintenance` are **flat** monthly.

> TODO (confirm by re-reading the PDFs directly): exact pages of the fee schedule; whether any
> months differ in layout; any subtotal/footer rows to skip; whether any pages are scanned
> images needing OCR.

## Citi vocabulary → Wise

The literal Citi line-item strings and their canonical targets live in
[`mappings/citi.csv`](../../data-sources/invoice-mapping.md) — currently populated
**provisionally** from the observed invoice. This page documents *how to read* Citi invoices;
the CSV holds the *mapping data*.

> TODO: reconcile `mappings/citi.csv` against the banker's authoritative Citi→Wise mapping
> spreadsheet and drop the "provisional" notes once confirmed.

## Expected fee profile

From the Dec-vs-Nov 2025 comparison: total monthly charges ~USD 100k–120k, dominated by
outbound transfer debits, balance-reporting SWIFT messages, and investigations. Per-unit rates
were stable MoM; totals move with volume.

> TODO: contractual rates per line item, typical ranges, seasonality — to judge whether a
> flagged change is real.

## Escalation

> TODO: Citi relationship contact + internal owner for confirmed discrepancies.

Related: [partner registry](../partner-banks.md), [invoice mapping](../../data-sources/invoice-mapping.md).

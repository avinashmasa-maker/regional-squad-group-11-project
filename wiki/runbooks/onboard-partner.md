# Runbook: onboard a new banking partner

Add a partner so the agent can reconcile its fees — **template fill, no code changes**. The
skills discover partners from `data/*/` and `mappings/*.csv`.

Use `<partner>` = a short lowercase slug (e.g. `citi`, `jpmorgan`).

## Steps

1. **Statements.** Create `data/<partner>/` and drop the invoices in, named
   `<partner>_YYYY-MM_statement.pdf` (see [statement files](../data-sources/statement-files.md)).

2. **Crosswalk.** Copy `mappings/_TEMPLATE.csv` → `mappings/<partner>.csv`. Fill one row per
   partner line-item → canonical Wise fields, following the
   [column contract](../data-sources/invoice-mapping.md). Put specific patterns above broad
   ones. Every `wise_*` value must exist in [wise-taxonomy](../domain/wise-taxonomy.md) — add
   missing fee types there first.

3. **Profile page.** Copy [`partners/citi.md`](../domain/partners/citi.md) →
   `wiki/domain/partners/<partner>.md`. Document the invoice layout / quirks; point to the
   crosswalk. Replace all TODOs.

4. **Registry.** Add a row for the partner in [partner-banks](../domain/partner-banks.md)
   linking to its profile page and crosswalk.

5. **Index (optional).** If the profile is significant, link it from
   [`wiki/index.md`](../index.md).

6. **Smoke test.** Run a reconciliation scoped to the partner; confirm lines canonicalize and
   that unmapped lines (if any) surface in the report so the crosswalk can be extended.

## Coverage grows over time

Start with the obvious mappings. Each run's **unmapped** bucket
([invoice mapping](../data-sources/invoice-mapping.md)) tells you which rows to add next —
iterate until coverage is high.

Related: [invoice mapping](../data-sources/invoice-mapping.md),
[monthly recon](monthly-recon.md).

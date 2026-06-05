---
name: reconcile-fees
description: Run a banking-fee reconciliation for Wise — flag fee discrepancies charged by partner/correspondent banks for a daily or monthly period. Use when asked to reconcile bank fees, check for fee discrepancies/over-charges, or run the daily/monthly fee recon. Orchestrates period comparison, line-item diff, and report generation.
---

# Reconcile fees (orchestrator)

Top-level skill. Runs the full reconciliation loop by reading the wiki and delegating to the
other skills. **Do not hardcode logic — read the wiki and follow it.**

## Arguments

- `period` — `daily` or `monthly` (default: `monthly`)
- optional `partner` to scope to one partner (else process all discovered)
- optional `wise_fee_type` to scope a targeted run

## Procedure

1. **Orient.** Read [`wiki/index.md`](../../../wiki/index.md), then the runbook for the period:
   [`daily-recon`](../../../wiki/runbooks/daily-recon.md) or
   [`monthly-recon`](../../../wiki/runbooks/monthly-recon.md). Follow that runbook — it governs
   the rest.
2. **Discover partners.** Find partners from `data/*/` folders and `mappings/*.csv` (cross-ref
   the [registry](../../../wiki/domain/partner-banks.md)). Scope to `partner` arg if given.
3. **Choose data source.** Probe availability in priority order and follow the matching page:
   - [Analytics / dbt](../../../wiki/data-sources/analytics-dbt.md) (`search_dbt_models`)
   - [Snowflake](../../../wiki/data-sources/snowflake.md) (`sf-reader`)
   - [Statement files](../../../wiki/data-sources/statement-files.md) (PDFs in `data/<partner>/`)
   If none are available, skip to step 7 and still produce a report stating "no data source".
4. **Canonicalize.** For each partner's raw invoice lines, call the `map-invoice` skill to
   translate them into the [canonical Wise taxonomy](../../../wiki/domain/wise-taxonomy.md)
   via `mappings/<partner>.csv`. Keep the **unmapped** list for the report. (Ledger sources may
   already be canonical — skip mapping there.)
5. **Period comparison.** Use the `period-compare` skill on the canonical rows to flag
   candidate groups (in `wise_*` space).
6. **Explain.** For each candidate, use the `line-item-diff` skill to find and quantify drivers
   (depth per the runbook — shallow for daily, exhaustive for monthly + statement-vs-ledger).
7. **Report.** Use the `fee-report` skill to write `reports/YYYY-MM-DD-<period>.md` and print a
   terminal summary. Include the unmapped-lines section so the crosswalk can be extended.

## Rules

- Read-only data access only.
- Every flagged item is a **candidate for human review** with evidence — never assert an error.
- Always produce a well-formed report, even when there are no flags or no data, so runs are
  reproducible.
- Where the wiki says `TODO`, that knowledge is missing — surface it to the banker rather than
  inventing values.

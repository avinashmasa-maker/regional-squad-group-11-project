# Wiki index — the agent's brain

**Start here.** This is the navigation hub for the Banking-Fee Reconciliation Agent. Read the
pages relevant to your task, then act on what they say. Pages cross-link each other; follow
the links rather than guessing.

## Domain knowledge
- [Canonical Wise taxonomy](domain/wise-taxonomy.md) — the partner-agnostic vocabulary everything maps to
- [Fee taxonomy notes](domain/fee-taxonomy.md) — fee classes (flat vs. variable) and why it matters
- [Partner registry](domain/partner-banks.md) — one row per banking partner → its profile + crosswalk
  - [Citi](domain/partners/citi.md)
- [Glossary](domain/glossary.md) — Wise + banking terms

## Data sources (how to get the numbers)
- [Snowflake](data-sources/snowflake.md) — `sf-reader` MCP: tables, columns, sample queries
- [Analytics / dbt](data-sources/analytics-dbt.md) — curated fee line-item models
- [Statement files](data-sources/statement-files.md) — partner invoices (PDF) in `data/<partner>/`
- [Invoice mapping](data-sources/invoice-mapping.md) — per-partner crosswalk CSVs → canonical taxonomy

## Reconciliation methods (how to find discrepancies)
- [Method overview](reconciliation/method-overview.md) — the two strategies & when to use each
- [Period-over-period](reconciliation/period-over-period.md) — MoM / DoD comparison rules
- [Line-item diff](reconciliation/line-item-diff.md) — drill into line-item differences
- [Thresholds](reconciliation/thresholds.md) — tolerances; what counts as a discrepancy

## Runbooks (step-by-step procedures)
- [Daily reconciliation](runbooks/daily-recon.md)
- [Monthly reconciliation](runbooks/monthly-recon.md)
- [Triage a flagged item](runbooks/triage-flagged-item.md)
- [Onboard a new banking partner](runbooks/onboard-partner.md)

---

## How to use this wiki

1. Identify the task (daily run? monthly run? investigate one flagged item?).
2. Open the matching **runbook** — it tells you which other pages to read and in what order.
3. Follow the runbook, consulting domain / data-source / method pages as it directs.
4. When knowledge is missing (marked `TODO`), stop and ask the banker — don't invent values.

> Maintainers: keep pages **small and single-purpose**. When you learn something durable
> (a new fee type, a table name, a better threshold), add it to the right page so future
> runs benefit.

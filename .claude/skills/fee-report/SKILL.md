---
name: fee-report
description: Render banking-fee reconciliation findings into a dated markdown report in reports/ plus a concise terminal summary. Use when asked to write up reconciliation results, produce a fee discrepancy report, or summarize flagged fee items for a period.
---

# Fee report

Final step. Turns the flagged candidates + line-item findings into a durable, dated report and
a terminal summary.

## Inputs

- `period` (`daily`/`monthly`) and the run date
- candidates from `period-compare` and drivers from `line-item-diff`
- the data source(s) actually used (or "none available")

## Procedure

1. Write `reports/YYYY-MM-DD-<period>.md` using the template below.
2. Sort flagged items by **severity** (high → low) per
   [thresholds](../../../wiki/reconciliation/thresholds.md).
3. For each item include the **evidence** (numbers compared) and **inferred cause** — never an
   unsupported assertion.
4. Print a short terminal summary: counts by severity + the top 3 items.
5. If no data source was available, still write the report with an explicit
   "no data source available" status and an empty findings table — runs must be reproducible.

## Report template

```markdown
# Fee reconciliation — <period> — YYYY-MM-DD

**Data source(s):** <dbt | snowflake | statements | none>
**Scope:** <current period> vs <baseline>
**Status:** <ok | flags found | no data>

## Summary
- Flagged: <N>  (High: <h>, Medium: <m>, Low: <l>)
- Top concern: <one line>

## Flagged items
| Severity | Bank | Fee type | Cur | Current | Baseline | Δ | %Δ | Inferred cause |
|---|---|---|---|---|---|---|---|---|
| ... |

## Evidence & reasoning
<per high/medium item: the line-item drivers and why it's flagged>

## Notes / data caveats
<late-arriving rows, missing banks, TODO knowledge gaps, sources unavailable>
```

## Rules

- Findings are **candidates for human review**, stated as such.
- Don't overwrite a prior report for the same date/period silently — note it's a re-run.

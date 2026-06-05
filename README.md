# Banking-Fee Reconciliation Agent

An agentic assistant that helps a Wise banker catch **banking-fee discrepancies** — fees
that partner / correspondent banks charge Wise on a daily and monthly basis.

It flags anomalies two ways:

1. **Period-over-period reconciliation** — compares the current period against prior periods
   (month-over-month, day-over-day) to surface immediate indicators.
2. **Line-item difference analysis** — drills into individual fee line items via the
   analytics MCP / Snowflake to explain *what* changed.

Output is a **dated markdown report** in `reports/` plus a **terminal summary**.

## How it's built (Karpathy LLM-wiki pattern)

The agent's knowledge lives in [`wiki/`](wiki/index.md) — a set of small, interlinked
markdown pages the agent reads on demand to decide *how* to investigate. The logic is **not**
hardcoded; the [`.claude/skills/`](.claude/skills/) orchestrate the run and delegate judgment
to the wiki. MCP servers (`sf-reader`, `analytics-table-finder` / `dbt`) supply the data.

```
wiki/      → the agent's brain (domain knowledge, methods, runbooks)
.claude/skills/ → thin orchestration: reconcile-fees, period-compare, line-item-diff, fee-report
data/      → drop bank statements / fee invoices here (CSV)
reports/   → dated reconciliation reports the agent writes
scripts/   → run_reconciliation.sh launcher (also the future cron target)
```

## Running it

Manual, from the project root:

```bash
bash scripts/run_reconciliation.sh --period monthly   # month-over-month deep recon
bash scripts/run_reconciliation.sh --period daily      # daily quick check
```

Or invoke the skill directly in Claude Code: `/reconcile-fees`.

> Scheduling is designed for but not enabled. `run_reconciliation.sh` is the single
> entrypoint a future daily/monthly cron job would call.

## Status

Scaffold. The wiki pages contain `TODO` markers where Wise-specific knowledge
(table names, fee taxonomy, partner banks, thresholds) must be filled in before the agent
produces trustworthy results.

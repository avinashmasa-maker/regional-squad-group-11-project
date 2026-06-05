# Data source: Analytics / dbt models

Curated, documented fee models for partner-bank fees. Two MCP tools:

- `analytics-table-finder` `search_dbt_models` — **semantic search** for models/columns.
  Give it a natural-language query; it returns matching models with schema, columns,
  descriptions, refs. Pass its output through as-is.
- `dbt` charting tools — for visualising results if useful.

## Discovering the right model

Start with searches like:

- `"partner bank fees charged to Wise, fee line items"`
- `"bank charges monthly reconciliation"`
- `"correspondent fees by bank and fee type"`

Record what you find here so the next run skips the search:

> TODO: list confirmed models.

| dbt model | Grain | Key columns | When to use |
|---|---|---|---|
| `???` | | | |

## Use when…

- a documented model already aggregates fees by bank / fee type / period, **and**
- its definitions match the [fee taxonomy](../domain/fee-taxonomy.md).

## Auth note

If `search_dbt_models` returns an authorization error, the analytics MCP isn't authenticated
in this session. Fall back to [statement files](statement-files.md), and tell the banker the
analytics source was unavailable.

Related: [line-item diff](../reconciliation/line-item-diff.md).

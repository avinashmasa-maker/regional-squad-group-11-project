# Data source: Analytics / dbt models

Curated, documented fee models — usually cleaner than raw Snowflake tables. Two MCP tools:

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

## Preferred over raw Snowflake when…

- a documented model already aggregates fees by bank / fee type / period, **and**
- its definitions match the [fee taxonomy](../domain/fee-taxonomy.md).

Otherwise fall back to [Snowflake](snowflake.md) and the canonical column mapping there.

## Auth note

If `search_dbt_models` returns an authorization error, the analytics MCP isn't authenticated
in this session. Fall back to [Snowflake](snowflake.md) or
[statement files](statement-files.md), and tell the banker the analytics source was
unavailable.

Related: [Snowflake](snowflake.md), [line-item diff](../reconciliation/line-item-diff.md).

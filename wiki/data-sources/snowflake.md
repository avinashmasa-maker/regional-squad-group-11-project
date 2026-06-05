# Data source: Snowflake (`sf-reader` MCP)

Read-only SQL access to Wise's warehouse via the `sf-reader` MCP `query` tool. Use this when
fee/ledger data lives in Snowflake tables.

> **Read-only.** Never attempt INSERT/UPDATE/DELETE/DDL. The tool rejects writes; don't try.

## Relevant tables

> TODO: fill in the actual fully-qualified tables. Discover them with a query like:
>
> ```sql
> SELECT TABLE_SCHEMA, TABLE_NAME
> FROM INFORMATION_SCHEMA.TABLES
> WHERE UPPER(TABLE_NAME) LIKE '%FEE%' OR UPPER(TABLE_NAME) LIKE '%CHARGE%'
> ORDER BY 1,2;
> ```
>
> Then record them here:

| Table (fully-qualified) | Grain | Key columns | Notes |
|---|---|---|---|
| `DB.SCHEMA.???` | one row per ? | `fee_date`, `bank`, `fee_type`, `amount`, `currency` | |

## Canonical columns (map your tables onto these)

The reconciliation expects to work with these logical fields — alias real columns to them:

- `period` — date or month the fee applies to
- `bank` — partner/correspondent ([partner-banks](../domain/partner-banks.md))
- `fee_type` — maps to [fee taxonomy](../domain/fee-taxonomy.md)
- `amount`, `currency`
- `volume_driver` (optional) — txn/wire count or FX notional for normalising variable fees

## Sample queries

**Monthly totals by bank + fee type (for MoM):**

```sql
-- TODO: replace table/columns with the real ones recorded above
SELECT DATE_TRUNC('month', fee_date) AS period,
       bank, fee_type, currency,
       SUM(amount) AS total_amount,
       COUNT(*)    AS line_items
FROM   DB.SCHEMA.FEES
WHERE  fee_date >= DATEADD('month', -13, CURRENT_DATE)
GROUP  BY 1,2,3,4
ORDER  BY 1,2,3;
```

**Daily totals (for DoD):** same, with `DATE_TRUNC('day', fee_date)` and a shorter window.

## Gotchas

> TODO: timezone of `fee_date`? multi-currency handling (convert to a base currency before
> comparing?)? late-arriving rows that change a closed period? Record findings here.

Related: [period-over-period](../reconciliation/period-over-period.md),
[analytics/dbt](analytics-dbt.md).

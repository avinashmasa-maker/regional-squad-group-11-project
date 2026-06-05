# Partner registry

The index of banking partners the agent reconciles. One row per partner, linking to its
**profile page** (how to read its invoices) and its **crosswalk CSV** (its terms → canonical
Wise taxonomy). Skills discover partners from `data/<partner>/` + `mappings/<partner>.csv`;
this page is the human-readable catalogue.

## Partners

| Partner | Slug | Statements | Profile | Crosswalk | Status |
|---|---|---|---|---|---|
| Citi | `citi` | `data/citi/` (2025-01 … 2025-12) | [profile](partners/citi.md) | `mappings/citi.csv` | mapping import pending |

> Add a row per partner. To onboard one, follow
> [onboard a partner](../runbooks/onboard-partner.md).

## Per-partner detail

Expected fee profile, contractual rates, seasonality, and escalation contacts live on each
partner's **profile page** (e.g. [Citi](partners/citi.md)), not here — this page stays a thin
index.

Related: [canonical Wise taxonomy](wise-taxonomy.md),
[invoice mapping](../data-sources/invoice-mapping.md),
[onboard a partner](../runbooks/onboard-partner.md).

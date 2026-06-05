---
name: fee-report
description: Render banking-fee reconciliation findings into a dated markdown report in reports/ plus a Slack-ready summary. Handles invoice analysis (extraction, mapping via map-invoice, flagging unmapped items) and period-over-period comparison with severity. Use when asked to write up reconciliation results, analyze a partner invoice, produce a fee discrepancy report, or summarize flagged fee items.
---

# Fee report

Final step in the reconciliation pipeline. Produces a durable dated report AND a Slack-ready
summary message. Combines invoice-mapping traceability with period-over-period discrepancy
analysis.

## Modes

- **Single-invoice analysis** — one period only, no comparison. Produces mapping table +
  unmapped flags + Slack summary.
- **Full comparison** — two periods. Adds period-over-period analysis, severity, line-item
  drivers on top of the mapping table.

## Inputs

- `partner` — slug (e.g. `citi`); determines which crosswalk and partner profile to use
- `period` (`daily`/`monthly`) and the run date
- Invoice metadata (extracted from source): partner name, invoice number, period, currency,
  total amount
- Canonical mapped rows from `map-invoice` (with any unmapped lines)
- Candidates from `period-compare` and drivers from `line-item-diff` (if comparison mode)
- The data source(s) actually used (or "none available")

## Procedure

1. **Extract invoice metadata** from the source documents:
   - Partner / bank name
   - Invoice number, if available
   - Invoice period
   - Currency
   - Total amount

2. **Receive mapped line items** from the `map-invoice` skill (which handles the crosswalk
   via `mappings/<partner>.csv`). Do not duplicate mapping logic here.

3. **Build the structured mapping table** showing the partner's original terms alongside the
   canonical Wise taxonomy targets — for traceability and human verification.

4. **Flag unmapped items** — any line from `map-invoice`'s unmapped bucket. Classify as:
   - Partner category/subcategory missing
   - No crosswalk match
   - Amount unclear
   - Looks like tax/adjustment/credit/correction without clear explanation

5. **Incorporate period-over-period findings** (if comparison mode):
   - Sort flagged items by **severity** (high → low) per
     [thresholds](../../../wiki/reconciliation/thresholds.md)
   - For each item include the **evidence** (numbers compared) and **inferred cause**
   - Classify: rate change, volume-driven, new/dropped, ad-hoc

6. **Volume cross-check against payments table:**
   - Query `sf-reader` for the payment count matching the report period:
     ```sql
     select count(*) as payment_count
     from analytics_db.global_currencies_integrations.payment
     where currency = '<invoice_currency>'
       and time_created >= '<period_start>'
       and time_created < '<period_end>'
       and type = 'REGULAR'
       and scheme = '<scheme>'
       and is_outgoing
       and metadata_swift_charge_bearer = 'SHAR';
     ```
   - Scheme mapping (partner → scheme): `citi` → `SWIFT_CITI`. Extend as new partners are
     added.
   - Sum the volumes from **outbound debit** line items in the invoice — fee types with class
     `Var (per-txn)` that are outbound debits (e.g., Repaired Debits, STP Book Debits,
     STP Chips/Fed, Treasury STP Book Debits).
   - Compare: if `abs(payment_count - invoice_volume_sum) / payment_count > 5%`, flag it.
     The 5% tolerance matches the variable-fee rate tolerance in thresholds.md.
   - If sf-reader is unavailable or errors, record "cross-check skipped — Snowflake
     unavailable" and proceed — never block report generation.
   - Run for **both periods** (baseline and current) when in comparison mode.

7. **Write report** to `reports/YYYY-MM-DD-<partner>-<current-period>-vs-<baseline>.md`
   using the template below.

8. **Print terminal summary:** counts by severity + the top 3 items + unmapped count.

9. **Generate Slack-ready message** in the format specified below.

10. If no data source was available, still write the report with an explicit "no data source
   available" status and an empty findings table — runs must be reproducible.

## Report template

```markdown
# Banking-Fee Reconciliation — <Partner>, <current period> vs <baseline>

- **Bank:** <full bank name> (<correspondent details>)
- **Account:** <account number>
- **Customer:** <customer name>
- **Currency:** <invoice currency>
- **Comparison:** <current period> vs <baseline>
- **Source:** <file paths or "none">
- **Run date:** YYYY-MM-DD
- **Result:** <clean | flags found | no data>

---

## Headline

| Metric | Baseline | Current | Abs Δ | % Δ |
|---|--:|--:|--:|--:|
| Total charges | ... | ... | ... | ... |

<brief narrative explaining the headline movement>

---

## Mapping table (invoice → Wise taxonomy)

| Partner Category | Partner Sub Category | Wise Category | Wise Sub Category | Fee Type | # Items | Amount | Notes |
|---|---|---|---|---|--:|---:|---|
| ... | ... | ... | ... | ... | ... | ... | ... |
| **TOTAL** | | | | | **<N>** | **<total>** | |

---

## Line-item comparison (normalised to fee-per-unit)

| Fee type | Class | Baseline rate | Current rate | Rate Δ% | Baseline vol | Current vol | Vol Δ% | Baseline charge | Current charge | Abs Δ | % Δ | Signal | Severity |
|---|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|---|
| ... | ... | ... | ... | ... | ... | ... | ... | ... | ... | ... | ... | ... | ... |
| **TOTAL** | | | | | **<N>** | **<N>** | | **<total>** | **<total>** | **<Δ>** | **<%>** | | |

---

## Service-group rollup

| Product group | Baseline vol | Current vol | Baseline | Current | Abs Δ | % Δ |
|---|--:|--:|--:|--:|--:|--:|
| ... | ... | ... | ... | ... | ... | ... |
| **TOTAL** | **<N>** | **<N>** | **<total>** | **<total>** | **<Δ>** | **<%>** |

---

## Candidates breaching tolerance

<analysis against thresholds.md>

---

## Volume cross-check (payments vs invoice)

| Source | Period | Count |
|---|---|--:|
| Snowflake (`payment` table) | <period> | <N> |
| Invoice (outbound debit line items) | <period> | <N> |
| **Δ** | | **<N> (<pct>%)** |

Status: <match | flag — divergence exceeds 5% | skipped — Snowflake unavailable>

---

## Unmapped / needs review

| Partner Category | Partner Sub Category | Description | Amount | Reason |
|---|---|---|---:|---|

---

## Evidence & reasoning

<per high/medium item: the line-item drivers and why it is flagged>

---

## Caveats & notes

<data caveats, TODO knowledge gaps, late-arriving rows, sources unavailable>
```

## Slack message format

After the report, produce a Slack-ready summary:

```text
<Partner> invoice analysis — <invoice period>

Total invoiced: <amount + currency>
Comparison: <current> vs <baseline>

Charges by Wise category:
- [Wise Category] / [Wise Sub Category]: [amount] — [brief explanation]
- ...

Flagged discrepancies: <N> (High: <h>, Medium: <m>, Low: <l>)
Volume cross-check: <payment_count> payments vs <invoice_vol> invoice items (<Δ%>) — <match|FLAG|skipped>
Top concern: <one line, or "None — clean period">

Items needing review:
- [item] — [reason]

Notes:
- Automated invoice categorisation using mappings/<partner>.csv crosswalk.
- Does not confirm the invoice is correct — candidates for human review.
- Full report: reports/<filename>.md
```

## Rules

- Findings are **candidates for human review**, stated as such.
- Do not claim the invoice is correct.
- Do not invent missing numbers.
- If totals do not reconcile, state that manual review is required.
- Do not overwrite a prior report for the same date/period silently — note it is a re-run.
- Never make unsupported assertions about causes.
- Mapping logic lives in `map-invoice` + `mappings/<partner>.csv` — do not duplicate it here.
- For partner-specific invoice layout guidance, see
  [`wiki/domain/partners/`](../../../wiki/domain/partners/).

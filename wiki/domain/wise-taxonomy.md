# Canonical Wise fee taxonomy

The **single, partner-agnostic vocabulary** every invoice is translated into before
reconciliation. All comparisons and links to Wise's own fee records happen in this space —
never in a partner's raw vocabulary. Each banking partner's invoice terms are mapped onto
these values via a [crosswalk CSV](../data-sources/invoice-mapping.md).

The taxonomy is three levels: `wise_category` → `wise_subcategory` → `wise_fee_type`.
`wise_fee_type` is the leaf key used everywhere downstream (it should be unique and stable).

## Source of truth

> **DECISION (TBD during build):** Is this taxonomy authoritative from
> [analytics (dbt)](../data-sources/analytics-dbt.md) — i.e. mirrors Wise's own fee
> records so invoice reconciliation lines up with what Wise booked — or hand-maintained here?
>
> Record the decision and (if analytics) the source model/table + refresh approach here once
> known. Until then this page is the working copy and crosswalks validate against it.

## Taxonomy

> Derived from the real Citi invoice line items (see the discovered Dec-vs-Nov report and
> [Citi profile](partners/citi.md)). Distinct rate structures are kept as separate fee types so
> per-unit normalisation in [period-over-period](../reconciliation/period-over-period.md) stays
> meaningful. **Verify against the banker's authoritative Wise taxonomy when available** — this
> is grounded in observed Citi data, not yet confirmed canonical.

| wise_category | wise_subcategory | wise_fee_type | Display name | Class | Meaning |
|---|---|---|---|---|---|
| Payments | Outbound Transfer | `outbound_repaired_debit` | Outbound Repaired Debit | variable (per txn) | Outbound debit requiring manual repair |
| Payments | Outbound Transfer | `outbound_stp_book_debit` | Outbound STP Book Debit | variable (per txn) | Straight-through book debit |
| Payments | Outbound Transfer | `outbound_stp_clearing_debit` | Outbound STP Clearing Debit (CHIPS/Fed) | variable (per txn) | STP debit via clearing (CHIPS/Fed) |
| Payments | Inbound Transfer | `inbound_credit_advice` | Inbound Credit with Advice | variable (per item) | Inbound credit with advice |
| Treasury | Outbound Transfer | `treasury_stp_book_debit` | Treasury STP Book Debit | variable (per txn) | Treasury straight-through book debit |
| Investigations | Inquiry | `investigation_moderate` | Investigation — Moderate | variable (per case) | Moderate-complexity inquiry/investigation |
| Investigations | Inquiry | `investigation_simple` | Investigation — Simple | variable (per case) | Simple inquiry/investigation |
| ACH | Block Service | `ach_block` | ACH Debit/Credit Block | variable (per item) | ACH debit/credit block |
| Reporting | Balance Reporting | `balance_reporting_swift` | Balance Reporting (SWIFT) | variable (per msg) | Balance-reporting SWIFT messages |
| Reporting | Statements | `interim_statement` | SWIFT Interim Statement | variable (per msg) | SWIFT interim statement |
| Reporting | Statements | `account_statement_hardcopy` | Account Statement — Hard Copy | variable (per item) | Manual hard-copy account statement |
| Account | Maintenance | `account_maintenance` | Account Maintenance | flat (monthly) | Account/relationship upkeep |
| Account | Maintenance | `platform_maintenance` | Platform Maintenance (CitiDirect) | flat (monthly) | Platform/portal maintenance (e.g. CitiDirect) |
| Protection | Fraud | `fvt_claim_protect` | FVT Claim Protect | variable (per item) | Fraud/claim protection fee |

## Rules

- Every `wise_fee_type` used in any `mappings/*.csv` **must** appear in this table. A crosswalk
  row pointing at an unknown fee type is an error to surface to the banker.
- Adding a fee type: add the row here first, then reference it from crosswalks.
- Every `wise_fee_type` row **must** carry a `Display name`. Downstream skills render the
  display name in human-facing output (Slack, reports) while keeping `wise_fee_type` as the
  stable key for crosswalk validation and matching.
- The flat/variable class drives normalisation in
  [period-over-period](../reconciliation/period-over-period.md).

Related: [invoice mapping](../data-sources/invoice-mapping.md),
[fee taxonomy notes](fee-taxonomy.md), [partner registry](partner-banks.md).

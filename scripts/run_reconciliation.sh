#!/usr/bin/env bash
# Manual launcher for the Banking-Fee Reconciliation Agent.
# Also the single entrypoint a future daily/monthly cron job would call.
#
# Usage:
#   bash scripts/run_reconciliation.sh --period daily
#   bash scripts/run_reconciliation.sh --period monthly   (default)
#
# This script does NOT do the reconciliation itself. It prints the instruction the agent
# should act on (read CLAUDE.md -> wiki -> run the /reconcile-fees skill). Wire it to your
# Claude Code invocation of choice, or run /reconcile-fees directly in the harness.

set -euo pipefail

PERIOD="monthly"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --period)
      PERIOD="${2:-}"
      shift 2
      ;;
    -h|--help)
      grep '^#' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      echo "Usage: $0 --period {daily|monthly}" >&2
      exit 2
      ;;
  esac
done

if [[ "$PERIOD" != "daily" && "$PERIOD" != "monthly" ]]; then
  echo "Invalid --period '$PERIOD' (expected: daily | monthly)" >&2
  exit 2
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUN_DATE="$(date +%F)"

echo "Banking-Fee Reconciliation"
echo "  period : $PERIOD"
echo "  date   : $RUN_DATE"
echo "  report : reports/${RUN_DATE}-${PERIOD}.md"
echo
echo "Agent instruction:"
echo "  Read CLAUDE.md, then run the /reconcile-fees skill with period=${PERIOD}."
echo "  Follow wiki/runbooks/${PERIOD}-recon.md."
echo
echo "(Scheduling note: point a daily/monthly cron at this script to automate.)"

# Keep REPO_ROOT referenced so callers can `cd` here if they wrap this script.
: "${REPO_ROOT}"

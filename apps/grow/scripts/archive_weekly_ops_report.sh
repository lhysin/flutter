#!/usr/bin/env bash
set -euo pipefail
export LANG=C
export LC_ALL=C
export LC_CTYPE=C

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OPS_REPORT="$ROOT_DIR/docs/quality/OPS_REPORT.md"
ARCHIVE="$ROOT_DIR/docs/quality/OPS_REPORT_ARCHIVE.md"

"$ROOT_DIR/scripts/generate_ops_report.sh" > /dev/null

week_key="$(date '+%G-W%V')"
timestamp="$(date '+%Y-%m-%d %H:%M:%S %z')"

if [ ! -f "$ARCHIVE" ]; then
  {
    echo "# Operations Report Archive"
    echo
    echo "주간 운영 리포트를 누적 저장합니다."
    echo
  } > "$ARCHIVE"
fi

existing_count="$(rg -n "^## Weekly Snapshot \(${week_key}" "$ARCHIVE" 2>/dev/null || true)"
if [ -n "$existing_count" ]; then
  entry_index="$(( $(printf '%s\n' "$existing_count" | wc -l | tr -d ' ') + 1 ))"
else
  entry_index=1
fi

{
  echo "## Weekly Snapshot (${week_key}) #${entry_index}"
  echo
  echo "- Archived At: $timestamp"
  echo
  cat "$OPS_REPORT"
  echo
} >> "$ARCHIVE"

echo "$ARCHIVE"

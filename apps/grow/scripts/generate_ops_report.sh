#!/usr/bin/env bash
set -euo pipefail
export LANG=C
export LC_ALL=C
export LC_CTYPE=C

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT_DIR/docs/quality/OPS_REPORT.md"

route_count="$(cd "$ROOT_DIR" && rg -n "path: '/" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
screen_count="$(cd "$ROOT_DIR" && rg -n "class .*Screen" lib/src/screens/app_screens.dart | wc -l | tr -d ' ')"
module_count="$(cd "$ROOT_DIR" && rg -n "RecordModule\(" lib/src/config/record_modules.dart | wc -l | tr -d ' ')"

analyze_status="UNKNOWN"
test_status="UNKNOWN"
format_status="UNKNOWN"
goaltwo_status="UNKNOWN"
goalthree_status="UNKNOWN"
goalfour_status="UNKNOWN"
goalfive_status="UNKNOWN"

if [ -f "$ROOT_DIR/docs/quality/LATEST_AUDIT_SUMMARY.md" ]; then
  analyze_status="$(rg -n "flutter analyze:" "$ROOT_DIR/docs/quality/LATEST_AUDIT_SUMMARY.md" | awk -F': ' '{print $2}')"
  test_status="$(rg -n "flutter test:" "$ROOT_DIR/docs/quality/LATEST_AUDIT_SUMMARY.md" | awk -F': ' '{print $2}')"
  format_status="$(rg -n "dart format\(check\):" "$ROOT_DIR/docs/quality/LATEST_AUDIT_SUMMARY.md" | awk -F': ' '{print $2}')"
fi

if [ -f "$ROOT_DIR/docs/quality/GOAL2_GATE_REPORT.md" ]; then
  goaltwo_status="$(rg -n "Gate Result:" "$ROOT_DIR/docs/quality/GOAL2_GATE_REPORT.md" | awk -F': ' '{print $2}')"
fi
if [ -f "$ROOT_DIR/docs/quality/GOAL3_GATE_REPORT.md" ]; then
  goalthree_status="$(rg -n "Gate Result:" "$ROOT_DIR/docs/quality/GOAL3_GATE_REPORT.md" | awk -F': ' '{print $2}')"
fi
if [ -f "$ROOT_DIR/docs/quality/GOAL4_GATE_REPORT.md" ]; then
  goalfour_status="$(rg -n "Gate Result:" "$ROOT_DIR/docs/quality/GOAL4_GATE_REPORT.md" | awk -F': ' '{print $2}')"
fi
if [ -f "$ROOT_DIR/docs/quality/GOAL5_GATE_REPORT.md" ]; then
  goalfive_status="$(rg -n "Gate Result:" "$ROOT_DIR/docs/quality/GOAL5_GATE_REPORT.md" | awk -F': ' '{print $2}')"
fi

checked_at="$(date '+%Y-%m-%d %H:%M:%S %z')"

{
  echo "# Operations Report"
  echo
  echo "- Checked At: $checked_at"
  echo
  echo "## Product Metrics"
  echo "- Route Count: $route_count"
  echo "- Screen Class Count: $screen_count"
  echo "- Record Module Count: $module_count"
  echo
  echo "## Quality Snapshot"
  echo "- flutter analyze: $analyze_status"
  echo "- flutter test: $test_status"
  echo "- dart format(check): $format_status"
  echo "- Goal2 Gate: $goaltwo_status"
  echo "- Goal3 Gate: $goalthree_status"
  echo "- Goal4 Gate: $goalfour_status"
  echo "- Goal5 Gate: $goalfive_status"
  echo
  echo "## Key Documents"
  echo "- docs/quality/LATEST_AUDIT_SUMMARY.md"
  echo "- docs/quality/LATEST_AUDIT_SUMMARY_PHASE2.md"
  echo "- docs/quality/GOAL2_GATE_REPORT.md"
  echo "- docs/quality/GOAL3_GATE_REPORT.md"
  echo "- docs/quality/GOAL4_GATE_REPORT.md"
  echo "- docs/quality/GOAL5_GATE_REPORT.md"
  echo "- docs/quality/GOAL_LOOP_ACTIVE.md"
  echo "- docs/quality/OPS_REPORT_ARCHIVE.md"
  echo
  echo "## Runtime Notes"
  echo "- Chat is configured with realtime channel snapshot updates."
  echo "- Stats has trend and insights pages for advanced analysis."
  echo "- Notification rules are persisted per family/user via Supabase table."
  echo "- Goal loops and iteration logs are maintained in docs/quality."
} > "$OUT"

echo "$OUT"

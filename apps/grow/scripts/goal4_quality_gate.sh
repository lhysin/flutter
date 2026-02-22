#!/usr/bin/env bash
set -euo pipefail
export LANG=C
export LC_ALL=C
export LC_CTYPE=C

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPORT="$ROOT_DIR/docs/quality/GOAL4_GATE_REPORT.md"
TMP_DIR="$ROOT_DIR/docs/quality/.goal4"
mkdir -p "$TMP_DIR"

analyze="FAIL"
test_result="FAIL"
format="FAIL"
goalthree="FAIL"

if (cd "$ROOT_DIR" && flutter analyze > "$TMP_DIR/analyze.log" 2>&1); then
  analyze="PASS"
fi

if (cd "$ROOT_DIR" && flutter test > "$TMP_DIR/test.log" 2>&1); then
  test_result="PASS"
fi

if (cd "$ROOT_DIR" && dart format --output=none --set-exit-if-changed lib test > "$TMP_DIR/format.log" 2>&1); then
  format="PASS"
fi

if "$ROOT_DIR/scripts/goal3_quality_gate.sh" > "$TMP_DIR/goal3.log" 2>&1; then
  goalthree="PASS"
fi

"$ROOT_DIR/scripts/generate_ops_report.sh" > "$TMP_DIR/ops_report_path.log"
"$ROOT_DIR/scripts/archive_weekly_ops_report.sh" > "$TMP_DIR/archive_path.log"

route_count="$(cd "$ROOT_DIR" && rg -n "path: '/" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
alert_method="$(cd "$ROOT_DIR" && rg -n "watchRecentAlertsRealtime\(" lib/src/services/grow_repository.dart | wc -l | tr -d ' ')"
alert_usage="$(cd "$ROOT_DIR" && rg -n "watchRecentAlertsRealtime\(" lib/src/screens/app_screens.dart | wc -l | tr -d ' ')"
stats_export_route="$(cd "$ROOT_DIR" && rg -n "/stats/export" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
stats_export_screen="$(cd "$ROOT_DIR" && rg -n "class StatsExportScreen" lib/src/screens/app_screens.dart | wc -l | tr -d ' ')"
ops_archive_route="$(cd "$ROOT_DIR" && rg -n "/settings/ops-archive" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
archive_script="$(cd "$ROOT_DIR" && test -f scripts/archive_weekly_ops_report.sh && echo 1 || echo 0)"
archive_file="$(cd "$ROOT_DIR" && test -f docs/quality/OPS_REPORT_ARCHIVE.md && echo 1 || echo 0)"
goalthree_gate="$(cd "$ROOT_DIR" && rg -n "Gate Result:" docs/quality/GOAL3_GATE_REPORT.md | awk -F': ' '{print $2}')"

pass_route=0
pass_alert=0
pass_stats=0
pass_archive=0
pass_tools=0
pass_goal3=0

if [ "$route_count" -ge 50 ]; then
  pass_route=1
fi
if [ "$alert_method" -ge 1 ] && [ "$alert_usage" -ge 1 ]; then
  pass_alert=1
fi
if [ "$stats_export_route" -ge 1 ] && [ "$stats_export_screen" -ge 1 ]; then
  pass_stats=1
fi
if [ "$ops_archive_route" -ge 1 ] && [ "$archive_script" = "1" ] && [ "$archive_file" = "1" ]; then
  pass_archive=1
fi
if [ "$analyze" = "PASS" ] && [ "$test_result" = "PASS" ] && [ "$format" = "PASS" ]; then
  pass_tools=1
fi
if [ "$goalthree" = "PASS" ] && [ "$goalthree_gate" = "PASS" ]; then
  pass_goal3=1
fi

gate="FAIL"
if [ "$pass_route" = "1" ] && [ "$pass_alert" = "1" ] && [ "$pass_stats" = "1" ] && [ "$pass_archive" = "1" ] && [ "$pass_tools" = "1" ] && [ "$pass_goal3" = "1" ]; then
  gate="PASS"
fi

checked_at="$(date '+%Y-%m-%d %H:%M:%S %z')"

{
  echo "# Goal 4 Quality Gate"
  echo
  echo "- Checked At: $checked_at"
  echo "- Gate Result: $gate"
  echo
  echo "## Static Checks"
  echo "- flutter analyze: $analyze"
  echo "- flutter test: $test_result"
  echo "- dart format(check): $format"
  echo "- Goal3 Gate: $goalthree"
  echo
  echo "## Goal 4 Criteria"
  echo "- Route Count (>=50): $route_count"
  echo "- Alerts Stream Method: $alert_method"
  echo "- Alerts Stream Usage in UI: $alert_usage"
  echo "- Stats Export Route: $stats_export_route"
  echo "- Stats Export Screen: $stats_export_screen"
  echo "- Ops Archive Route: $ops_archive_route"
  echo "- Archive Script Present: $archive_script"
  echo "- Archive File Generated: $archive_file"
  echo "- Goal3 Gate Report State: ${goalthree_gate:-UNKNOWN}"
  echo
  echo "## Decision"
  if [ "$gate" = "PASS" ]; then
    echo "Goal 4 조건 충족"
  else
    echo "Goal 4 조건 미충족"
  fi
} > "$REPORT"

echo "$gate"

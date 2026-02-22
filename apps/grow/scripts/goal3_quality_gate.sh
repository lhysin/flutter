#!/usr/bin/env bash
set -euo pipefail
export LANG=C
export LC_ALL=C
export LC_CTYPE=C

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPORT="$ROOT_DIR/docs/quality/GOAL3_GATE_REPORT.md"
TMP_DIR="$ROOT_DIR/docs/quality/.goal3"
mkdir -p "$TMP_DIR"

analyze="FAIL"
test_result="FAIL"
format="FAIL"

if (cd "$ROOT_DIR" && flutter analyze > "$TMP_DIR/analyze.log" 2>&1); then
  analyze="PASS"
fi

if (cd "$ROOT_DIR" && flutter test > "$TMP_DIR/test.log" 2>&1); then
  test_result="PASS"
fi

if (cd "$ROOT_DIR" && dart format --output=none --set-exit-if-changed lib test > "$TMP_DIR/format.log" 2>&1); then
  format="PASS"
fi

"$ROOT_DIR/scripts/generate_ops_report.sh" > "$TMP_DIR/ops_report_path.log"

route_count="$(cd "$ROOT_DIR" && rg -n "path: '/" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
realtime_method="$(cd "$ROOT_DIR" && rg -n "watchChatMessagesRealtime\(" lib/src/services/grow_repository.dart | wc -l | tr -d ' ')"
realtime_usage="$(cd "$ROOT_DIR" && rg -n "watchChatMessagesRealtime\(" lib/src/screens/app_screens.dart | wc -l | tr -d ' ')"
stats_trend_route="$(cd "$ROOT_DIR" && rg -n "/stats/trend" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
stats_insights_route="$(cd "$ROOT_DIR" && rg -n "/stats/insights" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
ops_report_route="$(cd "$ROOT_DIR" && rg -n "/settings/ops-report" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
ops_script="$(cd "$ROOT_DIR" && test -f scripts/generate_ops_report.sh && echo 1 || echo 0)"
ops_report="$(cd "$ROOT_DIR" && test -f docs/quality/OPS_REPORT.md && echo 1 || echo 0)"

pass_route=0
pass_realtime=0
pass_stats=0
pass_ops=0
pass_tools=0

if [ "$route_count" -ge 48 ]; then
  pass_route=1
fi
if [ "$realtime_method" -ge 1 ] && [ "$realtime_usage" -ge 1 ]; then
  pass_realtime=1
fi
if [ "$stats_trend_route" -ge 1 ] && [ "$stats_insights_route" -ge 1 ]; then
  pass_stats=1
fi
if [ "$ops_script" = "1" ] && [ "$ops_report" = "1" ] && [ "$ops_report_route" -ge 1 ]; then
  pass_ops=1
fi
if [ "$analyze" = "PASS" ] && [ "$test_result" = "PASS" ] && [ "$format" = "PASS" ]; then
  pass_tools=1
fi

gate="FAIL"
if [ "$pass_route" = "1" ] && [ "$pass_realtime" = "1" ] && [ "$pass_stats" = "1" ] && [ "$pass_ops" = "1" ] && [ "$pass_tools" = "1" ]; then
  gate="PASS"
fi

checked_at="$(date '+%Y-%m-%d %H:%M:%S %z')"

{
  echo "# Goal 3 Quality Gate"
  echo
  echo "- Checked At: $checked_at"
  echo "- Gate Result: $gate"
  echo
  echo "## Static Checks"
  echo "- flutter analyze: $analyze"
  echo "- flutter test: $test_result"
  echo "- dart format(check): $format"
  echo
  echo "## Goal 3 Criteria"
  echo "- Route Count (>=48): $route_count"
  echo "- Realtime Method Present: $realtime_method"
  echo "- Realtime Usage in UI: $realtime_usage"
  echo "- Stats Trend Route: $stats_trend_route"
  echo "- Stats Insights Route: $stats_insights_route"
  echo "- Ops Report Route: $ops_report_route"
  echo "- Ops Script Present: $ops_script"
  echo "- Ops Report Generated: $ops_report"
  echo
  echo "## Decision"
  if [ "$gate" = "PASS" ]; then
    echo "Goal 3 조건 충족"
  else
    echo "Goal 3 조건 미충족"
  fi
} > "$REPORT"

echo "$gate"

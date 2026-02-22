#!/usr/bin/env bash
set -euo pipefail
export LANG=C
export LC_ALL=C
export LC_CTYPE=C

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPORT="$ROOT_DIR/docs/quality/GOAL2_GATE_REPORT.md"
TMP_DIR="$ROOT_DIR/docs/quality/.goal2"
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

route_count="$(cd "$ROOT_DIR" && rg -n "path: '/" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
chat_stream="$(cd "$ROOT_DIR" && rg -n "watchChatMessages\(" lib/src/services/grow_repository.dart | wc -l | tr -d ' ')"
stats_trend_route="$(cd "$ROOT_DIR" && rg -n "/stats/trend" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
stats_insights_route="$(cd "$ROOT_DIR" && rg -n "/stats/insights" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
ops_script_present="$(cd "$ROOT_DIR" && test -f scripts/goal2_quality_gate.sh && echo 1 || echo 0)"

pass_route=0
pass_stream=0
pass_stats=0
pass_tools=0

if [ "$route_count" -ge 47 ]; then
  pass_route=1
fi
if [ "$chat_stream" -ge 1 ]; then
  pass_stream=1
fi
if [ "$stats_trend_route" -ge 1 ] && [ "$stats_insights_route" -ge 1 ]; then
  pass_stats=1
fi
if [ "$analyze" = "PASS" ] && [ "$test_result" = "PASS" ] && [ "$format" = "PASS" ] && [ "$ops_script_present" = "1" ]; then
  pass_tools=1
fi

gate="FAIL"
if [ "$pass_route" = "1" ] && [ "$pass_stream" = "1" ] && [ "$pass_stats" = "1" ] && [ "$pass_tools" = "1" ]; then
  gate="PASS"
fi

checked_at="$(date '+%Y-%m-%d %H:%M:%S %z')"

{
  echo "# Goal 2 Quality Gate"
  echo
  echo "- Checked At: $checked_at"
  echo "- Gate Result: $gate"
  echo
  echo "## Static Checks"
  echo "- flutter analyze: $analyze"
  echo "- flutter test: $test_result"
  echo "- dart format(check): $format"
  echo
  echo "## Goal 2 Criteria"
  echo "- Route Count (>=47): $route_count"
  echo "- Chat Stream Method: $chat_stream"
  echo "- Stats Trend Route: $stats_trend_route"
  echo "- Stats Insights Route: $stats_insights_route"
  echo "- Ops Gate Script Present: $ops_script_present"
  echo
  echo "## Decision"
  if [ "$gate" = "PASS" ]; then
    echo "Goal 2 조건 충족"
  else
    echo "Goal 2 조건 미충족"
  fi
} > "$REPORT"

echo "$gate"

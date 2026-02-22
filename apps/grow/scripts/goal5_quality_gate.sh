#!/usr/bin/env bash
set -euo pipefail
export LANG=C
export LC_ALL=C
export LC_CTYPE=C

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPORT="$ROOT_DIR/docs/quality/GOAL5_GATE_REPORT.md"
TMP_DIR="$ROOT_DIR/docs/quality/.goal5"
mkdir -p "$TMP_DIR"

analyze="FAIL"
test_result="FAIL"
format="FAIL"
goalfour="FAIL"

if (cd "$ROOT_DIR" && flutter analyze > "$TMP_DIR/analyze.log" 2>&1); then
  analyze="PASS"
fi

if (cd "$ROOT_DIR" && flutter test > "$TMP_DIR/test.log" 2>&1); then
  test_result="PASS"
fi

if (cd "$ROOT_DIR" && dart format --output=none --set-exit-if-changed lib test > "$TMP_DIR/format.log" 2>&1); then
  format="PASS"
fi

if "$ROOT_DIR/scripts/goal4_quality_gate.sh" > "$TMP_DIR/goal4.log" 2>&1; then
  goalfour="PASS"
fi

"$ROOT_DIR/scripts/generate_ops_report.sh" > "$TMP_DIR/ops_report_path.log"
"$ROOT_DIR/scripts/archive_weekly_ops_report.sh" > "$TMP_DIR/archive_path.log"

route_count="$(cd "$ROOT_DIR" && rg -n "path: '/" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
pref_model="$(cd "$ROOT_DIR" && rg -n "class NotificationPreferences" lib/src/models/app_models.dart | wc -l | tr -d ' ')"
pref_fetch="$(cd "$ROOT_DIR" && rg -n "fetchNotificationPreferences\(" lib/src/services/grow_repository.dart | wc -l | tr -d ' ')"
pref_upsert="$(cd "$ROOT_DIR" && rg -n "upsertNotificationPreferences\(" lib/src/services/grow_repository.dart | wc -l | tr -d ' ')"
rule_route="$(cd "$ROOT_DIR" && rg -n "/notifications/rules" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
digest_route="$(cd "$ROOT_DIR" && rg -n "/notifications/digest" lib/src/router/app_router.dart | wc -l | tr -d ' ')"
rule_screen="$(cd "$ROOT_DIR" && rg -n "class NotificationRulesScreen" lib/src/screens/app_screens.dart | wc -l | tr -d ' ')"
digest_screen="$(cd "$ROOT_DIR" && rg -n "class NotificationDigestScreen" lib/src/screens/app_screens.dart | wc -l | tr -d ' ')"
migration_file="$(cd "$ROOT_DIR" && test -f supabase/migrations/20260222090000_add_notification_preferences.sql && echo 1 || echo 0)"
migration_table="$(cd "$ROOT_DIR" && rg -n "create table if not exists public.notification_preferences" supabase/migrations/20260222090000_add_notification_preferences.sql | wc -l | tr -d ' ')"
goalfour_gate="$(cd "$ROOT_DIR" && rg -n "Gate Result:" docs/quality/GOAL4_GATE_REPORT.md | awk -F': ' '{print $2}')"

pass_route=0
pass_model=0
pass_repo=0
pass_ui=0
pass_backend=0
pass_tools=0
pass_goal4=0

if [ "$route_count" -ge 52 ]; then
  pass_route=1
fi
if [ "$pref_model" -ge 1 ]; then
  pass_model=1
fi
if [ "$pref_fetch" -ge 1 ] && [ "$pref_upsert" -ge 1 ]; then
  pass_repo=1
fi
if [ "$rule_route" -ge 1 ] && [ "$digest_route" -ge 1 ] && [ "$rule_screen" -ge 1 ] && [ "$digest_screen" -ge 1 ]; then
  pass_ui=1
fi
if [ "$migration_file" = "1" ] && [ "$migration_table" -ge 1 ]; then
  pass_backend=1
fi
if [ "$analyze" = "PASS" ] && [ "$test_result" = "PASS" ] && [ "$format" = "PASS" ]; then
  pass_tools=1
fi
if [ "$goalfour" = "PASS" ] && [ "$goalfour_gate" = "PASS" ]; then
  pass_goal4=1
fi

gate="FAIL"
if [ "$pass_route" = "1" ] && [ "$pass_model" = "1" ] && [ "$pass_repo" = "1" ] && [ "$pass_ui" = "1" ] && [ "$pass_backend" = "1" ] && [ "$pass_tools" = "1" ] && [ "$pass_goal4" = "1" ]; then
  gate="PASS"
fi

checked_at="$(date '+%Y-%m-%d %H:%M:%S %z')"

{
  echo "# Goal 5 Quality Gate"
  echo
  echo "- Checked At: $checked_at"
  echo "- Gate Result: $gate"
  echo
  echo "## Static Checks"
  echo "- flutter analyze: $analyze"
  echo "- flutter test: $test_result"
  echo "- dart format(check): $format"
  echo "- Goal4 Gate: $goalfour"
  echo
  echo "## Goal 5 Criteria"
  echo "- Route Count (>=52): $route_count"
  echo "- Notification Preferences Model: $pref_model"
  echo "- Notification Pref Fetch Method: $pref_fetch"
  echo "- Notification Pref Upsert Method: $pref_upsert"
  echo "- Notification Rule Route: $rule_route"
  echo "- Notification Digest Route: $digest_route"
  echo "- Notification Rule Screen: $rule_screen"
  echo "- Notification Digest Screen: $digest_screen"
  echo "- Notification Pref Migration File: $migration_file"
  echo "- Notification Pref Table Statement: $migration_table"
  echo "- Goal4 Gate Report State: ${goalfour_gate:-UNKNOWN}"
  echo
  echo "## Decision"
  if [ "$gate" = "PASS" ]; then
    echo "Goal 5 조건 충족"
  else
    echo "Goal 5 조건 미충족"
  fi
} > "$REPORT"

echo "$gate"

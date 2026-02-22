# Goal Loop (Active)

## Goal 1 (Completed)
- 목표: 운영 준비 1차 품질 게이트 달성
- 달성 조건:
  - 라우팅 기준선 `routes >= 45`
  - `flutter analyze` PASS
  - `flutter test` PASS
  - 설정/운영 기능 확장 화면 추가
- 결과: 달성 완료

## Goal 2 (Completed)
- 목표: 채팅 실시간화 + 통계 고도화 + 운영 체크리스트 자동화
- 달성 조건:
  - 라우팅 기준선 `routes >= 47`
  - 채팅 메시지 스트림 메서드 구현
  - 통계 고도화 화면 2개(`trend`, `insights`) 추가
  - 운영 자동 점검 스크립트 추가 및 게이트 PASS
  - `flutter analyze` PASS
  - `flutter test` PASS
- 결과: 달성 완료

## Goal 3 (Completed)
- 목표: Realtime 채널 기반 채팅 이벤트 + 운영 리포트 자동화 강화
- 달성 조건:
  - 라우팅 기준선 `routes >= 48`
  - `watchChatMessagesRealtime()` 구현 및 UI 적용
  - 운영 리포트 화면(`/settings/ops-report`) 추가
  - 운영 리포트 생성 스크립트 + Goal3 게이트 스크립트 추가
  - Goal3 gate PASS
  - `flutter analyze` PASS
  - `flutter test` PASS
- 결과: 달성 완료

## Goal 4 (Completed)
- 목표: 실시간 알림 고도화(채팅/기록 이벤트) + 통계 리포트 파일 내보내기 + 운영 리포트 아카이브
- 달성 조건:
  - 라우팅 기준선 `routes >= 50`
  - `watchRecentAlertsRealtime()` 구현 및 UI 적용
  - `StatsExportScreen` + `/stats/export` 라우트 추가
  - `OpsArchiveScreen` + `/settings/ops-archive` 라우트 추가
  - `archive_weekly_ops_report.sh` 추가
  - Goal4 gate PASS
- 결과: 달성 완료

## Goal 5 (Completed)
- 목표: 알림 규칙 영속화(Supabase) + 알림 다이제스트 UX 강화
- 달성 조건:
  - 라우팅 기준선 `routes >= 52`
  - `notification_preferences` 마이그레이션 + RLS 정책 추가
  - `NotificationPreferences` 모델 + 레포지토리 fetch/upsert 구현
  - `/notifications/rules`, `/notifications/digest` 화면/라우트 추가
  - Goal5 gate PASS
  - `flutter analyze` PASS
  - `flutter test` PASS
- 결과: 달성 완료

## Goal 4 Repeat Cycles

### Cycle 1 (Baseline)
- 측정값: routes=48, analyze=PASS, test=PASS
- 갭:
  - 알림은 토글 UI 중심이며 실시간 피드 고도화 필요
  - 통계 결과의 별도 내보내기 흐름 부재
  - 운영 리포트 주간 아카이브 부재

### Cycle 2 (Build)
- 구현:
  - `watchRecentAlertsRealtime()` 추가
  - 알림 화면에 실시간 피드 연동
  - `StatsExportScreen` 추가
  - `OpsArchiveScreen` 추가
  - `goal4_quality_gate.sh` 추가

### Cycle 3 (Verify)
- 측정값: routes=52
- 검증:
  - `flutter analyze`: PASS
  - `flutter test`: PASS
  - `goal4_quality_gate.sh`: PASS
- 판정: Goal 4 달성

## Goal 5 Repeat Cycles

### Cycle 1 (Baseline)
- 측정값: routes=50, analyze=PASS, test=PASS
- 갭:
  - 알림 토글 설정이 사용자/가족 단위로 영속화되지 않음
  - 알림 분석용 요약 화면 부재

### Cycle 2 (Build)
- 구현:
  - `notification_preferences` 마이그레이션 추가
  - `fetchNotificationPreferences`, `upsertNotificationPreferences` 구현
  - `NotificationRulesScreen`, `NotificationDigestScreen` 추가
  - `/notifications/rules`, `/notifications/digest` 라우트 추가
  - `goal5_quality_gate.sh` 추가

### Cycle 3 (Verify)
- 측정값: routes=52
- 검증:
  - `flutter analyze`: PASS
  - `flutter test`: PASS
  - `goal4_quality_gate.sh`: PASS
  - `goal5_quality_gate.sh`: PASS
- 판정: Goal 5 달성

## Next Goal (Queued)
- Goal 6: 응급 대응 플로우 강화(연락망 우선순위/긴급 행동 체크리스트) + 예방접종 일정 리마인더 보강 + 운영 게이트 자동화 확장
- 진입 조건: Goal 5 상태에서 회귀 없음

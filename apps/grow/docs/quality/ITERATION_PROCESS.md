# grow 반복 개발/검수 프로세스

요청한 방식대로 아래 사이클을 기준으로 반복합니다.

1. 산출물 전수검사
- `flutter analyze`
- `flutter test`
- `dart format --output=none --set-exit-if-changed lib test`
- 구조 메트릭(route/module/screen/migration) 수집

2. 목표 수립
- `GOAL_BACKLOG_100.md`에서 iteration 순번에 맞는 목표 선택

3. 작업 실행
- 코드/문서/검증 작업 수행
- 동일 소스 지문이면 full 결과 재사용 가능(검수 캐시)

4. 기록 보존
- `ITERATION_100_LOG.md`에 각 iteration 결과 기록
- `LATEST_AUDIT_SUMMARY.md` 최신 품질 상태 갱신

## 실행 명령

```bash
./scripts/run_100_iteration_cycle.sh
./scripts/run_101_200_iteration_cycle.sh
./scripts/goal2_quality_gate.sh
./scripts/goal3_quality_gate.sh
./scripts/goal4_quality_gate.sh
./scripts/goal5_quality_gate.sh
./scripts/generate_ops_report.sh
./scripts/archive_weekly_ops_report.sh
```

## 산출물 파일

- `docs/quality/GOAL_BACKLOG_100.md`
- `docs/quality/ITERATION_100_LOG.md`
- `docs/quality/LATEST_AUDIT_SUMMARY.md`
- `docs/quality/GOAL_BACKLOG_200_PHASE2.md`
- `docs/quality/ITERATION_200_LOG.md`
- `docs/quality/LATEST_AUDIT_SUMMARY_PHASE2.md`
- `docs/quality/GOAL2_GATE_REPORT.md`
- `docs/quality/GOAL3_GATE_REPORT.md`
- `docs/quality/GOAL4_GATE_REPORT.md`
- `docs/quality/GOAL5_GATE_REPORT.md`
- `docs/quality/OPS_REPORT.md`
- `docs/quality/OPS_REPORT_ARCHIVE.md`
- `docs/quality/ITERATION_PROCESS.md`

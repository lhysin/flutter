# grow

`grow`는 부모/가족이 함께 사용하는 공동 육아 앱입니다.
Flutter 앱 + Supabase 백엔드(인증/DB/스토리지/RLS/Realtime)로 구성되어 있습니다.

## 핵심 기능

- 다가족/다자녀 지원 (가족 워크스페이스 + 구성원 역할)
- 육아 기록 모듈 19종 (목록/추가/통계)
- 아이별 통계 및 리포트 (주간/월간/비교/추세/인사이트)
- 통계 리포트 내보내기(`stats export`)
- 가족 피드(사진), 공유 자료실(파일 업로드)
- 가족 채팅(채널/메시지 + Realtime 반영)
- 알림 실시간 피드(기록/채팅 이벤트)
- 알림 규칙 저장(가족/사용자 단위 Supabase 연동)
- 알림 다이제스트 요약 화면
- 일정/할 일/검색/응급 정보
- 운영 리포트/아카이브/품질 게이트 자동화
- 라이트/다크 모드 전환

## 화면 구성

- 화면 클래스: 70개+
- 라우트 패턴: 52개+
- 기록 모듈별 전용 화면: 19개 모듈 x 3종(목록/추가/통계)

## 기술 스택

- Flutter 3.35+
- Riverpod, GoRouter
- Supabase Flutter
- Supabase (Postgres, Auth, Storage, Realtime)

## 로컬 실행

### 1) Supabase 실행

```bash
supabase start
```

실행 후 URL/anon key 확인:

```bash
supabase status -o env
```

### 2) Flutter 의존성 설치

```bash
flutter pub get
```

### 3) 앱 실행

```bash
flutter run \
  --dart-define=SUPABASE_URL=http://127.0.0.1:54321 \
  --dart-define=SUPABASE_ANON_KEY=YOUR_LOCAL_ANON_KEY
```

값을 전달하지 않아도 앱은 Demo 모드로 실행됩니다.

## Supabase 스키마

- 마이그레이션:
  - `supabase/migrations/20260221020000_init_grow_schema.sql`
  - `supabase/migrations/20260222090000_add_notification_preferences.sql`
- 시드: `supabase/seed.sql`

핵심 테이블:

- `families`, `family_members`, `children`
- `records`, `posts`, `shared_files`
- `tasks`, `events`
- `chat_channels`, `chat_messages`
- `notification_preferences`
- `family_invites`, `profiles`

## 참고

- 실제 운영 전에는 Supabase 프로젝트용 URL/KEY, 이메일 인증, 스토리지 권한 정책을 운영 환경에 맞게 조정하세요.
- 기본 RLS는 가족 멤버십 기준이므로 앱에서 가족 생성 및 멤버 초대 플로우를 먼저 수행해야 합니다.

## 반복 검수 문서/스크립트

- 실행 스크립트:
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/scripts/run_100_iteration_cycle.sh`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/scripts/run_101_200_iteration_cycle.sh`
- 품질 게이트:
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/scripts/goal2_quality_gate.sh`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/scripts/goal3_quality_gate.sh`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/scripts/goal4_quality_gate.sh`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/scripts/goal5_quality_gate.sh`
- 운영 자동화:
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/scripts/generate_ops_report.sh`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/scripts/archive_weekly_ops_report.sh`
- 프로세스/로그 문서:
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/ITERATION_PROCESS.md`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/GOAL_LOOP_ACTIVE.md`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/ITERATION_100_LOG.md`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/ITERATION_200_LOG.md`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/LATEST_AUDIT_SUMMARY.md`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/LATEST_AUDIT_SUMMARY_PHASE2.md`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/GOAL2_GATE_REPORT.md`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/GOAL3_GATE_REPORT.md`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/GOAL4_GATE_REPORT.md`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/GOAL5_GATE_REPORT.md`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/OPS_REPORT.md`
  - `/Users/lhysin/Development/workspace-lhysin/flutter/grow/docs/quality/OPS_REPORT_ARCHIVE.md`

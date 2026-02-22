-- Local seed data for grow

insert into public.families (id, name)
values
  ('11111111-1111-1111-1111-111111111111', '데모 가족')
on conflict (id) do nothing;

insert into public.children (id, family_id, name, birth_date, gender, notes)
values
  (
    '22222222-2222-2222-2222-222222222221',
    '11111111-1111-1111-1111-111111111111',
    '지우',
    current_date - interval '400 days',
    'female',
    '수면 패턴이 규칙적임'
  ),
  (
    '22222222-2222-2222-2222-222222222222',
    '11111111-1111-1111-1111-111111111111',
    '도윤',
    current_date - interval '220 days',
    'male',
    '분유량 체크 필요'
  )
on conflict (id) do nothing;

insert into public.records (
  family_id,
  child_id,
  record_type,
  occurred_at,
  payload
)
values
  (
    '11111111-1111-1111-1111-111111111111',
    '22222222-2222-2222-2222-222222222221',
    'feeding',
    now() - interval '2 hour',
    '{"value":"180","unit":"ml","note":"아침 수유"}'::jsonb
  ),
  (
    '11111111-1111-1111-1111-111111111111',
    '22222222-2222-2222-2222-222222222221',
    'sleep',
    now() - interval '5 hour',
    '{"value":"90","unit":"분","note":"낮잠"}'::jsonb
  ),
  (
    '11111111-1111-1111-1111-111111111111',
    '22222222-2222-2222-2222-222222222222',
    'temperature',
    now() - interval '1 hour',
    '{"value":"37.0","unit":"°C","note":"정상"}'::jsonb
  );

insert into public.tasks (family_id, title, priority, is_done, due_at, assignee)
values
  (
    '11111111-1111-1111-1111-111111111111',
    '예방접종 일정 확인',
    'high',
    false,
    now() + interval '2 day',
    '엄마'
  ),
  (
    '11111111-1111-1111-1111-111111111111',
    '기저귀 구매',
    'normal',
    false,
    now() + interval '1 day',
    '아빠'
  );

insert into public.events (family_id, title, start_at, end_at, location, notes)
values
  (
    '11111111-1111-1111-1111-111111111111',
    '소아과 검진',
    now() + interval '3 day',
    now() + interval '3 day 1 hour',
    'OO소아과',
    '검사 결과지 지참'
  );

insert into public.chat_channels (id, family_id, name)
values
  (
    '33333333-3333-3333-3333-333333333331',
    '11111111-1111-1111-1111-111111111111',
    '가족 공지'
  )
on conflict (id) do nothing;

insert into public.chat_messages (family_id, channel_id, message)
values
  (
    '11111111-1111-1111-1111-111111111111',
    '33333333-3333-3333-3333-333333333331',
    '데모 채팅 메시지입니다.'
  );

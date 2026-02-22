create table if not exists public.notification_preferences (
  family_id uuid not null references public.families(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  record_alert boolean not null default true,
  chat_alert boolean not null default true,
  event_alert boolean not null default true,
  task_alert boolean not null default true,
  night_mode boolean not null default true,
  quiet_start_hour integer not null default 22 check (quiet_start_hour between 0 and 23),
  quiet_end_hour integer not null default 7 check (quiet_end_hour between 0 and 23),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (family_id, user_id)
);

create index if not exists idx_notification_preferences_family
  on public.notification_preferences(family_id);

create index if not exists idx_notification_preferences_user
  on public.notification_preferences(user_id);

alter table public.notification_preferences enable row level security;

drop policy if exists "notification_preferences_select_owner" on public.notification_preferences;
create policy "notification_preferences_select_owner"
on public.notification_preferences
for select
using (
  public.is_family_member(family_id)
  and user_id = auth.uid()
);

drop policy if exists "notification_preferences_insert_owner" on public.notification_preferences;
create policy "notification_preferences_insert_owner"
on public.notification_preferences
for insert
to authenticated
with check (
  public.is_family_member(family_id)
  and user_id = auth.uid()
);

drop policy if exists "notification_preferences_update_owner" on public.notification_preferences;
create policy "notification_preferences_update_owner"
on public.notification_preferences
for update
using (
  public.is_family_member(family_id)
  and user_id = auth.uid()
)
with check (
  public.is_family_member(family_id)
  and user_id = auth.uid()
);

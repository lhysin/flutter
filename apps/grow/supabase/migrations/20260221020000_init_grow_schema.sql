-- grow collaborative childcare schema

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.families (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.family_members (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.families(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'viewer' check (role in ('owner', 'editor', 'viewer')),
  created_at timestamptz not null default now(),
  unique (family_id, user_id)
);

create table if not exists public.family_invites (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.families(id) on delete cascade,
  email text not null,
  role text not null default 'viewer' check (role in ('owner', 'editor', 'viewer')),
  invited_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  status text not null default 'pending' check (status in ('pending', 'accepted', 'expired'))
);

create table if not exists public.children (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.families(id) on delete cascade,
  name text not null,
  birth_date date not null,
  gender text not null default 'unspecified',
  notes text,
  avatar_url text,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.records (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.families(id) on delete cascade,
  child_id uuid not null references public.children(id) on delete cascade,
  record_type text not null,
  occurred_at timestamptz not null,
  payload jsonb not null default '{}'::jsonb,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.families(id) on delete cascade,
  author_id uuid references auth.users(id) on delete set null,
  content text not null,
  image_url text,
  like_count integer not null default 0,
  comment_count integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.shared_files (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.families(id) on delete cascade,
  name text not null,
  url text not null,
  mime_type text,
  uploaded_by uuid references auth.users(id) on delete set null,
  uploaded_at timestamptz not null default now()
);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.families(id) on delete cascade,
  title text not null,
  priority text not null default 'normal' check (priority in ('low', 'normal', 'high')),
  is_done boolean not null default false,
  due_at timestamptz,
  assignee text,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.families(id) on delete cascade,
  title text not null,
  start_at timestamptz not null,
  end_at timestamptz not null,
  location text,
  notes text,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.chat_channels (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.families(id) on delete cascade,
  name text not null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  channel_id uuid not null references public.chat_channels(id) on delete cascade,
  family_id uuid not null references public.families(id) on delete cascade,
  sender_id uuid references auth.users(id) on delete set null,
  message text not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_family_members_family on public.family_members(family_id);
create index if not exists idx_family_members_user on public.family_members(user_id);
create index if not exists idx_children_family on public.children(family_id);
create index if not exists idx_records_child_type_date on public.records(child_id, record_type, occurred_at desc);
create index if not exists idx_records_family_date on public.records(family_id, occurred_at desc);
create index if not exists idx_posts_family_date on public.posts(family_id, created_at desc);
create index if not exists idx_tasks_family_due on public.tasks(family_id, due_at);
create index if not exists idx_events_family_start on public.events(family_id, start_at);
create index if not exists idx_messages_channel_date on public.chat_messages(channel_id, created_at desc);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function public.is_family_member(target_family uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.family_members fm
    where fm.family_id = target_family
      and fm.user_id = auth.uid()
  );
$$;

create or replace function public.is_family_editor(target_family uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.family_members fm
    where fm.family_id = target_family
      and fm.user_id = auth.uid()
      and fm.role in ('owner', 'editor')
  );
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, display_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data ->> 'display_name', split_part(new.email, '@', 1))
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

create trigger trg_families_updated_at
before update on public.families
for each row
execute function public.set_updated_at();

create trigger trg_children_updated_at
before update on public.children
for each row
execute function public.set_updated_at();

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row
execute function public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.families enable row level security;
alter table public.family_members enable row level security;
alter table public.family_invites enable row level security;
alter table public.children enable row level security;
alter table public.records enable row level security;
alter table public.posts enable row level security;
alter table public.shared_files enable row level security;
alter table public.tasks enable row level security;
alter table public.events enable row level security;
alter table public.chat_channels enable row level security;
alter table public.chat_messages enable row level security;

create policy "profiles_select_self"
on public.profiles
for select
using (id = auth.uid());

create policy "profiles_update_self"
on public.profiles
for update
using (id = auth.uid())
with check (id = auth.uid());

create policy "families_select_member"
on public.families
for select
using (public.is_family_member(id));

create policy "families_insert_authenticated"
on public.families
for insert
to authenticated
with check (true);

create policy "families_update_editor"
on public.families
for update
using (public.is_family_editor(id))
with check (public.is_family_editor(id));

create policy "family_members_select_member"
on public.family_members
for select
using (public.is_family_member(family_id));

create policy "family_members_insert_owner_self"
on public.family_members
for insert
to authenticated
with check (user_id = auth.uid() and role = 'owner');

create policy "family_members_insert_editor"
on public.family_members
for insert
to authenticated
with check (public.is_family_editor(family_id));

create policy "family_members_update_owner"
on public.family_members
for update
using (public.is_family_editor(family_id))
with check (public.is_family_editor(family_id));

create policy "family_members_delete_owner"
on public.family_members
for delete
using (public.is_family_editor(family_id));

create policy "invites_select_member"
on public.family_invites
for select
using (public.is_family_member(family_id));

create policy "invites_insert_editor"
on public.family_invites
for insert
to authenticated
with check (public.is_family_editor(family_id));

create policy "children_select_member"
on public.children
for select
using (public.is_family_member(family_id));

create policy "children_insert_editor"
on public.children
for insert
to authenticated
with check (public.is_family_editor(family_id));

create policy "children_update_editor"
on public.children
for update
using (public.is_family_editor(family_id))
with check (public.is_family_editor(family_id));

create policy "records_select_member"
on public.records
for select
using (public.is_family_member(family_id));

create policy "records_insert_editor"
on public.records
for insert
to authenticated
with check (public.is_family_editor(family_id));

create policy "records_update_editor"
on public.records
for update
using (public.is_family_editor(family_id))
with check (public.is_family_editor(family_id));

create policy "posts_select_member"
on public.posts
for select
using (public.is_family_member(family_id));

create policy "posts_insert_member"
on public.posts
for insert
to authenticated
with check (public.is_family_member(family_id));

create policy "files_select_member"
on public.shared_files
for select
using (public.is_family_member(family_id));

create policy "files_insert_editor"
on public.shared_files
for insert
to authenticated
with check (public.is_family_editor(family_id));

create policy "tasks_select_member"
on public.tasks
for select
using (public.is_family_member(family_id));

create policy "tasks_insert_editor"
on public.tasks
for insert
to authenticated
with check (public.is_family_editor(family_id));

create policy "tasks_update_editor"
on public.tasks
for update
using (public.is_family_editor(family_id))
with check (public.is_family_editor(family_id));

create policy "events_select_member"
on public.events
for select
using (public.is_family_member(family_id));

create policy "events_insert_editor"
on public.events
for insert
to authenticated
with check (public.is_family_editor(family_id));

create policy "events_update_editor"
on public.events
for update
using (public.is_family_editor(family_id))
with check (public.is_family_editor(family_id));

create policy "channels_select_member"
on public.chat_channels
for select
using (public.is_family_member(family_id));

create policy "channels_insert_member"
on public.chat_channels
for insert
to authenticated
with check (public.is_family_member(family_id));

create policy "messages_select_member"
on public.chat_messages
for select
using (public.is_family_member(family_id));

create policy "messages_insert_member"
on public.chat_messages
for insert
to authenticated
with check (public.is_family_member(family_id));

insert into storage.buckets (id, name, public)
values ('family_media', 'family_media', true)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('family_files', 'family_files', true)
on conflict (id) do nothing;

create policy "media_select"
on storage.objects
for select
using (
  bucket_id in ('family_media', 'family_files')
  and public.is_family_member((storage.foldername(name))[1]::uuid)
);

create policy "media_insert"
on storage.objects
for insert
to authenticated
with check (
  bucket_id in ('family_media', 'family_files')
  and public.is_family_editor((storage.foldername(name))[1]::uuid)
);

create policy "media_update"
on storage.objects
for update
to authenticated
using (
  bucket_id in ('family_media', 'family_files')
  and public.is_family_editor((storage.foldername(name))[1]::uuid)
)
with check (
  bucket_id in ('family_media', 'family_files')
  and public.is_family_editor((storage.foldername(name))[1]::uuid)
);

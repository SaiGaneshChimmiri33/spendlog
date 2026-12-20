-- SpendLog initial multi-user foundation.
-- Run this in Supabase Dashboard -> SQL Editor after creating a project.
-- Financial rows are isolated by workspace membership. Do not disable RLS.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.workspaces (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  workspace_type text not null check (workspace_type in ('personal','business')),
  created_by uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.workspace_members (
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'owner' check (role in ('owner','admin','member','viewer')),
  created_at timestamptz not null default now(),
  primary key (workspace_id, user_id)
);

-- Flexible initial record envelope; the app will define validated record types
-- before production data migration. Keep payloads private to workspace members.
create table if not exists public.financial_records (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  record_type text not null,
  payload jsonb not null default '{}'::jsonb,
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists workspace_members_user_id_idx on public.workspace_members(user_id);
create index if not exists financial_records_workspace_id_idx on public.financial_records(workspace_id);
create index if not exists financial_records_type_idx on public.financial_records(record_type);

alter table public.profiles enable row level security;
alter table public.workspaces enable row level security;
alter table public.workspace_members enable row level security;
alter table public.financial_records enable row level security;

revoke all on public.profiles, public.workspaces, public.workspace_members, public.financial_records from anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.workspaces to authenticated;
grant select, delete on public.workspace_members to authenticated;
grant select, insert, update, delete on public.financial_records to authenticated;

drop policy if exists "profile_read_self" on public.profiles;
create policy "profile_read_self" on public.profiles for select to authenticated using (id = (select auth.uid()));
drop policy if exists "profile_insert_self" on public.profiles;
create policy "profile_insert_self" on public.profiles for insert to authenticated with check (id = (select auth.uid()));
drop policy if exists "profile_update_self" on public.profiles;
create policy "profile_update_self" on public.profiles for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

drop policy if exists "workspace_members_read_own" on public.workspace_members;
create policy "workspace_members_read_own" on public.workspace_members for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "workspace_read_members" on public.workspaces;
create policy "workspace_read_members" on public.workspaces for select to authenticated using (
  exists (select 1 from public.workspace_members m where m.workspace_id = id and m.user_id = (select auth.uid()))
);
drop policy if exists "workspace_create_owner" on public.workspaces;
create policy "workspace_create_owner" on public.workspaces for insert to authenticated with check (created_by = (select auth.uid()));
drop policy if exists "workspace_update_owner" on public.workspaces;
create policy "workspace_update_owner" on public.workspaces for update to authenticated using (
  exists (select 1 from public.workspace_members m where m.workspace_id = id and m.user_id = (select auth.uid()) and m.role in ('owner','admin'))
) with check (
  exists (select 1 from public.workspace_members m where m.workspace_id = id and m.user_id = (select auth.uid()) and m.role in ('owner','admin'))
);
drop policy if exists "workspace_delete_owner" on public.workspaces;
create policy "workspace_delete_owner" on public.workspaces for delete to authenticated using (
  exists (select 1 from public.workspace_members m where m.workspace_id = id and m.user_id = (select auth.uid()) and m.role = 'owner')
);

-- Membership bootstrap: a signed-in user can add themselves only as owner
-- to a workspace they created. Existing members can read their own membership.
drop policy if exists "workspace_members_insert_creator" on public.workspace_members;
create policy "workspace_members_insert_creator" on public.workspace_members for insert to authenticated with check (
  user_id = (select auth.uid()) and role = 'owner' and
  exists (select 1 from public.workspaces w where w.id = workspace_id and w.created_by = (select auth.uid()))
);
drop policy if exists "workspace_members_delete_owner" on public.workspace_members;
create policy "workspace_members_delete_owner" on public.workspace_members for delete to authenticated using (
  user_id = (select auth.uid()) and role = 'owner' and
  exists (select 1 from public.workspaces w where w.id = workspace_id and w.created_by = (select auth.uid()))
);

drop policy if exists "records_read_workspace_members" on public.financial_records;
create policy "records_read_workspace_members" on public.financial_records for select to authenticated using (
  exists (select 1 from public.workspace_members m where m.workspace_id = workspace_id and m.user_id = (select auth.uid()))
);
drop policy if exists "records_insert_workspace_members" on public.financial_records;
create policy "records_insert_workspace_members" on public.financial_records for insert to authenticated with check (
  created_by = (select auth.uid()) and
  exists (select 1 from public.workspace_members m where m.workspace_id = workspace_id and m.user_id = (select auth.uid()) and m.role in ('owner','admin','member'))
);
drop policy if exists "records_update_workspace_members" on public.financial_records;
create policy "records_update_workspace_members" on public.financial_records for update to authenticated using (
  exists (select 1 from public.workspace_members m where m.workspace_id = workspace_id and m.user_id = (select auth.uid()) and m.role in ('owner','admin','member'))
) with check (
  exists (select 1 from public.workspace_members m where m.workspace_id = workspace_id and m.user_id = (select auth.uid()) and m.role in ('owner','admin','member'))
);
drop policy if exists "records_delete_workspace_admins" on public.financial_records;
create policy "records_delete_workspace_admins" on public.financial_records for delete to authenticated using (
  exists (select 1 from public.workspace_members m where m.workspace_id = workspace_id and m.user_id = (select auth.uid()) and m.role in ('owner','admin'))
);

-- New user profile row. Workspace creation is intentionally a separate
-- authenticated client action, not a privileged trigger.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

-- Create a workspace and its owner membership atomically. The browser cannot
-- assign itself membership in somebody else's workspace.
create or replace function public.create_workspace(p_name text, p_workspace_type text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  new_workspace_id uuid;
  caller_id uuid := auth.uid();
begin
  if caller_id is null then
    raise exception 'Authentication required';
  end if;
  if length(trim(coalesce(p_name, ''))) = 0 then
    raise exception 'Workspace name is required';
  end if;
  if p_workspace_type not in ('personal', 'business') then
    raise exception 'Invalid workspace type';
  end if;
  insert into public.workspaces (name, workspace_type, created_by)
  values (trim(p_name), p_workspace_type, caller_id)
  returning id into new_workspace_id;
  insert into public.workspace_members (workspace_id, user_id, role)
  values (new_workspace_id, caller_id, 'owner');
  return new_workspace_id;
end;
$$;

revoke all on function public.create_workspace(text, text) from public, anon;
grant execute on function public.create_workspace(text, text) to authenticated;

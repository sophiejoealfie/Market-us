-- Initial Supabase migration. Apply only to a development project first.
begin;
create table public.workspaces (
 id uuid primary key default gen_random_uuid(),
 name text not null check (char_length(trim(name)) between 1 and 120),
 created_at timestamptz not null default now()
);
create table public.workspace_members (
 workspace_id uuid not null references public.workspaces(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 role text not null check (role in ('owner','editor','viewer')),
 primary key (workspace_id,user_id)
);
alter table public.workspaces enable row level security;
alter table public.workspace_members enable row level security;
revoke all on public.workspaces, public.workspace_members from anon, authenticated;
grant select on public.workspaces, public.workspace_members to authenticated;
create policy own_membership on public.workspace_members for select to authenticated
 using (user_id = (select auth.uid()));
create policy member_workspace on public.workspaces for select to authenticated
 using (exists (select 1 from public.workspace_members m where m.workspace_id = workspaces.id and m.user_id = (select auth.uid())));
-- Atomic creation; caller cannot supply another user's identity or role.
create function public.create_workspace(workspace_name text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare new_id uuid; caller uuid := auth.uid();
begin
 if caller is null then raise exception 'Authentication required' using errcode = '42501'; end if;
 insert into public.workspaces(name) values (trim(workspace_name)) returning id into new_id;
 insert into public.workspace_members(workspace_id,user_id,role) values (new_id,caller,'owner');
 return new_id;
end;
$$;
revoke all on function public.create_workspace(text) from public, anon, authenticated;
grant execute on function public.create_workspace(text) to authenticated;
commit;

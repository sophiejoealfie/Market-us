-- Run against a disposable local Supabase database after migrations.
-- psql -v ON_ERROR_STOP=1 -f supabase/tests/workspaces.sql
begin;
insert into auth.users(id) values ('10000000-0000-0000-0000-000000000001'), ('10000000-0000-0000-0000-000000000002');
set local role authenticated;
select set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000001',true);
select public.create_workspace('Business A');
do $$ begin
 if (select count(*) from public.workspaces) <> 1 then raise exception 'Owner cannot see own workspace'; end if;
 if (select count(*) from public.workspace_members where role='owner') <> 1 then raise exception 'Owner membership missing'; end if;
end $$;
select set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000002',true);
do $$ begin
 if exists(select 1 from public.workspaces) then raise exception 'Cross-workspace read'; end if;
 if exists(select 1 from public.workspace_members) then raise exception 'Cross-workspace membership read'; end if;
 begin
  insert into public.workspace_members(workspace_id,user_id,role) values (gen_random_uuid(),auth.uid(),'owner');
  raise exception 'Unauthorized membership insertion succeeded';
 exception when insufficient_privilege then null;
 end;
end $$;
select public.create_workspace('Business B');
do $$ begin
 if (select count(*) from public.workspaces) <> 1 then raise exception 'Workspace isolation failed'; end if;
end $$;
reset role;
set local role anon;
select set_config('request.jwt.claim.sub','',true);
do $$ begin
 begin
  perform public.create_workspace('Anonymous');
  raise exception 'Anonymous creation succeeded';
 exception when insufficient_privilege then null;
 end;
end $$;
rollback;

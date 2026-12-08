-- 在 Supabase Dashboard -> SQL Editor 中整段执行。
-- 每个账号只能读取和修改自己的数据。

create table if not exists public.goal_todo_data (
  user_id uuid primary key references auth.users (id) on delete cascade,
  data jsonb not null default '{"yearGoals": [], "monthGoals": {}, "tasks": []}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.goal_todo_data enable row level security;
revoke all on table public.goal_todo_data from anon;
grant select, insert, update on table public.goal_todo_data to authenticated;

drop policy if exists "Read own goal todo data" on public.goal_todo_data;
drop policy if exists "Insert own goal todo data" on public.goal_todo_data;
drop policy if exists "Update own goal todo data" on public.goal_todo_data;

create policy "Read own goal todo data"
on public.goal_todo_data for select to authenticated
using ((select auth.uid()) = user_id);

create policy "Insert own goal todo data"
on public.goal_todo_data for insert to authenticated
with check ((select auth.uid()) = user_id);

create policy "Update own goal todo data"
on public.goal_todo_data for update to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

-- 用数据库时间更新时间戳，避免不同设备时钟不一致影响同步判断。
create or replace function public.goal_todo_set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists goal_todo_updated_at on public.goal_todo_data;
create trigger goal_todo_updated_at
before insert or update on public.goal_todo_data
for each row execute function public.goal_todo_set_updated_at();

begin;

create table if not exists public.call_sessions (
  id uuid primary key default gen_random_uuid(),
  connection_id uuid not null references public.connections(id) on delete cascade,
  caller_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  callee_id uuid not null references public.profiles(id) on delete cascade,
  kind text not null check(kind in ('audio','video')),
  status text not null default 'ringing' check(status in ('ringing','active','declined','missed','ended')),
  created_at timestamptz not null default now(),
  accepted_at timestamptz,
  ended_at timestamptz,
  check(caller_id<>callee_id)
);
create index if not exists call_sessions_callee_recent on public.call_sessions(callee_id,created_at desc);
alter table public.call_sessions enable row level security;
drop policy if exists call_sessions_pair_select on public.call_sessions;
create policy call_sessions_pair_select on public.call_sessions for select to authenticated
  using(caller_id=auth.uid() or callee_id=auth.uid());
drop policy if exists call_sessions_pair_insert on public.call_sessions;
create policy call_sessions_pair_insert on public.call_sessions for insert to authenticated
  with check(caller_id=auth.uid() and connection_id in(select public.my_connections()) and callee_id in(select user_id from public.connection_members where connection_id=call_sessions.connection_id and user_id<>auth.uid()));
drop policy if exists call_sessions_pair_update on public.call_sessions;
create policy call_sessions_pair_update on public.call_sessions for update to authenticated
  using(caller_id=auth.uid() or callee_id=auth.uid())
  with check(caller_id=auth.uid() or callee_id=auth.uid());

create table if not exists public.call_signals (
  id bigint generated always as identity primary key,
  call_id uuid not null references public.call_sessions(id) on delete cascade,
  sender_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  recipient_id uuid not null references public.profiles(id) on delete cascade,
  signal jsonb not null check(jsonb_typeof(signal)='object'),
  created_at timestamptz not null default now()
);
create index if not exists call_signals_recipient on public.call_signals(call_id,recipient_id,id);
alter table public.call_signals enable row level security;
drop policy if exists call_signals_pair_select on public.call_signals;
create policy call_signals_pair_select on public.call_signals for select to authenticated
  using(recipient_id=auth.uid() or sender_id=auth.uid());
drop policy if exists call_signals_pair_insert on public.call_signals;
create policy call_signals_pair_insert on public.call_signals for insert to authenticated
  with check(sender_id=auth.uid() and exists(select 1 from public.call_sessions c where c.id=call_id and (c.caller_id=auth.uid() or c.callee_id=auth.uid()) and recipient_id in(c.caller_id,c.callee_id)));

grant select,insert,update on public.call_sessions to authenticated;
grant select,insert on public.call_signals to authenticated;
revoke all on public.call_sessions,public.call_signals from anon;
notify pgrst,'reload schema';
commit;

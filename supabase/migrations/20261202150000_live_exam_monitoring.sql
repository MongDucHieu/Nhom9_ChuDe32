create table public.exam_live_attempts (
  room_id uuid not null references public.exam_rooms(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  started_at timestamptz not null default now(),
  violation_count integer not null default 0 check (violation_count >= 0),
  locked_at timestamptz,
  ended_at timestamptz,
  primary key (room_id, student_id)
);

create table public.exam_live_events (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null,
  student_id uuid not null,
  event_type text not null check (
    event_type in ('app_background', 'lost_focus', 'screen_covered')
  ),
  occurred_at timestamptz not null default now(),
  violation_number integer not null check (violation_number > 0),
  foreign key (room_id, student_id)
    references public.exam_live_attempts(room_id, student_id) on delete cascade
);

create index exam_live_events_room_time_idx
  on public.exam_live_events(room_id, occurred_at desc);

alter table public.exam_live_attempts enable row level security;
alter table public.exam_live_events enable row level security;
grant select on public.exam_live_attempts, public.exam_live_events to authenticated;

create policy "students and room teachers read live exam attempts"
on public.exam_live_attempts for select to authenticated
using (
  student_id = (select auth.uid())
  or exists (
    select 1 from public.exam_rooms r
    where r.id = room_id and r.teacher_id = (select auth.uid())
  )
);

create policy "students and room teachers read live exam events"
on public.exam_live_events for select to authenticated
using (
  student_id = (select auth.uid())
  or exists (
    select 1 from public.exam_rooms r
    where r.id = room_id and r.teacher_id = (select auth.uid())
  )
);

create or replace function public.start_exam_live_attempt(target_room uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  current_attempt public.exam_live_attempts%rowtype;
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'room_participants'
  ) then
    alter publication supabase_realtime add table public.room_participants;
  end if;
  if not exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = 'student'
  ) then
    raise exception 'Only student accounts may start an exam' using errcode = '42501';
  end if;
  if not exists (
    select 1
    from public.room_participants rp
    join public.exam_rooms r on r.id = rp.room_id
    where rp.room_id = target_room
      and rp.student_id = (select auth.uid())
      and r.closed_at is null
      and now() between r.starts_at and r.ends_at
  ) then
    raise exception 'Student is not an active participant in this exam room'
      using errcode = '42501';
  end if;

  insert into public.exam_live_attempts(room_id, student_id)
  values (target_room, (select auth.uid()))
  on conflict (room_id, student_id) do nothing;

  select * into current_attempt
  from public.exam_live_attempts
  where room_id = target_room and student_id = (select auth.uid())
  for update;
  if current_attempt.locked_at is not null then
    raise exception 'Exam attempt is locked';
  end if;
  if current_attempt.ended_at is not null then
    raise exception 'Exam attempt has already ended';
  end if;

  return jsonb_build_object(
    'started_at', current_attempt.started_at,
    'violation_count', current_attempt.violation_count
  );
end;
$$;

create or replace function public.record_exam_exit_event(
  target_room uuid,
  event_name text
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  current_attempt public.exam_live_attempts%rowtype;
  next_count integer;
begin
  if event_name not in ('app_background', 'lost_focus', 'screen_covered') then
    raise exception 'Unsupported exam exit event';
  end if;
  select * into current_attempt
  from public.exam_live_attempts
  where room_id = target_room and student_id = (select auth.uid())
  for update;
  if not found then
    raise exception 'Live exam attempt is not active';
  end if;
  if current_attempt.locked_at is not null or current_attempt.ended_at is not null then
    return jsonb_build_object(
      'violation_count', current_attempt.violation_count,
      'locked', current_attempt.locked_at is not null
    );
  end if;
  if exists (
    select 1
    from public.exam_live_events existing
    where existing.room_id = target_room
      and existing.student_id = (select auth.uid())
      and existing.occurred_at > now() - interval '2 seconds'
  ) then
    return jsonb_build_object(
      'violation_count', current_attempt.violation_count,
      'locked', false
    );
  end if;

  next_count := current_attempt.violation_count + 1;
  insert into public.exam_live_events(
    room_id, student_id, event_type, violation_number
  ) values (
    target_room, (select auth.uid()), event_name, next_count
  );
  update public.exam_live_attempts
  set
    violation_count = next_count,
    locked_at = case when next_count >= 3 then now() else null end
  where room_id = target_room and student_id = (select auth.uid());

  return jsonb_build_object(
    'violation_count', next_count,
    'locked', next_count >= 3
  );
end;
$$;

create or replace function public.prevent_locked_exam_submission()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.room_id is not null and exists (
    select 1
    from public.exam_live_attempts live
    where live.room_id = new.room_id
      and live.student_id = new.student_id
      and live.locked_at is not null
  ) then
    raise exception 'Exam attempt is locked after repeated app focus changes'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create or replace function public.finish_exam_live_attempt()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.room_id is not null then
    update public.exam_live_attempts
    set ended_at = new.submitted_at
    where room_id = new.room_id
      and student_id = new.student_id
      and ended_at is null;
  end if;
  return new;
end;
$$;

create trigger reject_locked_exam_attempts
before insert on public.attempts
for each row execute function public.prevent_locked_exam_submission();

create trigger finish_live_exam_attempt
after insert on public.attempts
for each row execute function public.finish_exam_live_attempt();

revoke all on function public.start_exam_live_attempt(uuid) from public, anon;
revoke all on function public.record_exam_exit_event(uuid, text) from public, anon;
grant execute on function public.start_exam_live_attempt(uuid) to authenticated;
grant execute on function public.record_exam_exit_event(uuid, text) to authenticated;

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'exam_live_attempts'
  ) then
    alter publication supabase_realtime add table public.exam_live_attempts;
  end if;
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'exam_live_events'
  ) then
    alter publication supabase_realtime add table public.exam_live_events;
  end if;
end;
$$;

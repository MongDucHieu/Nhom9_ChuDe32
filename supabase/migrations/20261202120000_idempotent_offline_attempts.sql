create table if not exists public.attempt_submission_keys (
  student_id uuid not null references public.profiles(id) on delete cascade,
  request_id text not null check (length(request_id) between 1 and 100),
  attempt_id uuid references public.attempts(id) on delete set null,
  created_at timestamptz not null default now(),
  primary key (student_id, request_id)
);

alter table public.attempt_submission_keys enable row level security;
revoke all on public.attempt_submission_keys from public, anon, authenticated;

create or replace function public.submit_attempt_idempotent(
  client_request_id text,
  attempt_mode text,
  target_exam uuid,
  target_room uuid,
  attempt_started_at timestamptz,
  attempt_submitted_at timestamptz,
  elapsed_seconds integer,
  submitted_answers jsonb,
  exit_events jsonb default '[]'::jsonb
)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  current_student uuid := (select auth.uid());
  new_attempt uuid;
  inserted_rows integer;
begin
  if current_student is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if client_request_id is null
     or length(trim(client_request_id)) not between 1 and 100 then
    raise exception 'Invalid request id';
  end if;
  if attempt_mode = 'exam' then
    raise exception 'Official exam submissions cannot be queued offline';
  end if;
  if attempt_mode not in ('practice', 'mock') then
    raise exception 'Invalid attempt mode';
  end if;
  if not exists (
    select 1 from public.profiles
    where id = current_student and role = 'student'
  ) then
    raise exception 'Only student accounts may submit attempts'
      using errcode = '42501';
  end if;

  insert into public.attempt_submission_keys(student_id, request_id)
  values (current_student, trim(client_request_id))
  on conflict (student_id, request_id) do nothing;
  get diagnostics inserted_rows = row_count;

  if inserted_rows = 0 then
    select attempt_id into new_attempt
    from public.attempt_submission_keys
    where student_id = current_student
      and request_id = trim(client_request_id);
    if new_attempt is not null then
      return new_attempt;
    end if;
    raise exception 'A matching attempt submission is still being processed';
  end if;

  new_attempt := public.submit_attempt(
    attempt_mode,
    null,
    null,
    attempt_started_at,
    attempt_submitted_at,
    elapsed_seconds,
    submitted_answers,
    exit_events
  );

  update public.attempt_submission_keys
  set attempt_id = new_attempt
  where student_id = current_student
    and request_id = trim(client_request_id);

  return new_attempt;
end;
$$;

revoke all on function public.submit_attempt_idempotent(
  text, text, uuid, uuid, timestamptz, timestamptz, integer, jsonb, jsonb
) from public, anon;
grant execute on function public.submit_attempt_idempotent(
  text, text, uuid, uuid, timestamptz, timestamptz, integer, jsonb, jsonb
) to authenticated;

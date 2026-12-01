create extension if not exists pgcrypto;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('teacher', 'student')),
  display_name text not null default '',
  created_at timestamptz not null default now()
);

create table public.classes (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 120),
  created_at timestamptz not null default now()
);

create table public.class_members (
  class_id uuid not null references public.classes(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (class_id, student_id)
);

create table public.knowledge_sections (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  title_vi text not null,
  title_en text not null
);

create table public.questions (
  id text primary key,
  section_id uuid references public.knowledge_sections(id) on delete set null,
  content jsonb not null,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table public.question_answers (
  question_id text primary key references public.questions(id) on delete cascade,
  correct_choice text not null check (correct_choice in ('A', 'B', 'C', 'D'))
);

create table public.exams (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  class_id uuid not null references public.classes(id) on delete cascade,
  title text not null check (length(trim(title)) between 1 and 160),
  duration_minutes integer not null check (duration_minutes between 1 and 360),
  question_count integer not null check (question_count > 0),
  allow_image_tutor boolean not null default false,
  created_at timestamptz not null default now(),
  unique (id, class_id)
);

create table public.exam_questions (
  exam_id uuid not null references public.exams(id) on delete cascade,
  question_id text not null references public.questions(id) on delete restrict,
  position integer not null check (position > 0),
  primary key (exam_id, question_id),
  unique (exam_id, position)
);

create table public.exam_rooms (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exams(id) on delete cascade,
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  join_pin text not null unique check (join_pin ~ '^[0-9]{6}$'),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  closed_at timestamptz,
  created_at timestamptz not null default now(),
  check (ends_at > starts_at),
  unique (id, exam_id)
);

create table public.room_participants (
  room_id uuid not null references public.exam_rooms(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (room_id, student_id)
);

create table public.attempts (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  mode text not null check (mode in ('practice', 'mock', 'exam')),
  exam_id uuid references public.exams(id),
  room_id uuid,
  started_at timestamptz not null,
  submitted_at timestamptz not null,
  duration_seconds integer not null check (duration_seconds >= 0),
  total integer not null check (total >= 0),
  correct integer not null check (correct between 0 and total),
  score numeric(5, 2) not null check (score between 0 and 10),
  created_at timestamptz not null default now(),
  check (submitted_at >= started_at),
  check ((mode = 'exam' and exam_id is not null and room_id is not null)
      or (mode <> 'exam' and room_id is null)),
  foreign key (room_id, exam_id)
    references public.exam_rooms(id, exam_id)
);

create table public.attempt_answers (
  attempt_id uuid not null references public.attempts(id) on delete cascade,
  question_id text not null references public.questions(id) on delete restrict,
  selected_choice text check (selected_choice in ('A', 'B', 'C', 'D')),
  is_correct boolean not null,
  primary key (attempt_id, question_id)
);

create table public.attempt_exit_events (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.attempts(id) on delete cascade,
  event_type text not null check (length(trim(event_type)) between 1 and 80),
  occurred_at timestamptz not null
);

create table public.tutor_request_windows (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  window_started_at timestamptz not null,
  request_count integer not null check (request_count > 0)
);

create index classes_teacher_idx on public.classes(teacher_id);
create index class_members_student_idx on public.class_members(student_id);
create index exams_class_created_idx on public.exams(class_id, created_at desc);
create index rooms_exam_status_idx on public.exam_rooms(exam_id, starts_at, ends_at);
create index participants_student_idx on public.room_participants(student_id);
create index attempts_student_submitted_idx on public.attempts(student_id, submitted_at desc);
create index attempts_exam_submitted_idx on public.attempts(exam_id, submitted_at desc);
create index attempt_exit_events_attempt_idx
  on public.attempt_exit_events(attempt_id, occurred_at);
create unique index attempts_one_per_room_idx
  on public.attempts(room_id, student_id) where room_id is not null;
create index questions_section_idx on public.questions(section_id);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  selected_role text := coalesce(new.raw_user_meta_data ->> 'role', 'student');
begin
  if selected_role not in ('teacher', 'student') then
    raise exception 'Unsupported account role';
  end if;

  insert into public.profiles (id, role, display_name)
  values (
    new.id,
    selected_role,
    coalesce(new.raw_user_meta_data ->> 'display_name', '')
  );
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.is_teacher()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = 'teacher'
  );
$$;

create or replace function public.owns_class(target_class uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.classes
    where id = target_class and teacher_id = (select auth.uid())
  );
$$;

create or replace function public.is_class_member(target_class uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.class_members
    where class_id = target_class and student_id = (select auth.uid())
  );
$$;

create or replace function public.can_view_student(target_student uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
    from public.class_members cm
    join public.classes c on c.id = cm.class_id
    where cm.student_id = target_student and c.teacher_id = (select auth.uid())
  );
$$;

create or replace function public.can_view_exam(target_exam uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.exams e
    where e.id = target_exam
      and (
        e.teacher_id = (select auth.uid())
        or public.is_class_member(e.class_id)
      )
  );
$$;

create or replace function public.is_room_participant(target_room uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.room_participants rp
    where rp.room_id = target_room and rp.student_id = (select auth.uid())
  );
$$;

create or replace function public.has_active_exam_room()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
    from public.room_participants rp
    join public.exam_rooms r on r.id = rp.room_id
    join public.profiles p on p.id = rp.student_id
    where rp.student_id = (select auth.uid())
      and p.role = 'student'
      and r.closed_at is null
      and now() between r.starts_at and r.ends_at
  );
$$;

create or replace function public.consume_tutor_request()
returns boolean
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  current_count integer;
begin
  if (select auth.uid()) is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  insert into public.tutor_request_windows(user_id, window_started_at, request_count)
  values ((select auth.uid()), now(), 1)
  on conflict (user_id) do update
  set
    window_started_at = case
      when public.tutor_request_windows.window_started_at <= now() - interval '1 minute'
        then now()
      else public.tutor_request_windows.window_started_at
    end,
    request_count = case
      when public.tutor_request_windows.window_started_at <= now() - interval '1 minute'
        then 1
      else public.tutor_request_windows.request_count + 1
    end
  returning request_count into current_count;

  return current_count <= 10;
end;
$$;

revoke all on function public.is_teacher() from public, anon;
revoke all on function public.owns_class(uuid) from public, anon;
revoke all on function public.is_class_member(uuid) from public, anon;
revoke all on function public.can_view_student(uuid) from public, anon;
revoke all on function public.can_view_exam(uuid) from public, anon;
revoke all on function public.is_room_participant(uuid) from public, anon;
revoke all on function public.has_active_exam_room() from public, anon;
revoke all on function public.consume_tutor_request() from public, anon;
grant execute on function public.is_teacher() to authenticated;
grant execute on function public.owns_class(uuid) to authenticated;
grant execute on function public.is_class_member(uuid) to authenticated;
grant execute on function public.can_view_student(uuid) to authenticated;
grant execute on function public.can_view_exam(uuid) to authenticated;
grant execute on function public.is_room_participant(uuid) to authenticated;
grant execute on function public.has_active_exam_room() to authenticated;
grant execute on function public.consume_tutor_request() to authenticated;

alter table public.profiles enable row level security;
alter table public.classes enable row level security;
alter table public.class_members enable row level security;
alter table public.knowledge_sections enable row level security;
alter table public.questions enable row level security;
alter table public.question_answers enable row level security;
alter table public.exams enable row level security;
alter table public.exam_questions enable row level security;
alter table public.exam_rooms enable row level security;
alter table public.room_participants enable row level security;
alter table public.attempts enable row level security;
alter table public.attempt_answers enable row level security;
alter table public.attempt_exit_events enable row level security;
alter table public.tutor_request_windows enable row level security;

grant usage on schema public to authenticated;
grant select on
  public.profiles,
  public.classes,
  public.class_members,
  public.knowledge_sections,
  public.questions,
  public.exams,
  public.exam_questions,
  public.exam_rooms,
  public.room_participants,
  public.attempts,
  public.attempt_answers,
  public.attempt_exit_events
to authenticated;
grant insert, update, delete on
  public.classes,
  public.questions,
  public.exams,
  public.exam_questions,
  public.exam_rooms,
  public.class_members
to authenticated;
grant update (display_name) on public.profiles to authenticated;

create policy "profiles read self or class teacher"
on public.profiles for select to authenticated
using (id = (select auth.uid()) or public.can_view_student(id));

revoke update on public.profiles from authenticated;
grant update (display_name) on public.profiles to authenticated;
create policy "profiles update own display name"
on public.profiles for update to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()));

create policy "teachers manage their classes"
on public.classes for all to authenticated
using (teacher_id = (select auth.uid()) and public.is_teacher())
with check (teacher_id = (select auth.uid()) and public.is_teacher());

create policy "class members visible to class"
on public.class_members for select to authenticated
using (student_id = (select auth.uid()) or public.owns_class(class_id));

create policy "teachers remove class members"
on public.class_members for delete to authenticated
using (public.owns_class(class_id));

create policy "authenticated read knowledge sections"
on public.knowledge_sections for select to authenticated
using (true);

create policy "authenticated read questions"
on public.questions for select to authenticated
using (true);

create policy "teachers manage own questions"
on public.questions for insert to authenticated
with check (created_by = (select auth.uid()) and public.is_teacher());

create policy "teachers update own questions"
on public.questions for update to authenticated
using (created_by = (select auth.uid()) and public.is_teacher())
with check (created_by = (select auth.uid()) and public.is_teacher());

create policy "teachers manage their exams"
on public.exams for all to authenticated
using (teacher_id = (select auth.uid()) and public.owns_class(class_id))
with check (teacher_id = (select auth.uid()) and public.owns_class(class_id));

create policy "students and teachers read exam question links"
on public.exam_questions for select to authenticated
using (public.can_view_exam(exam_id));

create policy "teachers manage exam question links"
on public.exam_questions for all to authenticated
using (exists (
  select 1 from public.exams e
  where e.id = exam_id and e.teacher_id = (select auth.uid())
))
with check (exists (
  select 1 from public.exams e
  where e.id = exam_id and e.teacher_id = (select auth.uid())
));

create policy "teachers manage rooms"
on public.exam_rooms for all to authenticated
using (
  teacher_id = (select auth.uid())
  and public.is_teacher()
  and exists (
    select 1 from public.exams e
    where e.id = exam_id and e.teacher_id = (select auth.uid())
  )
)
with check (
  teacher_id = (select auth.uid())
  and public.is_teacher()
  and exists (
    select 1 from public.exams e
    where e.id = exam_id and e.teacher_id = (select auth.uid())
  )
);

create policy "participants read their rooms"
on public.exam_rooms for select to authenticated
using (public.is_room_participant(id));

create policy "participants and teachers read room participants"
on public.room_participants for select to authenticated
using (
  student_id = (select auth.uid())
  or exists (
    select 1 from public.exam_rooms r
    where r.id = room_id and r.teacher_id = (select auth.uid())
  )
);

create policy "attempts read own or managed class results"
on public.attempts for select to authenticated
using (
  student_id = (select auth.uid())
  or exists (
    select 1 from public.exams e
    where e.id = exam_id and e.teacher_id = (select auth.uid())
  )
);

create policy "attempt answers read own or managed class results"
on public.attempt_answers for select to authenticated
using (
  exists (
    select 1 from public.attempts a
    where a.id = attempt_id
      and (
        a.student_id = (select auth.uid())
        or exists (
          select 1 from public.exams e
          where e.id = a.exam_id and e.teacher_id = (select auth.uid())
        )
      )
  )
);

create policy "attempt exit events read own or managed class results"
on public.attempt_exit_events for select to authenticated
using (
  exists (
    select 1 from public.attempts a
    where a.id = attempt_id
      and (
        a.student_id = (select auth.uid())
        or exists (
          select 1 from public.exams e
          where e.id = a.exam_id and e.teacher_id = (select auth.uid())
        )
      )
  )
);

revoke all on public.question_answers from anon, authenticated;
revoke all on public.question_answers from public;

create or replace function public.add_student_to_class(
  target_class uuid,
  student_email text
)
returns void
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
declare
  matched_student uuid;
begin
  if not public.owns_class(target_class) then
    raise exception 'Not authorized to manage this class' using errcode = '42501';
  end if;

  select u.id into matched_student
  from auth.users u
  join public.profiles p on p.id = u.id
  where lower(u.email) = lower(trim(student_email))
    and p.role = 'student';

  if matched_student is null then
    raise exception 'No student account found for this email';
  end if;

  insert into public.class_members (class_id, student_id)
  values (target_class, matched_student)
  on conflict do nothing;
end;
$$;

create or replace function public.join_exam_room(room_pin text)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  matched_room public.exam_rooms%rowtype;
  exam_class uuid;
begin
  if not exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = 'student'
  ) then
    raise exception 'Only student accounts may join exam rooms' using errcode = '42501';
  end if;

  select r.* into matched_room
  from public.exam_rooms r
  where r.join_pin = trim(room_pin)
  for update;

  if matched_room.id is null then
    raise exception 'Invalid room PIN';
  end if;
  if matched_room.closed_at is not null then
    raise exception 'Exam room is closed';
  end if;
  if now() < matched_room.starts_at or now() > matched_room.ends_at then
    raise exception 'Exam room is not currently open';
  end if;

  select class_id into exam_class
  from public.exams where id = matched_room.exam_id;
  if not public.is_class_member(exam_class) then
    raise exception 'Student is not enrolled in this exam class' using errcode = '42501';
  end if;

  insert into public.room_participants(room_id, student_id)
  values (matched_room.id, (select auth.uid()))
  on conflict do nothing;

  return matched_room.id;
end;
$$;

create or replace function public.create_exam_room(
  target_class uuid,
  exam_title text,
  starts_at timestamptz,
  ends_at timestamptz,
  duration_minutes integer,
  desired_question_count integer,
  questions jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  new_exam uuid;
  new_room uuid;
  new_pin text;
  question_count integer;
begin
  if not public.owns_class(target_class) or not public.is_teacher() then
    raise exception 'Not authorized to create exams for this class' using errcode = '42501';
  end if;
  if length(trim(exam_title)) = 0 or ends_at <= starts_at then
    raise exception 'Exam title or schedule is invalid';
  end if;
  if duration_minutes < 1 or duration_minutes > 360
     or desired_question_count < 1 then
    raise exception 'Exam duration is invalid';
  end if;
  if jsonb_typeof(questions) <> 'array' or jsonb_array_length(questions) = 0 then
    raise exception 'A question bank is required to create an exam';
  end if;

  select count(distinct q.value ->> 'id') into question_count
  from (
    select value from jsonb_array_elements(questions)
  ) q(value)
  join public.questions existing on existing.id = q.value ->> 'id'
  join public.question_answers qa on qa.question_id = existing.id;
  if question_count <> jsonb_array_length(questions) then
    raise exception 'Question bank is incomplete or contains duplicate IDs';
  end if;

  insert into public.exams(
    teacher_id, class_id, title, duration_minutes, question_count
  ) values (
    (select auth.uid()), target_class, trim(exam_title),
    duration_minutes, least(question_count, desired_question_count)
  ) returning id into new_exam;

  insert into public.exam_questions(exam_id, question_id, position)
  select new_exam, available.id, row_number() over (order by random())
  from (
    select q.value ->> 'id' as id
    from jsonb_array_elements(questions) q(value)
    join public.questions existing on existing.id = q.value ->> 'id'
    join public.question_answers qa on qa.question_id = q.value ->> 'id'
    group by q.value ->> 'id'
    order by random()
    limit least(question_count, desired_question_count)
  ) available;

  loop
    new_pin := lpad((floor(random() * 1000000))::integer::text, 6, '0');
    insert into public.exam_rooms(
      exam_id, teacher_id, join_pin, starts_at, ends_at
    ) values (
      new_exam, (select auth.uid()), new_pin, starts_at, ends_at
    )
    on conflict (join_pin) do nothing
    returning id into new_room;
    exit when new_room is not null;
  end loop;

  return jsonb_build_object(
    'exam_id', new_exam,
    'room_id', new_room,
    'join_pin', new_pin,
    'question_count', least(question_count, desired_question_count)
  );
end;
$$;

create or replace function public.submit_attempt(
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
  new_attempt uuid;
  answer_count integer;
  correct_count integer;
begin
  if (select auth.uid()) is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if not exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = 'student'
  ) then
    raise exception 'Only student accounts may submit attempts' using errcode = '42501';
  end if;
  if attempt_mode not in ('practice', 'mock', 'exam') then
    raise exception 'Invalid attempt mode';
  end if;
  if jsonb_typeof(submitted_answers) <> 'array' or jsonb_array_length(submitted_answers) = 0 then
    raise exception 'Answers must be a non-empty array';
  end if;
  if attempt_submitted_at < attempt_started_at or elapsed_seconds < 0 then
    raise exception 'Invalid attempt timestamps';
  end if;
  if abs(
    extract(epoch from (attempt_submitted_at - attempt_started_at))::integer
    - elapsed_seconds
  ) > 10 then
    raise exception 'Attempt duration does not match timestamps';
  end if;
  if attempt_mode <> 'exam' and (target_exam is not null or target_room is not null) then
    raise exception 'Practice and mock attempts cannot reference an exam room';
  end if;
  exit_events := coalesce(exit_events, '[]'::jsonb);
  if jsonb_typeof(exit_events) <> 'array' then
    raise exception 'Exit events must be an array';
  end if;

  if attempt_mode = 'exam' then
    if target_exam is null or target_room is null
       or not exists (
         select 1 from public.room_participants rp
         join public.exam_rooms r on r.id = rp.room_id
         where rp.room_id = target_room
           and rp.student_id = (select auth.uid())
           and r.exam_id = target_exam
           and r.closed_at is null
           and now() between r.starts_at and r.ends_at
           and attempt_started_at >= rp.joined_at
           and attempt_submitted_at <= now()
       ) then
      raise exception 'Student is not an active participant in this exam room' using errcode = '42501';
    end if;
    if exists (
      select 1
      from public.exam_questions eq
      where eq.exam_id = target_exam
        and not exists (
          select 1
          from jsonb_array_elements(submitted_answers) a(value)
          where a.value ->> 'question_id' = eq.question_id
        )
    ) then
      raise exception 'All exam questions must be submitted';
    end if;
  end if;

  select count(*), count(*) filter (
    where qa.correct_choice = upper(trim(a.value ->> 'choice'))
  )
  into answer_count, correct_count
  from jsonb_array_elements(submitted_answers) a(value)
  join public.question_answers qa
    on qa.question_id = a.value ->> 'question_id';

  if answer_count <> jsonb_array_length(submitted_answers)
     or (
       attempt_mode = 'exam'
       and exists (
         select 1
         from jsonb_array_elements(submitted_answers) a(value)
         where not exists (
           select 1 from public.exam_questions eq
           where eq.exam_id = target_exam
             and eq.question_id = a.value ->> 'question_id'
         )
       )
     ) then
    raise exception 'One or more submitted questions do not exist';
  end if;

  insert into public.attempts (
    student_id, mode, exam_id, room_id, started_at, submitted_at,
    duration_seconds, total, correct, score
  ) values (
    (select auth.uid()), attempt_mode, target_exam, target_room,
    attempt_started_at, attempt_submitted_at, elapsed_seconds,
    answer_count, correct_count, round(correct_count * 10.0 / answer_count, 2)
  ) returning id into new_attempt;

  insert into public.attempt_answers(attempt_id, question_id, selected_choice, is_correct)
  select
    new_attempt,
    a.value ->> 'question_id',
    nullif(upper(trim(a.value ->> 'choice')), ''),
    qa.correct_choice = upper(trim(a.value ->> 'choice'))
  from jsonb_array_elements(submitted_answers) a(value)
  join public.question_answers qa
    on qa.question_id = a.value ->> 'question_id';

  insert into public.attempt_exit_events(attempt_id, event_type, occurred_at)
  select
    new_attempt,
    trim(event.value ->> 'type'),
    (event.value ->> 'occurredAtIso')::timestamptz
  from jsonb_array_elements(exit_events) event(value)
  where length(trim(event.value ->> 'type')) between 1 and 80
    and (event.value ->> 'occurredAtIso') is not null;

  return new_attempt;
end;
$$;

revoke all on function public.add_student_to_class(uuid, text) from public, anon;
revoke all on function public.join_exam_room(text) from public, anon;
revoke all on function public.create_exam_room(uuid, text, timestamptz, timestamptz, integer, integer, jsonb) from public, anon;
revoke all on function public.submit_attempt(text, uuid, uuid, timestamptz, timestamptz, integer, jsonb, jsonb) from public, anon;
grant execute on function public.add_student_to_class(uuid, text) to authenticated;
grant execute on function public.join_exam_room(text) to authenticated;
grant execute on function public.create_exam_room(uuid, text, timestamptz, timestamptz, integer, integer, jsonb) to authenticated;
grant execute on function public.submit_attempt(text, uuid, uuid, timestamptz, timestamptz, integer, jsonb, jsonb) to authenticated;

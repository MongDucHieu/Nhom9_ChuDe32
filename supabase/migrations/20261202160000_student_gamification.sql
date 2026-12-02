create table public.student_gamification (
  student_id uuid primary key references public.profiles(id) on delete cascade,
  current_streak integer not null default 0 check (current_streak >= 0),
  best_streak integer not null default 0 check (best_streak >= 0),
  last_activity_on date,
  points bigint not null default 0 check (points >= 0),
  updated_at timestamptz not null default now()
);

create table public.student_topic_progress (
  student_id uuid not null references public.profiles(id) on delete cascade,
  section_id uuid not null references public.knowledge_sections(id) on delete cascade,
  answered_count integer not null default 0 check (answered_count >= 0),
  correct_count integer not null default 0 check (correct_count between 0 and answered_count),
  badge_earned_at timestamptz,
  primary key (student_id, section_id)
);

alter table public.student_gamification enable row level security;
alter table public.student_topic_progress enable row level security;
grant select on public.student_gamification, public.student_topic_progress
  to authenticated;

create policy "students and teachers read permitted gamification"
on public.student_gamification for select to authenticated
using (
  student_id = (select auth.uid())
  or public.can_view_student(student_id)
);

create policy "students and teachers read permitted topic progress"
on public.student_topic_progress for select to authenticated
using (
  student_id = (select auth.uid())
  or public.can_view_student(student_id)
);

create or replace function public.update_student_streak()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  today_utc date := (now() at time zone 'UTC')::date;
begin
  insert into public.student_gamification(
    student_id, current_streak, best_streak, last_activity_on, points
  ) values (
    new.student_id, 1, 1, today_utc, new.correct * 10
  )
  on conflict (student_id) do update
  set
    current_streak = case
      when public.student_gamification.last_activity_on = today_utc
        then public.student_gamification.current_streak
      when public.student_gamification.last_activity_on = today_utc - 1
        then public.student_gamification.current_streak + 1
      else 1
    end,
    best_streak = greatest(
      public.student_gamification.best_streak,
      case
        when public.student_gamification.last_activity_on = today_utc
          then public.student_gamification.current_streak
        when public.student_gamification.last_activity_on = today_utc - 1
          then public.student_gamification.current_streak + 1
        else 1
      end
    ),
    last_activity_on = today_utc,
    points = public.student_gamification.points + excluded.points,
    updated_at = now();
  return new;
end;
$$;

create trigger record_student_gamification
after insert on public.attempts
for each row execute function public.update_student_streak();

create or replace function public.update_student_topic_progress()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  question_section uuid;
begin
  select section_id into question_section
  from public.questions
  where id = new.question_id;
  if question_section is null then
    return new;
  end if;

  insert into public.student_topic_progress(
    student_id, section_id, answered_count, correct_count
  ) values (
    (select student_id from public.attempts where id = new.attempt_id),
    question_section,
    1,
    case when new.is_correct then 1 else 0 end
  )
  on conflict (student_id, section_id) do update
  set
    answered_count = public.student_topic_progress.answered_count + 1,
    correct_count = public.student_topic_progress.correct_count
      + case when new.is_correct then 1 else 0 end,
    badge_earned_at = case
      when public.student_topic_progress.badge_earned_at is not null
        then public.student_topic_progress.badge_earned_at
      when public.student_topic_progress.correct_count
        + case when new.is_correct then 1 else 0 end >= 10
        then now()
      else null
    end;
  return new;
end;
$$;

create trigger record_student_topic_progress
after insert on public.attempt_answers
for each row execute function public.update_student_topic_progress();

create or replace function public.get_my_gamification()
returns jsonb
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  user_id uuid := (select auth.uid());
begin
  if user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'current_streak', coalesce(g.current_streak, 0),
    'best_streak', coalesce(g.best_streak, 0),
    'points', coalesce(g.points, 0),
    'last_activity_on', g.last_activity_on,
    'badges', coalesce((
      select jsonb_agg(jsonb_build_object(
        'section', s.title_vi,
        'earned_at', p.badge_earned_at
      ) order by p.badge_earned_at desc)
      from public.student_topic_progress p
      join public.knowledge_sections s on s.id = p.section_id
      where p.student_id = user_id and p.badge_earned_at is not null
    ), '[]'::jsonb)
  )
  from (select 1) seed
  left join public.student_gamification g on g.student_id = user_id;
end;
$$;

create or replace function public.get_my_class_leaderboards()
returns jsonb
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  user_id uuid := (select auth.uid());
  result jsonb;
begin
  if user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select coalesce(jsonb_agg(
    jsonb_build_object(
      'class_id', c.id,
      'class_name', c.name,
      'students', (
        select coalesce(jsonb_agg(jsonb_build_object(
          'student_id', ranked.student_id,
          'display_name', ranked.display_name,
          'points', ranked.points,
          'current_streak', ranked.current_streak
        ) order by ranked.points desc, ranked.current_streak desc), '[]'::jsonb)
        from (
          select p.id as student_id, p.display_name,
            coalesce(g.points, 0) as points,
            coalesce(g.current_streak, 0) as current_streak
          from public.class_members members
          join public.profiles p on p.id = members.student_id
          left join public.student_gamification g on g.student_id = p.id
          where members.class_id = c.id
          order by points desc, current_streak desc, p.display_name
          limit 10
        ) ranked
      )
    ) order by c.name
  ), '[]'::jsonb)
  into result
  from public.class_members my_membership
  join public.classes c on c.id = my_membership.class_id
  where my_membership.student_id = user_id;

  return result;
end;
$$;

revoke all on function public.update_student_streak() from public, anon, authenticated;
revoke all on function public.update_student_topic_progress() from public, anon, authenticated;
revoke all on function public.get_my_gamification() from public, anon;
revoke all on function public.get_my_class_leaderboards() from public, anon;
grant execute on function public.get_my_gamification() to authenticated;
grant execute on function public.get_my_class_leaderboards() to authenticated;

create or replace function public.normalize_unanswered_exam_answer()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  new.is_correct := coalesce(new.is_correct, false);
  return new;
end;
$$;

create trigger normalize_unanswered_attempt_answer
before insert or update on public.attempt_answers
for each row execute function public.normalize_unanswered_exam_answer();

create or replace function public.submit_exam_attempt_with_result(
  target_exam uuid,
  target_room uuid,
  attempt_started_at timestamptz,
  attempt_submitted_at timestamptz,
  elapsed_seconds integer,
  submitted_answers jsonb,
  exit_events jsonb default '[]'::jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  created_attempt uuid;
  result_row public.attempts%rowtype;
  correct_question_ids jsonb;
begin
  created_attempt := public.submit_attempt(
    'exam',
    target_exam,
    target_room,
    attempt_started_at,
    attempt_submitted_at,
    elapsed_seconds,
    submitted_answers,
    exit_events
  );

  select * into result_row
  from public.attempts
  where id = created_attempt;

  select coalesce(jsonb_agg(question_id), '[]'::jsonb)
  into correct_question_ids
  from public.attempt_answers
  where attempt_id = created_attempt and is_correct;

  return jsonb_build_object(
    'attempt_id', result_row.id,
    'submitted_at', result_row.submitted_at,
    'correct', result_row.correct,
    'total', result_row.total,
    'score', result_row.score,
    'correct_question_ids', correct_question_ids
  );
end;
$$;

revoke all on function public.submit_exam_attempt_with_result(
  uuid, uuid, timestamptz, timestamptz, integer, jsonb, jsonb
) from public, anon;
grant execute on function public.submit_exam_attempt_with_result(
  uuid, uuid, timestamptz, timestamptz, integer, jsonb, jsonb
) to authenticated;

revoke all on function public.normalize_unanswered_exam_answer()
  from public, anon, authenticated;

create or replace function public.get_teacher_questions()
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  result jsonb;
begin
  if not public.is_teacher() then
    raise exception 'Teacher account required' using errcode = '42501';
  end if;

  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'id', q.id,
        'content', q.content,
        'correct_choice', qa.correct_choice
      ) order by q.created_at desc, q.id
    ),
    '[]'::jsonb
  )
  into result
  from public.questions q
  join public.question_answers qa on qa.question_id = q.id
  where q.created_by = (select auth.uid());

  return result;
end;
$$;

create or replace function public.upsert_teacher_questions(question_rows jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  item jsonb;
  v_question_id text;
  question_content jsonb;
  correct_choice text;
  affected integer;
  saved_ids jsonb := '[]'::jsonb;
begin
  if not public.is_teacher() then
    raise exception 'Teacher account required' using errcode = '42501';
  end if;
  if jsonb_typeof(question_rows) <> 'array'
     or jsonb_array_length(question_rows) < 1
     or jsonb_array_length(question_rows) > 100 then
    raise exception 'Import must contain between 1 and 100 questions';
  end if;

  for item in select value from jsonb_array_elements(question_rows)
  loop
    v_question_id := nullif(trim(item ->> 'id'), '');
    if v_question_id is null then
      v_question_id := 'teacher-' || replace(gen_random_uuid()::text, '-', '');
    end if;
    question_content := item -> 'content';
    correct_choice := upper(trim(item ->> 'correct_choice'));

    if length(v_question_id) > 120
       or jsonb_typeof(question_content) <> 'object'
       or question_content ?| array[
         'answer', 'correct_choice', 'answer_text_vi',
         'explanation_vi', 'explanation_en'
       ]
       or nullif(trim(question_content ->> 'vi_question'), '') is null
       or nullif(trim(question_content ->> 'topic_vi'), '') is null
       or coalesce((question_content ->> 'block')::integer, 0) not between 1 and 20
       or lower(coalesce(question_content ->> 'level', '')) not in
          ('remember', 'understand', 'apply')
       or jsonb_typeof(question_content -> 'options') <> 'object'
       or exists (
         select 1
         from unnest(array['A', 'B', 'C', 'D']) as choice(key)
         where nullif(trim(question_content -> 'options' ->> choice.key), '') is null
       )
       or correct_choice not in ('A', 'B', 'C', 'D') then
      raise exception 'Question data is incomplete or invalid';
    end if;

    insert into public.questions(id, content, created_by)
    values (v_question_id, question_content, (select auth.uid()))
    on conflict (id) do update
      set content = excluded.content
      where public.questions.created_by = (select auth.uid());
    get diagnostics affected = row_count;
    if affected = 0 then
      raise exception 'Question ID is already in use by another owner';
    end if;

    insert into public.question_answers(question_id, correct_choice)
    values (v_question_id, correct_choice)
    on conflict (question_id) do update
      set correct_choice = excluded.correct_choice
      where exists (
        select 1 from public.questions q
        where q.id = v_question_id and q.created_by = (select auth.uid())
      );

    saved_ids := saved_ids || jsonb_build_array(v_question_id);
  end loop;

  return saved_ids;
end;
$$;

create or replace function public.delete_teacher_question(question_id text)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if not public.is_teacher() then
    raise exception 'Teacher account required' using errcode = '42501';
  end if;

  delete from public.questions
  where id = question_id
    and created_by = (select auth.uid());
  if not found then
    raise exception 'Question not found or not owned by this teacher';
  end if;
end;
$$;

revoke all on function public.get_teacher_questions() from public, anon;
revoke all on function public.upsert_teacher_questions(jsonb) from public, anon;
revoke all on function public.delete_teacher_question(text) from public, anon;
grant execute on function public.get_teacher_questions() to authenticated;
grant execute on function public.upsert_teacher_questions(jsonb) to authenticated;
grant execute on function public.delete_teacher_question(text) to authenticated;

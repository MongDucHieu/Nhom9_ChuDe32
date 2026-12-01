grant usage on schema public to service_role;
grant select, insert, update
  on public.knowledge_sections, public.questions, public.question_answers
  to service_role;

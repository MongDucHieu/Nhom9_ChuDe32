alter table public.questions
  add column if not exists block_code text
    generated always as (content ->> 'block') stored,
  add column if not exists level_code text
    generated always as (lower(content ->> 'level')) stored,
  add column if not exists topic_vi_search text
    generated always as (lower(content ->> 'topic_vi')) stored,
  add column if not exists topic_en_search text
    generated always as (lower(content ->> 'topic_en')) stored;

create index if not exists questions_block_code_id_idx
  on public.questions (block_code, id);

create index if not exists questions_level_code_id_idx
  on public.questions (level_code, id);

create index if not exists questions_topic_vi_id_idx
  on public.questions (topic_vi_search, id);

create index if not exists questions_topic_en_id_idx
  on public.questions (topic_en_search, id);

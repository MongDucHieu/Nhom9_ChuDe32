create policy "class members read their exams"
on public.exams for select to authenticated
using (public.can_view_exam(id));

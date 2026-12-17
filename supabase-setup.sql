-- الصق هذا كاملًا في Supabase > SQL Editor ثم اضغط Run

create table if not exists public.files (
  id bigint generated always as identity primary key,
  title text not null,
  url text not null,
  path text,
  cat text not null,
  created_at timestamptz default now()
);

alter table public.files enable row level security;

create policy "الجميع يقرأ" on public.files
  for select using (true);

create policy "المشرف فقط يعدّل" on public.files
  for all to authenticated using (true) with check (true);

insert into storage.buckets (id, name, public)
values ('files', 'files', true)
on conflict (id) do nothing;

create policy "قراءة الملفات للجميع" on storage.objects
  for select using (bucket_id = 'files');

create policy "المشرف يرفع" on storage.objects
  for insert to authenticated with check (bucket_id = 'files');

create policy "المشرف يعدّل" on storage.objects
  for update to authenticated using (bucket_id = 'files');

create policy "المشرف يحذف" on storage.objects
  for delete to authenticated using (bucket_id = 'files');

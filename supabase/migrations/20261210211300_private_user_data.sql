create table if not exists public.user_checklists (
  user_id uuid not null references auth.users(id) on delete cascade,
  country_id text not null,
  offer_index smallint not null check (offer_index >= 0),
  checked_items jsonb not null default '[]'::jsonb check (jsonb_typeof(checked_items) = 'array'),
  updated_at timestamptz not null default now(),
  primary key (user_id, country_id, offer_index)
);

alter table public.user_checklists enable row level security;
grant select, insert, update, delete on public.user_checklists to authenticated;

create policy "Users read their own checklists"
  on public.user_checklists for select to authenticated
  using (user_id = (select auth.uid()));

create policy "Users create their own checklists"
  on public.user_checklists for insert to authenticated
  with check (user_id = (select auth.uid()));

create policy "Users update their own checklists"
  on public.user_checklists for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Users delete their own checklists"
  on public.user_checklists for delete to authenticated
  using (user_id = (select auth.uid()));

create table if not exists public.user_documents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  country_id text not null,
  offer_index smallint not null check (offer_index >= 0),
  storage_path text not null unique,
  original_name text not null,
  content_type text not null,
  size_bytes bigint not null check (size_bytes > 0 and size_bytes <= 10485760),
  created_at timestamptz not null default now(),
  check (storage_path like user_id::text || '/%')
);

create index if not exists user_documents_owner_offer_idx
  on public.user_documents (user_id, country_id, offer_index, created_at desc);

alter table public.user_documents enable row level security;
grant select, insert, delete on public.user_documents to authenticated;

create policy "Users read their own document records"
  on public.user_documents for select to authenticated
  using (user_id = (select auth.uid()));

create policy "Users create their own document records"
  on public.user_documents for insert to authenticated
  with check (user_id = (select auth.uid()));

create policy "Users delete their own document records"
  on public.user_documents for delete to authenticated
  using (user_id = (select auth.uid()));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'qualification-documents',
  'qualification-documents',
  false,
  10485760,
  array[
    'application/pdf',
    'image/jpeg',
    'image/png',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
  ]
)
on conflict (id) do update
set public = false,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

create policy "Users read their own private documents"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'qualification-documents'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy "Users upload their own private documents"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'qualification-documents'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy "Users delete their own private documents"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'qualification-documents'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

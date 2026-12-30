create table if not exists public.user_applications (
  user_id uuid not null references auth.users(id) on delete cascade,
  country_id text not null,
  offer_index smallint not null check (offer_index >= 0),
  status text not null default 'not_started'
    check (status in ('not_started', 'preparing', 'ready', 'submitted', 'interview', 'offer', 'closed')),
  updated_at timestamptz not null default now(),
  primary key (user_id, country_id, offer_index)
);

alter table public.user_applications enable row level security;
grant select, insert, update, delete on public.user_applications to authenticated;

create policy "Users read their own application stages"
  on public.user_applications for select to authenticated
  using (user_id = (select auth.uid()));

create policy "Users create their own application stages"
  on public.user_applications for insert to authenticated
  with check (user_id = (select auth.uid()));

create policy "Users update their own application stages"
  on public.user_applications for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Users delete their own application stages"
  on public.user_applications for delete to authenticated
  using (user_id = (select auth.uid()));

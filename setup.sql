-- Run once in the Supabase SQL Editor on a new project.
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '', bio text not null default ''
);
create table public.applications (
 id bigint generated always as identity primary key,
 user_id uuid not null references auth.users(id) on delete cascade,
 service text not null, details text not null,
 status text not null default 'Pending' check(status in ('Pending','In progress','Completed','Rejected')),
 payment text not null default 'Unpaid' check(payment in ('Unpaid','Paid')),
 created_at timestamptz not null default now()
);
create function public.is_identity_admin() returns boolean language sql stable as $$
 select coalesce(auth.jwt()->'app_metadata'->>'role' = 'admin', false);
$$;
alter table public.profiles enable row level security;
alter table public.applications enable row level security;
grant usage on schema public to authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select on public.applications to authenticated;
grant insert(user_id,service,details) on public.applications to authenticated;
grant update(status,payment) on public.applications to authenticated;
grant usage on sequence public.applications_id_seq to authenticated;
create policy profile_read on public.profiles for select to authenticated using (id=auth.uid());
create policy profile_insert on public.profiles for insert to authenticated with check (id=auth.uid());
create policy profile_update on public.profiles for update to authenticated using (id=auth.uid()) with check (id=auth.uid());
create policy application_read on public.applications for select to authenticated using (user_id=auth.uid() or public.is_identity_admin());
create policy application_insert on public.applications for insert to authenticated with check (user_id=auth.uid());
create policy application_admin_update on public.applications for update to authenticated using (public.is_identity_admin()) with check (public.is_identity_admin());

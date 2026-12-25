
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 role text not null check(role in ('worker','employer','admin')),
 full_name text not null, phone text, whatsapp text, city text, state text,
 experience_text text, machine_skills text[] not null default '{}',
 available_for_work boolean not null default false, factory_name text,
 factory_address text, photo_path text, media_paths text[] not null default '{}',
 trial_started_at timestamptz not null default now(),
 membership_expires_at timestamptz,
 membership_status text not null default 'trial' check(membership_status in ('trial','active','expired','pending')),
 created_at timestamptz not null default now()
);
create table if not exists public.jobs (
 id uuid primary key default gen_random_uuid(),
 employer_id uuid not null references public.profiles(id) on delete cascade,
 machine_type text not null, head_count integer check(head_count>0), machine_area text,
 monthly_salary numeric(12,2) check(monthly_salary>=0),
 operators_needed integer not null check(operators_needed>0),
 city text not null, state text not null, experience_required text,
 work_hours text, details text, status text not null default 'open' check(status in ('open','closed')),
 created_at timestamptz not null default now()
);
create table if not exists public.payments (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references public.profiles(id) on delete cascade,
 gateway_order_id text unique, gateway_payment_id text unique,
 amount_paise integer not null, currency text not null default 'INR',
 status text not null default 'created' check(status in ('created','paid','failed','refunded')),
 created_at timestamptz not null default now()
);
create table if not exists public.membership_plans (
 role text primary key check(role in ('worker','employer')),
 amount_paise integer not null, duration_days integer not null default 365
);
insert into public.membership_plans values ('worker',2500,365),('employer',10000,365)
on conflict(role) do update set amount_paise=excluded.amount_paise,duration_days=excluded.duration_days;

alter table public.profiles enable row level security;
alter table public.jobs enable row level security;
alter table public.payments enable row level security;
alter table public.membership_plans enable row level security;
create policy "profile self or active/trial members" on public.profiles for select to authenticated
using(id=auth.uid() or membership_status='active' or (membership_status='trial' and trial_started_at > now()-interval '3 hours'));
create policy "insert own profile" on public.profiles for insert to authenticated with check(id=auth.uid() and role in ('worker','employer'));
create policy "update own profile" on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
create policy "read open jobs" on public.jobs for select to authenticated using(status='open');
create policy "employer creates jobs" on public.jobs for insert to authenticated
with check(employer_id=auth.uid() and exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='employer'));
create policy "employer updates own jobs" on public.jobs for update to authenticated using(employer_id=auth.uid()) with check(employer_id=auth.uid());
create policy "read own payments" on public.payments for select to authenticated using(user_id=auth.uid());
create policy "read plans" on public.membership_plans for select to authenticated using(true);
create index if not exists jobs_location_idx on public.jobs(city,state);
create index if not exists jobs_machine_idx on public.jobs(machine_type);

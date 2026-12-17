-- WESSAL: الجداول الأساسية للمشروع الجديد
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  display_name text,
  country_code text,
  bio text,
  avatar_url text,
  created_at timestamptz default now()
);

create table if not exists public.social_accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  platform text not null,
  account_url text not null,
  account_name text,
  country_code text,
  description text,
  is_public boolean default true,
  created_at timestamptz default now()
);

create table if not exists public.follows (
  follower_id uuid not null references auth.users(id) on delete cascade,
  following_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz default now(),
  primary key (follower_id, following_id),
  check (follower_id <> following_id)
);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references auth.users(id) on delete cascade,
  social_account_id uuid references public.social_accounts(id) on delete set null,
  reason text not null,
  details text,
  created_at timestamptz default now()
);

alter table public.profiles enable row level security;
alter table public.social_accounts enable row level security;
alter table public.follows enable row level security;
alter table public.reports enable row level security;

drop policy if exists "Profiles are publicly readable" on public.profiles;
create policy "Profiles are publicly readable" on public.profiles for select using (true);
drop policy if exists "Users create own profile" on public.profiles;
create policy "Users create own profile" on public.profiles for insert with check (auth.uid() = id);
drop policy if exists "Users update own profile" on public.profiles;
create policy "Users update own profile" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "Public accounts are readable" on public.social_accounts;
create policy "Public accounts are readable" on public.social_accounts for select using (is_public = true or auth.uid() = user_id);
drop policy if exists "Users add own accounts" on public.social_accounts;
create policy "Users add own accounts" on public.social_accounts for insert with check (auth.uid() = user_id);
drop policy if exists "Users update own accounts" on public.social_accounts;
create policy "Users update own accounts" on public.social_accounts for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "Users delete own accounts" on public.social_accounts;
create policy "Users delete own accounts" on public.social_accounts for delete using (auth.uid() = user_id);

drop policy if exists "Users can view their follows" on public.follows;
create policy "Users can view their follows" on public.follows for select using (auth.uid() = follower_id or auth.uid() = following_id);
drop policy if exists "Users can follow" on public.follows;
create policy "Users can follow" on public.follows for insert with check (auth.uid() = follower_id);
drop policy if exists "Users can unfollow" on public.follows;
create policy "Users can unfollow" on public.follows for delete using (auth.uid() = follower_id);

drop policy if exists "Users submit reports" on public.reports;
create policy "Users submit reports" on public.reports for insert with check (auth.uid() = reporter_id);

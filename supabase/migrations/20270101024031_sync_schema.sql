-- The cloud copy of the game, mirroring lib/data/database/tables.dart.
--
-- Rows keep the UUID made on the phone. Every row belongs to one account.
-- Reading your own data is always allowed, writing needs an active
-- subscription. `reminder_settings` and `app_settings` stay on the device.
--
-- `updated_at` is the phone's clock and decides which edit wins.
-- `server_updated_at` is set here and is what a sync pages on. It is the
-- start of the writing transaction, so a pull must overlap the previous one.

create table public.entitlements (
  user_id uuid primary key references auth.users (id) on delete cascade,
  active_until timestamptz not null
);

create table public.heroes (
  id uuid primary key,
  user_id uuid not null unique default auth.uid()
    references auth.users (id) on delete cascade,
  name text check (char_length(name) <= 200),
  avatar_mode text not null check (char_length(avatar_mode) <= 40),
  avatar_icon text check (char_length(avatar_icon) <= 40),
  accent text not null check (char_length(accent) <= 40),
  hero_class text check (char_length(hero_class) <= 40),
  level integer not null check (level >= 1),
  exp integer not null check (exp >= 0),
  reward_points integer not null check (reward_points >= 0),
  theme text not null check (char_length(theme) <= 40),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  unique (id, user_id)
);

create table public.habits (
  id uuid primary key,
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  hero_id uuid not null,
  name text not null check (char_length(name) <= 200),
  icon text not null check (char_length(icon) <= 40),
  difficulty text not null check (char_length(difficulty) <= 40),
  frequency text not null check (char_length(frequency) <= 40),
  hue text not null check (char_length(hue) <= 40),
  streak integer not null check (streak >= 0),
  best_streak integer not null,
  total_completions integer not null check (total_completions >= 0),
  archived boolean not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  check (best_streak >= streak),
  unique (id, user_id),
  -- The owner is part of the key: foreign keys are checked without row level
  -- security, so the hero id alone would accept the hero of someone else.
  foreign key (hero_id, user_id)
    references public.heroes (id, user_id) on delete cascade
);

create table public.rewards (
  id uuid primary key,
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  hero_id uuid not null,
  name text not null check (char_length(name) <= 200),
  note text check (char_length(note) <= 500),
  tier text not null check (char_length(tier) <= 40),
  redeemed_at timestamptz,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  foreign key (hero_id, user_id)
    references public.heroes (id, user_id) on delete cascade
);

create table public.redemptions (
  id uuid primary key,
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  hero_id uuid not null,
  reward_name text not null check (char_length(reward_name) <= 200),
  -- Not a foreign key: a sync may bring the receipt before the reward.
  reward_id uuid,
  cost integer not null check (cost >= 0),
  level_at integer not null check (level_at >= 1),
  at timestamptz not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  foreign key (hero_id, user_id)
    references public.heroes (id, user_id) on delete cascade
);

create table public.completions (
  id uuid primary key,
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  habit_id uuid not null,
  at timestamptz not null,
  -- The calendar day where the habit was done: `at` alone changes day with
  -- the time zone it is read in.
  day date not null,
  exp integer not null check (exp >= 0),
  frequency text not null check (char_length(frequency) <= 40),
  updated_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  foreign key (habit_id, user_id)
    references public.habits (id, user_id) on delete cascade
);

create table public.deletions (
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  entity text not null check (char_length(entity) <= 40),
  entity_id uuid not null,
  deleted_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  primary key (user_id, entity, entity_id)
);

-- Server time ------------------------------------------------------------------

create function public.set_server_updated_at() returns trigger
  language plpgsql set search_path = '' as $$
begin
  new.server_updated_at := now();
  return new;
end;
$$;

-- The last edit wins --------------------------------------------------------

-- A phone that was offline can upload after a newer edit: its row is skipped.
create function public.keep_newer_row() returns trigger
  language plpgsql set search_path = '' as $$
begin
  if new.updated_at < old.updated_at then
    return null;
  end if;
  return new;
end;
$$;

-- A phone that has not seen a deletion must not bring the reward back.
create function public.skip_deleted_reward() returns trigger
  language plpgsql set search_path = '' as $$
begin
  if exists (
    select 1 from public.deletions
    where user_id = new.user_id and entity = 'reward' and entity_id = new.id
  ) then
    return null;
  end if;
  return new;
end;
$$;

create trigger skip_deleted before insert on public.rewards
  for each row execute function public.skip_deleted_reward();

-- Access -----------------------------------------------------------------------

create function public.has_active_entitlement() returns boolean
  language sql stable set search_path = '' as $$
  select exists (
    select 1 from public.entitlements
    where user_id = (select auth.uid()) and active_until > now()
  );
$$;

-- Nothing is granted by default: each right is listed here.
revoke all on all tables in schema public from anon, authenticated;
revoke all on function public.has_active_entitlement() from public, anon;
grant execute on function public.has_active_entitlement() to authenticated;
grant all on all tables in schema public to service_role;

-- The same for what later migrations create.
alter default privileges in schema public
  revoke all on tables from anon, authenticated;
alter default privileges in schema public
  revoke all on sequences from anon, authenticated;
alter default privileges in schema public
  revoke all on functions from anon, authenticated;

-- The subscription is written by the server only.
alter table public.entitlements enable row level security;
grant select on public.entitlements to authenticated;
create policy read_own on public.entitlements for select to authenticated
  using (user_id = (select auth.uid()));

do $$
declare
  synced text;
begin
  foreach synced in array array[
    'heroes', 'habits', 'rewards', 'redemptions', 'completions', 'deletions'
  ] loop
    execute format('alter table public.%I enable row level security', synced);
    execute format(
      'grant select, insert, update on public.%I to authenticated', synced);
    execute format(
      'create policy read_own on public.%I for select to authenticated '
      'using (user_id = (select auth.uid()))', synced);
    execute format(
      'create policy add_own on public.%I for insert to authenticated '
      'with check (user_id = (select auth.uid()) '
      'and (select public.has_active_entitlement()))', synced);
    -- The subscription is in the check, not in `using`: an expired account
    -- gets an error instead of an update that silently changes nothing.
    execute format(
      'create policy change_own on public.%I for update to authenticated '
      'using (user_id = (select auth.uid())) '
      'with check (user_id = (select auth.uid()) '
      'and (select public.has_active_entitlement()))', synced);
    execute format(
      'create index %I on public.%I (user_id, server_updated_at)',
      synced || '_sync', synced);
    execute format(
      'create trigger server_time before insert or update on public.%I '
      'for each row execute function public.set_server_updated_at()', synced);
    -- `deletions` rows are never edited: they have no `updated_at`.
    if synced <> 'deletions' then
      execute format(
        'create trigger keep_newer before update on public.%I '
        'for each row execute function public.keep_newer_row()', synced);
    end if;
  end loop;
end;
$$;

-- Rewards are the only rows the app removes for good.
grant delete on public.rewards to authenticated;
create policy remove_own on public.rewards for delete to authenticated
  using (
    user_id = (select auth.uid())
    and (select public.has_active_entitlement())
  );

-- Foreign keys used when an account or a hero is removed.
create index habits_hero on public.habits (hero_id, user_id);
create index rewards_hero on public.rewards (hero_id, user_id);
create index redemptions_hero on public.redemptions (hero_id, user_id);
create index completions_habit on public.completions (habit_id, user_id);

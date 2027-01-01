-- Who can read and write the cloud copy of the game.
begin;
create extension if not exists pgtap with schema extensions;
select plan(38);

-- Fixtures -------------------------------------------------------------------

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-00000000000a', 'paying@example.test'),
  ('00000000-0000-0000-0000-00000000000b', 'expired@example.test'),
  ('00000000-0000-0000-0000-00000000000c', 'free@example.test');

insert into public.entitlements (user_id, active_until) values
  ('00000000-0000-0000-0000-00000000000a', now() + interval '30 days'),
  ('00000000-0000-0000-0000-00000000000b', now() - interval '1 day');

-- What the expired account saved while it was paying.
insert into public.heroes
  (id, user_id, avatar_mode, accent, level, exp, reward_points, theme,
   created_at, updated_at)
values
  ('b0000000-0000-0000-0000-000000000001',
   '00000000-0000-0000-0000-00000000000b',
   'initial', 'sage', 3, 40, 10, 'dark', now(), now());
insert into public.rewards
  (id, user_id, hero_id, name, tier, created_at, updated_at)
values
  ('b0000000-0000-0000-0000-000000000002',
   '00000000-0000-0000-0000-00000000000b',
   'b0000000-0000-0000-0000-000000000001', 'Pizza', 'small', now(), now());

create function pg_temp.sign_in(who text) returns void language sql as $$
  select set_config(
    'request.jwt.claims',
    json_build_object('sub', who, 'role', 'authenticated')::text,
    true);
$$;

-- Every table is protected ----------------------------------------------------

select is(
  (select count(*)::int from pg_tables
    where schemaname = 'public' and rowsecurity),
  7, 'row level security is on for the seven tables');
select is(
  (select count(*)::int from pg_tables
    where schemaname = 'public' and not rowsecurity),
  0, 'no table is left open');

create table public.added_later (id int);
select ok(
  not has_table_privilege('anon', 'public.added_later', 'select')
  and not has_table_privilege('authenticated', 'public.added_later', 'select'),
  'a table added later is closed until a migration opens it');
drop table public.added_later;

-- A paying user ---------------------------------------------------------------

set local role authenticated;
select pg_temp.sign_in('00000000-0000-0000-0000-00000000000a');

select lives_ok($$
  insert into public.heroes
    (id, avatar_mode, accent, level, exp, reward_points, theme,
     created_at, updated_at)
  values ('a0000000-0000-0000-0000-000000000001', 'initial', 'sage', 1, 0, 0,
     'light', now(), now())
$$, 'a subscriber saves a hero, owned by them without saying so');

select lives_ok($$
  insert into public.habits
    (id, hero_id, name, icon, difficulty, frequency, hue, streak, best_streak,
     total_completions, archived, created_at, updated_at)
  values ('a0000000-0000-0000-0000-000000000002',
     'a0000000-0000-0000-0000-000000000001', 'Read', 'book', 'easy', 'daily',
     'blue', 0, 0, 0, false, now(), now())
$$, 'and a habit');

select lives_ok($$
  insert into public.completions
    (id, habit_id, at, day, exp, frequency, updated_at)
  values ('a0000000-0000-0000-0000-000000000003',
     'a0000000-0000-0000-0000-000000000002', now(), '2027-01-01', 10, 'daily',
     now())
$$, 'and a completion with the day it was done');

select lives_ok($$
  insert into public.rewards
    (id, hero_id, name, tier, created_at, updated_at)
  values ('a0000000-0000-0000-0000-000000000004',
     'a0000000-0000-0000-0000-000000000001', 'Gelato', 'small', now(), now())
$$, 'and a reward');

select lives_ok($$
  insert into public.redemptions
    (id, hero_id, reward_name, reward_id, cost, level_at, at, created_at,
     updated_at)
  values ('a0000000-0000-0000-0000-000000000005',
     'a0000000-0000-0000-0000-000000000001', 'Gelato',
     'a0000000-0000-0000-0000-000000000004', 10, 3, now(), now(), now())
$$, 'and a receipt');

select lives_ok($$
  insert into public.deletions (entity, entity_id, deleted_at)
  values ('reward', 'a0000000-0000-0000-0000-000000000009', now())
$$, 'and a deletion');

select throws_ok($$
  update public.deletions
    set entity_id = 'a0000000-0000-0000-0000-00000000000d'
$$, '42501', null, 'a recorded deletion cannot be rewritten');

select lives_ok($$
  insert into public.deletions (entity, entity_id, deleted_at)
  values ('reward', 'a0000000-0000-0000-0000-000000000009', now())
  on conflict do nothing
$$, 'but sending it again is harmless');

select results_eq(
  'select count(*)::int from public.heroes', array[1],
  'a user sees only their own hero');

select lives_ok($$
  update public.habits set name = 'Read more', server_updated_at = '2000-01-01'
$$, 'a subscriber updates a row');

select ok(
  (select server_updated_at > now() - interval '1 minute'
     from public.habits limit 1),
  'the server time cannot be chosen by the client');

update public.habits
  set name = 'Stale', updated_at = now() - interval '1 day';
select results_eq(
  'select name from public.habits', array['Read more'],
  'an edit older than the saved one is ignored');

update public.habits
  set name = 'Read daily', updated_at = now() + interval '1 minute';
select results_eq(
  'select name from public.habits', array['Read daily'],
  'a newer one wins');

insert into public.rewards (id, hero_id, name, tier, created_at, updated_at)
values ('a0000000-0000-0000-0000-000000000009',
  'a0000000-0000-0000-0000-000000000001', 'Ghost', 'small', now(), now());
select results_eq(
  'select name from public.rewards', array['Gelato'],
  'a deleted reward sent by a stale phone does not come back');

select results_eq(
  $$ delete from public.rewards returning name $$, array['Gelato'],
  'a subscriber deletes a reward, and only their own');

select throws_ok($$
  insert into public.habits
    (id, hero_id, name, icon, difficulty, frequency, hue, streak, best_streak,
     total_completions, archived, created_at, updated_at)
  values ('a0000000-0000-0000-0000-00000000000f',
     'b0000000-0000-0000-0000-000000000001', 'Sneaky', 'book', 'easy', 'daily',
     'blue', 0, 0, 0, false, now(), now())
$$, '23503', null, 'nobody can hang a habit on the hero of someone else');

select throws_ok($$
  insert into public.heroes
    (id, avatar_mode, accent, level, exp, reward_points, theme,
     created_at, updated_at)
  values ('a0000000-0000-0000-0000-00000000000e', 'initial', 'sage', 1, 0, 0,
     'light', now(), now())
$$, '23505', null, 'an account has one hero');

select throws_ok($$
  update public.heroes
    set user_id = '00000000-0000-0000-0000-00000000000c'
$$, '42501', null, 'a row cannot be given to someone else');

select throws_ok($$
  update public.entitlements set active_until = now() + interval '99 years'
$$, '42501', null, 'a user cannot extend their subscription');

select throws_ok($$
  insert into public.entitlements (user_id, active_until)
  values ('00000000-0000-0000-0000-00000000000a', now())
$$, '42501', null, 'nor create one');

select throws_ok(
  'delete from public.completions', '42501', null,
  'history is never deleted by the app');

-- An expired subscription ------------------------------------------------------

select pg_temp.sign_in('00000000-0000-0000-0000-00000000000b');

select results_eq(
  'select name from public.rewards', array['Pizza'],
  'an expired subscriber can still download their data');
select results_eq(
  'select count(*)::int from public.habits', array[0],
  'and sees nothing of other users');

select throws_ok($$
  insert into public.deletions (entity, entity_id, deleted_at)
  values ('reward', 'b0000000-0000-0000-0000-000000000002', now())
$$, '42501', null, 'but cannot upload');

select throws_ok(
  $$ update public.rewards set name = 'Cinema' $$, '42501', null,
  'nor change what is there');

select is_empty(
  'delete from public.rewards returning id', 'nor delete it');

select results_eq(
  'select count(*)::int from public.entitlements', array[1],
  'a user reads only their own subscription');

-- Never subscribed -------------------------------------------------------------

select pg_temp.sign_in('00000000-0000-0000-0000-00000000000c');

select throws_ok($$
  insert into public.heroes
    (id, avatar_mode, accent, level, exp, reward_points, theme,
     created_at, updated_at)
  values ('c0000000-0000-0000-0000-000000000001', 'initial', 'sage', 1, 0, 0,
     'light', now(), now())
$$, '42501', null, 'without a subscription nothing is saved');

select results_eq(
  'select count(*)::int from public.heroes', array[0],
  'and nothing is visible');

-- Not signed in ----------------------------------------------------------------

set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);

select throws_ok('select * from public.heroes', '42501', null,
  'a visitor cannot read heroes');
select throws_ok('select * from public.habits', '42501', null, 'nor habits');
select throws_ok('select * from public.rewards', '42501', null, 'nor rewards');
select throws_ok('select * from public.entitlements', '42501', null,
  'nor subscriptions');

-- Deleting the account ----------------------------------------------------------

reset role;
delete from auth.users where id = '00000000-0000-0000-0000-00000000000b';

select is(
  (select count(*)::int from public.heroes
    where user_id = '00000000-0000-0000-0000-00000000000b'),
  0, 'deleting an account deletes its hero');
select is(
  (select count(*)::int from public.rewards
    where user_id = '00000000-0000-0000-0000-00000000000b'),
  0, 'and its rewards');

select * from finish();
rollback;

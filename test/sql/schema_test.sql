-- Checks the rules of supabase_schema.sql. test/sql/run.sh starts a database for it.
\set ON_ERROR_STOP on
CREATE FUNCTION pg_temp.check_that(ok boolean, what text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN IF ok IS NOT TRUE THEN RAISE EXCEPTION 'FAILED: %', what; END IF; RAISE NOTICE 'ok: %', what; END $$;
CREATE FUNCTION pg_temp.login(who text) RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claim.sub', who, false) $$;

\set a '11111111-1111-1111-1111-111111111111'
\set b '22222222-2222-2222-2222-222222222222'
\set c '33333333-3333-3333-3333-333333333333'
INSERT INTO auth.users (id, raw_user_meta_data) VALUES (:'a', '{"username":"Ann"}'), (:'b', '{"username":"Ann"}'), (:'c', '{}');
SELECT pg_temp.check_that((SELECT count(*) = 3 FROM profiles WHERE id IN (:'a', :'b', :'c')), 'a new account gets a profile, the same name may be used twice');

SET ROLE authenticated;
SELECT pg_temp.login(:'a');
INSERT INTO habits (user_id, uid, title) VALUES (:'a', '00000000-0000-0000-0000-000000000001', 'Walk');
SELECT pg_temp.login(:'b');
INSERT INTO habits (user_id, uid, title) VALUES (:'b', '00000000-0000-0000-0000-000000000001', 'Read');
SELECT pg_temp.check_that((SELECT count(*) = 1 AND min(title) = 'Read' FROM habits), 'two people can use the same uid, and see only their own rows');
INSERT INTO habits (user_id, uid, title) VALUES (:'b', '00000000-0000-0000-0000-000000000001', 'Read more') ON CONFLICT (user_id, uid) DO UPDATE SET title = excluded.title;
SELECT pg_temp.check_that((SELECT title = 'Read more' FROM habits), 'an upsert changes the own row');
DO $$ BEGIN
  INSERT INTO habits (user_id, title) VALUES ('11111111-1111-1111-1111-111111111111', 'not mine');
  RAISE EXCEPTION 'FAILED: wrote a row for somebody else';
EXCEPTION WHEN insufficient_privilege THEN RAISE NOTICE 'ok: nobody can write rows for others'; END $$;
UPDATE habits SET title = 'x' WHERE user_id = :'a';
SELECT pg_temp.check_that((SELECT count(*) = 1 FROM profiles), 'the profiles of others cannot be read');

INSERT INTO focus_sessions (user_id, subject, start_time, duration_minutes, is_completed) VALUES (:'b', 'Maths', now() - interval '1 hour', 50, true), (:'b', 'Trick', now() - interval '2 hours', 99999, true);
SELECT pg_temp.check_that((SELECT count(*) = 0 FROM weekly_leaderboard()), 'nobody is on the leaderboard without a yes');
UPDATE profiles SET share_profile = true WHERE id = :'b';
SELECT pg_temp.login(:'a');
SELECT pg_temp.check_that((SELECT count(*) = 1 AND max(focus_minutes) BETWEEN 720 AND 1440 FROM weekly_leaderboard()), 'after the yes it shows, with a limit per day');
DO $$ BEGIN
  PERFORM focus_minutes('22222222-2222-2222-2222-222222222222', now() - interval '7 days');
  RAISE EXCEPTION 'FAILED: minutes of anybody can be read';
EXCEPTION WHEN insufficient_privilege THEN RAISE NOTICE 'ok: the minutes of others cannot be asked for'; END $$;

RESET ROLE; SELECT buddy_code AS code_b FROM profiles WHERE id = :'b' \gset
SELECT buddy_code AS code_a FROM profiles WHERE id = :'a' \gset
SET ROLE authenticated;
SELECT pg_temp.check_that(ask_buddy('NOPE') = 'unknown' AND ask_buddy(:'code_a') = 'unknown', 'a wrong code and the own code do nothing');
SELECT pg_temp.check_that(ask_buddy(lower(:'code_b')) = 'asked', 'a buddy can be asked');
SELECT pg_temp.check_that((SELECT state = 'asked_by_me' AND minutes_week IS NULL FROM my_buddies()), 'no numbers before the other one agrees');
SELECT pg_temp.check_that(NOT send_nudge(:'b') AND NOT accept_buddy(:'b'), 'the one who asked cannot agree alone');
SELECT pg_temp.login(:'b');
SELECT pg_temp.check_that((SELECT state = 'asked_me' FROM my_buddies()) AND accept_buddy(:'a'), 'the other one agrees');
SELECT pg_temp.check_that(send_nudge(:'a') AND NOT send_nudge(:'a'), 'one sign an hour');
SELECT pg_temp.login(:'a');
SELECT pg_temp.check_that((SELECT count(*) = 1 FROM take_nudges()), 'the sign arrives');
SELECT pg_temp.check_that((SELECT count(*) = 0 FROM take_nudges()), 'and arrives once');
SELECT pg_temp.check_that((SELECT minutes_week > 0 AND state = 'buddy' FROM my_buddies()), 'buddies see minutes');

INSERT INTO active_study_sessions (user_id, room_name, ends_at) VALUES (:'a', 'Room', now() + interval '25 minutes') ON CONFLICT (user_id) DO UPDATE SET ends_at = excluded.ends_at;
INSERT INTO active_study_sessions (user_id, room_name, ends_at) VALUES (:'a', 'Room', now() + interval '45 minutes') ON CONFLICT (user_id) DO UPDATE SET ends_at = excluded.ends_at;
SELECT pg_temp.login(:'c');
SELECT pg_temp.check_that((SELECT username = 'Guardian' AND NOT is_me FROM study_room('Room')), 'a room hides the names of private people');
SELECT pg_temp.check_that((SELECT people = 1 FROM room_counts()), 'rooms are counted');
SELECT pg_temp.check_that((SELECT count(*) = 0 FROM my_buddies()), 'strangers see no buddies');
SELECT pg_temp.login(:'a');
SELECT delete_my_account();
RESET ROLE;
SELECT pg_temp.check_that((SELECT count(*) = 0 FROM habits WHERE user_id = :'a') AND (SELECT count(*) = 2 FROM auth.users WHERE id IN (:'a', :'b', :'c')), 'deleting an account deletes its rows and no others');

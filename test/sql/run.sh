#!/usr/bin/env bash
# Runs the schema on an empty database, on one with the old schema and data, and then the checks.
# Needs Docker. Usage: test/sql/run.sh [old_schema.sql]
set -euo pipefail
cd "$(dirname "$0")/../.."
name=mindprotection-sql-$$
docker run -d --rm --name "$name" -e POSTGRES_PASSWORD=test postgres:16-alpine >/dev/null
trap 'docker stop "$name" >/dev/null' EXIT
until docker exec "$name" pg_isready -U postgres -h 127.0.0.1 -q; do sleep 0.5; done
run() { docker exec -i "$name" psql -q -U postgres -d "$1" -v ON_ERROR_STOP=1 -o /dev/null; }
prepare() {
  echo "CREATE DATABASE $1" | run postgres
  run "$1" <<'SQL'
CREATE SCHEMA auth;
CREATE TABLE auth.users (id uuid PRIMARY KEY, raw_user_meta_data jsonb);
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$ SELECT nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
DO $$ BEGIN CREATE ROLE anon; CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
GRANT USAGE ON SCHEMA auth, public TO anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON FUNCTIONS TO anon, authenticated;
SQL
}
prepare fresh; run fresh < supabase_schema.sql; run fresh < supabase_schema.sql; run fresh < test/sql/schema_test.sql
echo "== new database: passed"
if [ $# -gt 0 ]; then
  prepare old; run old < "$1"
  run old <<'SQL'
INSERT INTO auth.users VALUES ('99999999-9999-9999-9999-999999999999', '{}');
INSERT INTO profiles (id, username, streak_days) VALUES ('99999999-9999-9999-9999-999999999999', 'Cyber Guardian', 40);
INSERT INTO habits (id, user_id, title) SELECT n, '99999999-9999-9999-9999-999999999999', 'Habit ' || n FROM generate_series(1, 5) n;
SQL
  run old < supabase_schema.sql; run old < test/sql/schema_test.sql
  docker exec "$name" psql -U postgres -d old -tAc "SELECT 'old rows kept: ' || count(*) FROM habits WHERE user_id = '99999999-9999-9999-9999-999999999999'"
  echo "== database of an older version: passed"
fi

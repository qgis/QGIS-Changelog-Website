#!/usr/bin/env bash
# Runs the Django test suite against a PostGIS cluster in the build sandbox.
# shellcheck disable=SC2154  # app and out come from the derivation.
set -euo pipefail

export HOME="${TMPDIR}/home"
export PYTHONDONTWRITEBYTECODE=1
export PGDATA="${TMPDIR}/pgdata"
export PGHOST="${TMPDIR}/pgsocket"
export PGUSER="qgis_changelog"
export PGDATABASE="qgis_changelog"
mkdir -p "${HOME}" "${PGHOST}"

echo "== Starting PostgreSQL =="
initdb --username="${PGUSER}" --auth=trust --encoding=UTF8 --locale=C \
    --pgdata="${PGDATA}" >/dev/null

cat >>"${PGDATA}/postgresql.conf" <<CONF

listen_addresses = ''
unix_socket_directories = '${PGHOST}'
fsync = off
CONF

pg_ctl start --pgdata="${PGDATA}" --log="${TMPDIR}/postgres.log" --wait >/dev/null
trap 'pg_ctl stop --pgdata="${PGDATA}" --mode=immediate >/dev/null 2>&1 || true' EXIT

# Into template1, so the database the test runner creates inherits it.
psql --dbname=template1 --quiet --command="CREATE EXTENSION IF NOT EXISTS postgis;"
createdb "${PGDATABASE}"

export DB_NAME="${PGDATABASE}"
export DB_USER="${PGUSER}"
export DB_HOST="${PGHOST}"
export DB_PORT="5432"
export DB_PASSWORD=""
export DEBUG="False"
export STRIPE_LIVE_MODE="False"
export DJANGO_SETTINGS_MODULE="core.settings.prod_docker"

export MEDIA_ROOT="${TMPDIR}/media"
export STATIC_ROOT="${TMPDIR}/static"
mkdir -p "${MEDIA_ROOT}" "${STATIC_ROOT}"

# Django discovers tests from the working directory, and the settings write
# settings_local.py next to themselves, so the suite runs from a writable copy.
cp -r "${app}/share/qgis-changelog/django_project" "${TMPDIR}/django_project"
chmod -R u+w "${TMPDIR}/django_project"
cd "${TMPDIR}/django_project"
export PYTHONPATH="${PWD}"

# Only the project's apps. The dj-stripe fork ships models ahead of its own
# migrations, and that belongs in the fork.
echo "== makemigrations --check =="
python manage.py makemigrations --check --dry-run base changes

echo "== migrate =="
python manage.py migrate --noinput

# The manifest storage needs collected files to render templates, as in the
# old Docker CI run.
echo "== collectstatic =="
python manage.py collectstatic --noinput --verbosity 0

echo "== test =="
python manage.py test --noinput

touch "${out}"

#!/usr/bin/env bash
# The part of the development environment that depends on the checkout. The
# shell hook and `dev` both read it, so it never exits or sets -e.

PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
export PROJECT_ROOT

export DJANGO_DIR="${PROJECT_ROOT}/django_project"
export MANAGE="${DJANGO_DIR}/manage.py"
export PYTHONPATH="${DJANGO_DIR}"

# libpq reads a path as a socket directory.
export PGDATA="${PROJECT_ROOT}/.state/pgdata"
export PGHOST="${PROJECT_ROOT}/.state/run"
export DB_HOST="${PGHOST}"

export MEDIA_ROOT="${PROJECT_ROOT}/.state/media"
export STATIC_ROOT="${PROJECT_ROOT}/.state/static"

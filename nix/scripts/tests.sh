#!/usr/bin/env bash
# Run the Django test suite, or the test labels passed as arguments. Django
# discovers tests from the working directory, so run from django_project.
set -euo pipefail

cd "${DJANGO_DIR}"

exec python "${MANAGE}" test "$@"

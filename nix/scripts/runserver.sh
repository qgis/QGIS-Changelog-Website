#!/usr/bin/env bash
# The Django development server. It binds to localhost unless
# QGISCHANGELOG_RUNSERVER_ADDR says otherwise.
set -euo pipefail

exec python "${MANAGE}" runserver "${QGISCHANGELOG_RUNSERVER_ADDR:-127.0.0.1:8000}"

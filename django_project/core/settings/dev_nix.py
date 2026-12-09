"""Settings for the Nix development shell.

prod_docker.py already reads the database connection and the paths from the
environment, which the dev shell exports. This module switches on debugging,
owns the database role and tells db-restore where to look, then lets
settings_local.py win.
"""

import getpass
import os

from .prod_docker import *  # noqa: F401,F403
from .prod_docker import DATABASES, SITE_ROOT
from .utils import apply_local_settings_override

DEBUG = True

EMAIL_BACKEND = "django.core.mail.backends.console.EmailBackend"

STRIPE_LIVE_MODE = False

# initdb makes whoever created the cluster its only role, so connect as them.
DATABASES["default"]["USER"] = os.environ.get("DB_USER") or getpass.getuser()

# Where db-restore looks for latest.dmp. The Docker backups land in the same
# folder. Point it at a copy of the live backups in settings_local.py.
QGISCHANGELOG_BACKUP_DIR = os.path.join(os.path.dirname(SITE_ROOT), "deployment", "backups")

# Applied again so settings_local.py keeps the last word over the lines above.
apply_local_settings_override(globals())

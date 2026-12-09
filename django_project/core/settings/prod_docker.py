
"""Configuration for production server."""
# noinspection PyUnresolvedReferences
from .prod import *  # noqa
from .utils import apply_local_settings_override
import ast
import os

DEBUG = os.environ.get("DEBUG", "False").strip().lower() in ("1", "true", "yes")

# Public hostnames, comma separated. Unset, the Docker stack answers any host.
_domains = os.environ.get("DOMAIN_NAME", "")
_hosts = [host.strip() for host in _domains.split(",") if host.strip()]
ALLOWED_HOSTS = _hosts or ["*"]
CSRF_TRUSTED_ORIGINS = [f"https://{host}" for host in _hosts] or ["https://*.qgis.org"]
VALID_DOMAIN = VALID_DOMAIN or _hosts

ADMINS = (
    # ('Dimas Ciputra', 'dimas@kartoza.com'),
)


def _db(name: str, legacy: str, default: str) -> str:
    """Read a database setting, preferring the name the Nix infrastructure passes.

    docker-compose still passes the DATABASE_* names, so they work as a fallback.
    """
    return os.environ.get(name) or os.environ.get(legacy) or default


# The defaults reach a local PostgreSQL over its unix socket.
DATABASES = {
    "default": {
        "ENGINE": "django.contrib.gis.db.backends.postgis",
        "NAME": _db("DB_NAME", "DATABASE_NAME", "qgis_changelog"),
        "USER": _db("DB_USER", "DATABASE_USERNAME", "qgis_changelog"),
        "PASSWORD": _db("DB_PASSWORD", "DATABASE_PASSWORD", ""),
        "HOST": _db("DB_HOST", "DATABASE_HOST", "/var/run/postgresql"),
        "PORT": _db("DB_PORT", "DATABASE_PORT", "5432"),
        "TEST": {
            "NAME": "unittests",
        },
    }
}


# LocMemCache keeps thumbnail KV lookups in memory per worker so sorl does not
# hit the thumbnail_kvstore DB table on every request in production.
CACHES = {
    'default': {
        'BACKEND': 'django.core.cache.backends.locmem.LocMemCache',
        'LOCATION': 'default',
    },
}

EMAIL_BACKEND = os.environ.get(
    'EMAIL_BACKEND', 'django.core.mail.backends.smtp.EmailBackend')
EMAIL_HOST = os.environ.get(
    'EMAIL_HOST', 'smtp.resend.com')
EMAIL_HOST_USER = os.environ.get(
    'EMAIL_HOST_USER', 'automation@qgis.org')
EMAIL_HOST_PASSWORD = os.environ.get(
    'EMAIL_HOST_PASSWORD', 'your_resend_api_key')
EMAIL_PORT = os.environ.get(
    'EMAIL_PORT', '587')
EMAIL_SUBJECT_PREFIX = os.environ.get(
    'EMAIL_SUBJECT_PREFIX', '[QGIS Changelog]')
EMAIL_USE_TLS = ast.literal_eval(os.environ.get(
    'EMAIL_USE_TLS', 'True'))
EMAIL_USE_SSL = ast.literal_eval(os.environ.get(
    'EMAIL_USE_SSL', 'False'))

apply_local_settings_override(globals())

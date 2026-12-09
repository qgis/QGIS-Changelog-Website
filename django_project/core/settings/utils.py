# coding=utf-8

"""Helpers for settings."""
import importlib.util
import os
from pathlib import Path

# Absolute filesystem path to the Django project directory:
DJANGO_ROOT = os.path.dirname(
    os.path.dirname(
        os.path.dirname(os.path.abspath(__file__))
    ))

# A bare name resolves next to this module. An absolute path is used as is.
DJANGO_LOCAL_SETTINGS = os.environ.get("DJANGO_LOCAL_SETTINGS", "settings_local.py")
LOCAL_SETTINGS_PATH = Path(__file__).parent / DJANGO_LOCAL_SETTINGS


def absolute_path(*args):
    """Get an absolute path for a file that is relative to the django root.

    :param args: List of path elements.
    :type args: list

    :returns: An absolute path.
    :rtype: str
    """
    return os.path.join(DJANGO_ROOT, *args)


def ensure_local_settings_file() -> None:
    """Create the local settings file with a random SECRET_KEY if it is missing."""
    if not LOCAL_SETTINGS_PATH.exists():
        from django.utils.crypto import get_random_string

        secret_key = get_random_string(
            50, "abcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*(-_=+)"
        )
        LOCAL_SETTINGS_PATH.write_text(f"SECRET_KEY = {secret_key!r}\n")


def apply_local_settings_override(namespace: dict[str, object]) -> None:
    """Copy every upper-case name from the local settings file into namespace.

    The file holds every secret. base.py applies it before Sentry starts, and
    each settings module a stack runs applies it again at its end, so the file
    keeps the last word. It must end in ``.py``, because the loader is picked
    by extension.
    """
    spec = importlib.util.spec_from_file_location("settings_local", LOCAL_SETTINGS_PATH)
    override = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(override)
    for setting in dir(override):
        if setting.isupper():
            namespace[setting] = getattr(override, setting)


ensure_local_settings_file()

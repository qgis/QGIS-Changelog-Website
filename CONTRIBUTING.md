# ✨ Contributing to QGIS-Changelog-Website

Thank you for your interest in contributing to the QGIS Changelog Website! We welcome all types of contributions, including bug reports, feature suggestions, code improvements, and documentation updates. Please review the guidelines below to help ensure a smooth and effective contribution process.

![-----------------------------------------------------](./img/green-gradient.png)

## 🧑💻 Development Setup

To get started with development, you can run the application in debug mode using Docker Compose. Several helpful Docker Compose commands are already defined in the `deployment/Makefile`.

## 🏃 Prerequisites

This project requires [Docker](https://www.docker.com/) and [Docker Compose](https://docs.docker.com/compose/) for both development and production environments. Please make sure both are installed on your system before proceeding. If you use Nix, you can develop without Docker instead. See the [Nix section](#️-nix) below.

![Docker logo](https://www.docker.com/wp-content/uploads/2022/03/Moby-logo.png)

Verify your installation with:
```bash
docker --version
docker-compose --version
```

![-----------------------------------------------------](./img/green-gradient.png)

## 🛒 Cloning the Repository

- Clone the repository:
  ```sh
  git clone https://github.com/qgis/QGIS-Changelog-Website.git
  ```
- Check your current directory:
  ```sh
  pwd
  ```
- The repository path should be `<your current directory>/QGIS-Changelog-Website`
- Navigate to the project directory:
  ```sh
  cd QGIS-Changelog-Website/
  ```

![-----------------------------------------------------](./img/green-gradient.png)

## Pre-commit Hooks

This repository uses [pre-commit](https://pre-commit.com/) to automate code quality checks before each commit. To set it up:

1. Install pre-commit (if not already installed):
    ```sh
    pip install pre-commit
    ```

2. Install the hooks defined in `.pre-commit-config.yaml`:
    ```sh
    pre-commit install
    ```

Now, the configured checks (such as linting and formatting) will run automatically when you commit changes.

![-----------------------------------------------------](./img/green-gradient.png)

### ❄️ Nix

This section is for contributors who use Nix. It shows you how to run the whole site, database included, without Docker. You need Nix with flakes enabled.

1. Enter the development shell from the repository root:
   ```sh
   nix develop
   ```
   If you use direnv, run `direnv allow` once instead. The shell then loads each time you enter the folder.
2. Start PostgreSQL, the webpack watcher and the development server:
   ```sh
   dev
   ```
   From outside the shell, `nix run .#dev` does the same thing.
3. The first time, open a second terminal in the shell and load the starter data:
   ```sh
   db-reset
   ```
4. Open [http://localhost:8000](http://localhost:8000). The starter data includes the `qgisadmin` / `qgisadmin` account.

The shell gives you these commands. Run `dev-help` to see them again.

| Command | What it does |
|---|---|
| `dev` | Starts the database, webpack and the site on port 8000 |
| `manage <command>` | Runs a Django management command |
| `tests [labels]` | Runs the Django test suite |
| `db-reset` | Drops and recreates the database, migrates and loads `changes/fixtures/initial_data.json` |
| `db-restore [dump]` | Restores the database from a `pg_dump` archive |
| `runserver` | Runs only the development server |
| `webpack-watch` | Runs only the webpack watcher |

#### Where your local data lives

Everything the stack writes goes into `.state/` at the repository root. That covers the PostgreSQL cluster, its socket, uploads and collected static files. The folder is git-ignored. To start from scratch, stop `dev` and delete `.state/`.

The shell loads `core.settings.dev_nix`. It switches on `DEBUG`, prints emails to the console and keeps Stripe in test mode. Your `settings_local.py` still has the last word, as it does under Docker.

To work with a copy of live data, add these lines to `django_project/core/settings/settings_local.py`:

```python
MEDIA_ROOT = '/home/you/qgis-changelog/media'
QGISCHANGELOG_BACKUP_DIR = '/home/you/qgis-changelog/backups'
```

Then run `db-restore`. It reads `latest.dmp` from `QGISCHANGELOG_BACKUP_DIR`. Without that setting, it looks in `deployment/backups`, where `make dbbackup` writes.

#### Docker or Nix?

Each development make target has a Nix equivalent.

| Docker, from `deployment/` | Nix shell |
|---|---|
| `make build-devweb` and `make devweb` | `nix develop` |
| `make devweb-runserver` | `dev` |
| `make shell c=devweb`, then `python manage.py <command>` | `manage <command>` |
| `make migrate` | `manage migrate` |
| `make coverage` | `tests` |
| `make dbrestore` | `db-restore` |
| `make dbshell` | `psql` |

The production targets, such as `make web`, `make dbbackup` and `make mediasync`, have no Nix equivalent here. The QGIS infrastructure deploys the Nix package instead.

#### Checks

`nix flake check` runs everything CI runs on the flake:

- It builds the package and runs `manage check` against it.
- It runs `makemigrations --check`, `migrate`, `collectstatic` and the test suite against PostGIS in the build sandbox.
- On Linux, it boots the site in a NixOS virtual machine and loads the login page.

`nix fmt` formats the Nix files and the shell scripts. Python stays with flake8 in CI and black and isort in pre-commit.

#### Deployment

`nix build` produces the package. It installs two programs.

| Program | What it runs |
|---|---|
| `qgis-changelog-manage` | `manage.py`, with `core.settings.prod_docker` as the default settings module |
| `qgis-changelog-uwsgi` | uWSGI with the application's Python environment |

The package also publishes `manageProgram`, `uwsgiProgram`, `wsgiModule`, `settingsModule`, `uwsgiIni` and `staticAssets` as attributes, so a host configuration reads them rather than repeating them. The Nix store is read-only, so point `DJANGO_LOCAL_SETTINGS` at an absolute path the service can write.

#### Known gaps

- Two packages come from nixpkgs at a different version than Docker installs. Pillow is 12.2, where `REQUIREMENTS.txt` asks for 13.0. Unidecode is 1.4, where Docker holds it at 0.4, because nixpkgs patches awesome-slugify to accept it.
- The Nix environment leaves out pinax-templates, because no installed app loads it.
- The dj-stripe fork's models are ahead of its own migrations, so `makemigrations` always wants to add one to djstripe. The flake check only looks at `base` and `changes` until the fork ships that migration.
- The flake check runs the tests with `core.settings.prod_docker`. The old Docker job used `core.settings.test_docker`.

![-----------------------------------------------------](./img/green-gradient.png)

### ⚡️ Quick Start

- Generate your `.env` file from the example and update it with your email configuration:
  ```sh
  cd deployment
  cp .env.example .env
  nano .env  # Edit as needed
  ```

- Build and start the application:
  ```sh
  make build
  make devweb
  ```

- Run migrations and load initial data:
  ```sh
  make shell c=devweb
  python manage.py migrate
  python manage.py loaddata changes/fixtures/initial_data.json
  # Exit the shell with Ctrl+D
  ```

- Start the development server:
  ```sh
  make devweb-runserver
  ```

Open your browser and visit [http://localhost:62202](http://localhost:62202). The default super admin credentials are `qgisadmin` / `qgisadmin`.

![-----------------------------------------------------](./img/green-gradient.png)

### Where each setting comes from

This section is for anyone who deploys the site. It lists the environment variables the settings read. If you leave them unset, the Docker stack keeps working exactly as it does today.

The database, host and `DEBUG` variables apply to `core.settings.prod_docker`, which is the module the production stack loads. The others apply to every settings module.

| Variable | Default | What it does |
|---|---|---|
| `DEBUG` | `False` | Accepts `true`, `1` or `yes` in any case. Keep it off on any public server. |
| `DOMAIN_NAME` | unset | Public hostnames, comma separated. It fills `ALLOWED_HOSTS` and `CSRF_TRUSTED_ORIGINS`, and `VALID_DOMAIN` when that list is empty. Unset, the site answers any host and trusts `https://*.qgis.org`. |
| `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT` | `qgis_changelog`, `qgis_changelog`, empty, `/var/run/postgresql`, `5432` | The database connection. The `DATABASE_*` names in `deployment/.env` still work. |
| `MEDIA_ROOT` | `/home/web/media` | Where uploads are kept. |
| `STATIC_ROOT` | `/home/web/static` | Where `collectstatic` writes. |
| `GDAL_LIBRARY_PATH`, `GEOS_LIBRARY_PATH` | unset | Explicit library paths. Leave them unset unless Django cannot find the libraries. |
| `DJANGO_LOCAL_SETTINGS` | `settings_local.py` | The file that holds every secret. A bare name sits next to the settings modules. An absolute path points at a file your deployment provides. |

Every secret the site uses goes in `settings_local.py`. That covers `SECRET_KEY`, the email password, the Stripe keys, the GitHub token and the Sentry DSN. `django_project/core/settings/settings_local.py.templ` lists each one, so copy the lines you need from it. The file is git-ignored, and its name must end in `.py`.

If the file does not exist when the site starts, we create it with a random `SECRET_KEY`. Its folder must be writable on that first start.

The settings apply the file last under `core.settings.prod_docker` and `core.settings.dev_docker`, so its values win over the environment. To make a key for a new deployment, run:

```sh
openssl rand -base64 48
```

The site no longer reads `secret.py`. If you still have one from an older checkout, copy its `SECRET_KEY` and `GIT_TOKEN` into `settings_local.py`.

![-----------------------------------------------------](./img/green-gradient.png)

### More Information

For detailed instructions, please refer to the [README-dev](./README-dev.md) and [README-docker](./README-docker.md) files. These documents provide comprehensive information about both development and production environments, similar to the original [Projecta](https://github.com/kartoza/projecta.git) application.

![-----------------------------------------------------](./img/green-gradient.png)
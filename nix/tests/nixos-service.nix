# Runs the closure under a real systemd. nginx and ACME stay out on purpose,
# because the infrastructure's qgis.djangoApp module owns them.
{ postgresql, qgis-changelog }:

let
  database = "qgis_changelog";
  stateDir = "/var/lib/qgis-changelog";

  serviceEnvironment = {
    DEBUG = "False";
    DOMAIN_NAME = "127.0.0.1";
    DB_NAME = database;
    DB_USER = database;
    DB_HOST = "/run/postgresql";
    MEDIA_ROOT = "${stateDir}/media";
    STATIC_ROOT = "${stateDir}/static";
    STRIPE_LIVE_MODE = "False";
    # Absent at first, so the site creates it. On a host it carries the secrets.
    DJANGO_LOCAL_SETTINGS = "${stateDir}/settings_local.py";
  };
in
{
  name = "qgis-changelog-service";

  nodes.machine =
    { pkgs, ... }:
    {
      # PostgreSQL and uWSGI together need more than the default.
      virtualisation.memorySize = 2048;

      services.postgresql = {
        enable = true;
        package = postgresql;
        initialScript = pkgs.writeText "postgis.sql" ''
          \c template1
          CREATE EXTENSION postgis;
        '';
        ensureDatabases = [ database ];
        ensureUsers = [
          {
            name = database;
            ensureDBOwnership = true;
          }
        ];
      };

      users.users.${database} = {
        isSystemUser = true;
        group = database;
      };
      users.groups.${database} = { };

      systemd.services.qgis-changelog-migrate = {
        description = "QGIS Changelog database migration";
        wantedBy = [ "multi-user.target" ];
        requires = [ "postgresql.target" ];
        after = [ "postgresql.target" ];
        environment = serviceEnvironment;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = database;
          StateDirectory = "qgis-changelog";
        };
        script = ''
          ${qgis-changelog}/bin/${qgis-changelog.manageProgram} migrate --noinput
          ${qgis-changelog}/bin/${qgis-changelog.manageProgram} collectstatic --noinput
        '';
      };

      systemd.services.qgis-changelog = {
        description = "QGIS Changelog";
        wantedBy = [ "multi-user.target" ];
        requires = [ "qgis-changelog-migrate.service" ];
        after = [ "qgis-changelog-migrate.service" ];
        environment = serviceEnvironment;
        serviceConfig = {
          User = database;
          StateDirectory = "qgis-changelog";
          # Two workers, not the four the shipped ini asks for.
          ExecStart = ''
            ${qgis-changelog}/bin/${qgis-changelog.uwsgiProgram} \
              --ini ${qgis-changelog.uwsgiIni} \
              --http-socket 127.0.0.1:8000 \
              --need-app \
              --workers 2 \
              --cheaper 0
          '';
        };
      };
    };

  # The login page needs no data, and it renders the webpack bundles and the
  # collected static files, so it proves the whole package works together.
  testScript = ''
    machine.wait_for_unit("qgis-changelog-migrate.service")
    machine.wait_for_unit("qgis-changelog.service")
    machine.wait_for_open_port(8000)

    page = machine.succeed("curl --fail --silent http://127.0.0.1:8000/en/accounts/login/")
    assert "csrfmiddlewaretoken" in page, "the login form did not render"
  '';
}

# The deployable application: a manage.py wrapper and a uWSGI entry point.
{
  lib,
  stdenv,
  makeWrapper,
  uwsgi,
  geoEnv,
  python,
  pythonEnv,
  staticAssets,
}:

let
  geoEnvFlags = lib.concatStringsSep " " (lib.mapAttrsToList (n: v: "--set ${n} ${v}") geoEnv);

  settingsModule = "core.settings.prod_docker";

  # uWSGI embeds its own interpreter, so the application's dependencies go on
  # PYTHONPATH in the wrapper below rather than into this build.
  uwsgiWithPython = uwsgi.override {
    plugins = [ "python3" ];
    python3 = python;
  };

  # Local state that a path: evaluation would otherwise copy into the
  # world-readable store. settings_local.py and secret.py can hold secrets.
  localState = lib.fileset.unions (
    map lib.fileset.maybeMissing [
      ../django_project/base/static/bundles
      ../django_project/core/settings/secret.py
      ../django_project/core/settings/settings_local.py
      ../django_project/media
      ../django_project/node_modules
      ../django_project/static
      ../django_project/webpack-stats.json
    ]
  );
in
stdenv.mkDerivation {
  pname = "qgis-changelog";
  version = lib.fileContents ../django_project/.version;

  # Only the Django project. Dependencies come from pythonEnv, the bundles from
  # staticAssets, and uploads from the deployment's state.
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.difference ../django_project localState;
  };

  nativeBuildInputs = [ makeWrapper ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    appdir=$out/share/qgis-changelog/django_project
    mkdir -p "$(dirname "$appdir")"
    cp -r django_project "$appdir"

    # base.py reads the stats file from the project root, and the bundles sit
    # in the base app's static folder, where collectstatic finds them.
    mkdir -p "$appdir/base/static/bundles"
    cp -r ${staticAssets}/bundles/. "$appdir/base/static/bundles/"
    cp ${staticAssets}/webpack-stats.json "$appdir/webpack-stats.json"

    mkdir -p $out/bin

    makeWrapper ${pythonEnv}/bin/python $out/bin/qgis-changelog-manage \
      --add-flags "$appdir/manage.py" \
      --prefix PYTHONPATH : "$appdir" \
      --set-default DJANGO_SETTINGS_MODULE ${settingsModule} \
      ${geoEnvFlags}

    makeWrapper ${uwsgiWithPython}/bin/uwsgi $out/bin/qgis-changelog-uwsgi \
      --prefix PYTHONPATH : "$appdir" \
      --prefix PYTHONPATH : "${pythonEnv}/${python.sitePackages}" \
      --set-default DJANGO_SETTINGS_MODULE ${settingsModule} \
      ${geoEnvFlags} \
      --chdir "$appdir"

    runHook postInstall
  '';

  # Catches import errors at build time rather than on the deployment host.
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    export HOME=$TMPDIR
    export MEDIA_ROOT=$TMPDIR/media
    export STATIC_ROOT=$TMPDIR/static
    # The store is read-only, so the generated settings file goes elsewhere.
    export DJANGO_LOCAL_SETTINGS=$TMPDIR/settings_local.py
    mkdir -p "$MEDIA_ROOT" "$STATIC_ROOT"

    $out/bin/qgis-changelog-manage check
    $out/bin/qgis-changelog-uwsgi --version >/dev/null

    runHook postInstallCheck
  '';

  # Facts a deployment would otherwise hardcode. Reading them off the
  # derivation stops several host configurations drifting apart.
  passthru = {
    manageProgram = "qgis-changelog-manage";
    uwsgiProgram = "qgis-changelog-uwsgi";

    wsgiModule = "core.wsgi";
    inherit settingsModule;

    uwsgiIni = ./uwsgi.ini;

    # Build on its own with: nix build .#qgis-changelog.staticAssets
    inherit staticAssets;
  };

  meta = {
    description = "QGIS Changelog, the Django application behind changelog.qgis.org";
    homepage = "https://github.com/qgis/QGIS-Changelog-Website";
    mainProgram = "qgis-changelog-uwsgi";
  };
}

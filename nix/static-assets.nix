# Webpack bundles, built from the committed django_project/package-lock.json.
{
  lib,
  buildNpmPackage,
  nodejs,
}:

buildNpmPackage {
  pname = "qgis-changelog-static";
  version = lib.fileContents ../django_project/.version;

  # buildNpmPackage would otherwise default to pkgs.nodejs. Use the same Node
  # as the devShell.
  inherit nodejs;

  # The entry point and the SCSS live in the base app's static folder.
  src = lib.fileset.toSource {
    root = ../django_project;
    fileset = lib.fileset.unions [
      ../django_project/package.json
      ../django_project/package-lock.json
      ../django_project/webpack.config.js
      (lib.fileset.difference ../django_project/base/static (
        lib.fileset.maybeMissing ../django_project/base/static/bundles
      ))
    ];
  };

  # Update with: nix run nixpkgs#prefetch-npm-deps -- django_project/package-lock.json
  npmDepsHash = "sha256-/HBK7/WFimEjrzhQ0KRpKbRCnedtq2CXgOqI1zTyjv0=";

  # "npm run build" is webpack --mode production.
  npmBuildScript = "build";

  # A build-only asset pipeline, not an installable npm package.
  dontNpmInstall = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bundles
    cp -r base/static/bundles/. $out/bundles/
    cp webpack-stats.json $out/webpack-stats.json

    runHook postInstall
  '';

  meta = {
    description = "Compiled webpack bundles for the QGIS Changelog website";
  };
}

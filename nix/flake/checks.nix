{
  perSystem =
    {
      geoEnv,
      lib,
      pkgs,
      postgresql,
      pythonEnv,
      self',
      ...
    }:

    let
      qgis-changelog = self'.packages.qgis-changelog;
    in

    {
      checks = {
        django-tests = pkgs.runCommand "django-tests" (
          geoEnv
          // {
            nativeBuildInputs = [
              postgresql
              pythonEnv
            ];

            app = qgis-changelog;
          }
        ) (builtins.readFile ../tests/django-tests.sh);
      }
      # A virtual machine needs KVM, so this one cannot run on darwin.
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        nixos-service = pkgs.testers.runNixOSTest (
          import ../tests/nixos-service.nix { inherit postgresql qgis-changelog; }
        );
      };
    };
}

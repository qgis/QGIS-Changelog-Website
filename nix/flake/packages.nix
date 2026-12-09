{
  perSystem =
    {
      geoEnv,
      nodejs,
      pkgs,
      python,
      pythonEnv,
      ...
    }:

    let
      staticAssets = pkgs.callPackage ../static-assets.nix { inherit nodejs; };

      qgis-changelog = pkgs.callPackage ../package.nix {
        inherit
          geoEnv
          python
          pythonEnv
          staticAssets
          ;
      };
    in

    {
      packages = {
        inherit qgis-changelog;
        default = qgis-changelog;
      };
    };
}

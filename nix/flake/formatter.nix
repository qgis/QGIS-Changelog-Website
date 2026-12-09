# `nix fmt`. Python stays with flake8 in CI and black and isort in pre-commit.
{
  perSystem = {
    treefmt = {
      projectRootFile = "flake.nix";

      programs = {
        nixfmt.enable = true;
        shfmt.enable = true;
        shfmt.indent_size = 4;
      };

      # Pre-existing scripts that predate any formatter here.
      settings.global.excludes = [
        "deployment/*.sh"
        "deployment/docker/build.sh"
        "deployment/production/build.sh"
        "deployment/scripts/*.sh"
        "deployment/sites-enabled/docker-entrypoint.sh"
        "django_project/touch_wsgi.sh"
        "list-vscode-extensions.sh"
        "vscode.sh"
      ];
    };
  };
}

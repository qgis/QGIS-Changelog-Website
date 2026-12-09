# Keep the package list in sync with deployment/docker/REQUIREMENTS.txt.
# pinax-templates is left out, because no installed app loads it.
{
  callPackage,
  python,
}:

let
  extraPackages = callPackage ./python-packages.nix { inherit python; };
in
python.withPackages (
  ps:
  [
    # Framework
    ps.django

    # Database
    ps.psycopg2

    # Authentication, local and social
    ps.django-allauth

    # REST API
    ps.djangorestframework

    # Forms, admin and editing
    ps.django-countries
    ps.django-crispy-forms
    ps.django-reversion
    ps.django-rosetta
    ps.django-simple-history
    ps.django-tinymce

    # Images, PDF and document conversion
    ps.pillow
    ps.pypandoc
    ps.reportlab
    ps.xhtml2pdf

    # Text, slugs, markup and HTTP
    ps.awesome-slugify
    ps.beautifulsoup4
    ps.markdown
    ps.requests
    ps.unidecode

    # Static assets
    ps.django-webpack-loader

    # Error reports
    ps.raven
    ps.sentry-sdk

    # The dj-stripe and pinax-notifications forks import pkg_resources.
    ps.setuptools

    # Test helpers, from deployment/docker/REQUIREMENTS-dev.txt
    ps.coverage
    ps.factory-boy

    # Built in python-packages.nix, because nixpkgs lacks them or ships another line
    extraPackages.crispy-bulma
    extraPackages.dj-stripe
    extraPackages.django-braces
    extraPackages.django-colorfield
    extraPackages.django-embed-video
    extraPackages.django-grappelli
    extraPackages.django-hashedfilenamestorage
    extraPackages.django-pipeline
    extraPackages.django-preferences
    extraPackages.django-pure-pagination
    extraPackages.pinax-notifications
    extraPackages.sorl-thumbnail
    extraPackages.stripe
  ]
  # The [socialaccount] extra in REQUIREMENTS.txt.
  ++ ps.django-allauth.optional-dependencies.socialaccount
)

# Packages nixpkgs does not carry at the version this project needs.
# Keep the versions in step with deployment/docker/REQUIREMENTS.txt.
{
  fetchFromGitHub,
  lib,
  python,
}:

let
  ps = python.pkgs;

  # Pure Python wheels from PyPI need no build step.
  mkWheel =
    {
      pname,
      version,
      wheelName,
      tag,
      dist ? tag,
      hash,
      dependencies ? [ ],
      description,
      homepage,
      license,
    }:
    ps.buildPythonPackage {
      inherit pname version dependencies;
      format = "wheel";

      src = ps.fetchPypi {
        pname = wheelName;
        inherit version hash;
        format = "wheel";
        inherit dist;
        python = tag;
      };

      doCheck = false;

      meta = { inherit description homepage license; };
    };

  # Old setup.py projects build from an sdist or a git commit.
  mkSetuptools =
    {
      pname,
      version,
      src,
      dependencies ? [ ],
      description,
      homepage,
      license,
    }:
    ps.buildPythonPackage {
      inherit
        pname
        version
        src
        dependencies
        ;
      pyproject = true;
      build-system = [ ps.setuptools ];

      # Upstream tests need a configured Django project and a database.
      doCheck = false;

      meta = { inherit description homepage license; };
    };
in
rec {
  # nixpkgs carries 15.x. REQUIREMENTS.txt holds stripe at 12 for the dj-stripe fork.
  stripe = mkWheel {
    pname = "stripe";
    version = "12.5.2";
    wheelName = "stripe";
    tag = "py2.py3";
    hash = "sha256-6evjUWbAcas+hmx0M/TE5Nq36qyVlqwaktCooVDPQ3s=";
    dependencies = [
      ps.requests
      ps.typing-extensions
    ];
    description = "Python bindings for the Stripe API";
    homepage = "https://github.com/stripe/stripe-python";
    license = lib.licenses.mit;
  };

  # nixpkgs carries 12.11, which declares Django up to 5.1.
  sorl-thumbnail = mkWheel {
    pname = "sorl-thumbnail";
    version = "13.5.0";
    wheelName = "sorl_thumbnail";
    tag = "py3";
    hash = "sha256-6JZdL2S9HuNjlRZBsPorDdNTXeOAVhFx+P4DyczCS2o=";
    dependencies = [ ps.pillow ];
    description = "Thumbnails for Django";
    homepage = "https://github.com/mariocesar/sorl-thumbnail";
    license = lib.licenses.bsd3;
  };

  crispy-bulma = mkWheel {
    pname = "crispy-bulma";
    version = "0.12.0";
    wheelName = "crispy_bulma";
    tag = "py3";
    hash = "sha256-b7KwHT+satep0GIWT8dpcR9HFJE48A370vmkzhSQeYI=";
    dependencies = [
      ps.django
      ps.django-crispy-forms
    ];
    description = "Bulma template pack for django-crispy-forms";
    homepage = "https://github.com/ckrybus/crispy-bulma";
    license = lib.licenses.mit;
  };

  django-braces = mkWheel {
    pname = "django-braces";
    version = "1.17.0";
    wheelName = "django_braces";
    tag = "py3";
    hash = "sha256-GMn+iJvGc73e5hEPI6jFf+/plmPIxoOnwqxPj4dDZ00=";
    dependencies = [ ps.django ];
    description = "Reusable, generic mixins for Django";
    homepage = "https://github.com/brack3t/django-braces";
    license = lib.licenses.bsd3;
  };

  django-colorfield = mkWheel {
    pname = "django-colorfield";
    version = "0.14.0";
    wheelName = "django_colorfield";
    tag = "py3";
    hash = "sha256-8WnE562PM25R1OqB+GY0bn1PM283ZuVOFEzRbqfYSg4=";
    dependencies = [
      ps.django
      ps.pillow
    ];
    description = "Color field for Django models with a color picker in the admin";
    homepage = "https://github.com/fabiocaccamo/django-colorfield";
    license = lib.licenses.mit;
  };

  django-embed-video = mkWheel {
    pname = "django-embed-video";
    version = "1.5.0";
    wheelName = "django_embed_video";
    tag = "py3";
    hash = "sha256-uxXLtz/wSOtyl9b6ZxBK4SWlJD9Jj8tpTRpPvOZ+/I0=";
    dependencies = [
      ps.django
      ps.requests
    ];
    description = "Embed YouTube, Vimeo and SoundCloud media in Django";
    homepage = "https://github.com/django-commons/django-embed-video";
    license = lib.licenses.mit;
  };

  django-grappelli = mkWheel {
    pname = "django-grappelli";
    version = "5.0.1";
    wheelName = "django_grappelli";
    tag = "py3";
    hash = "sha256-KZ0wHxCdKuyRAn+eQKCyVNLP6doNsYJxoHqMLgcXOUM=";
    dependencies = [ ps.django ];
    description = "A skin for the Django admin interface";
    homepage = "https://github.com/sehmaschine/django-grappelli";
    license = lib.licenses.bsd3;
  };

  django-pipeline = mkWheel {
    pname = "django-pipeline";
    version = "4.2.0";
    wheelName = "django_pipeline";
    tag = "py3";
    hash = "sha256-s3e6K0t6A7gLUo0xp4NL4XvSf+7w+FxAGWrkL4IJOJ8=";
    dependencies = [
      ps.django
      ps.setuptools
      ps.wheel
    ];
    description = "Asset packaging library for Django";
    homepage = "https://github.com/django-commons/django-pipeline";
    license = lib.licenses.mit;
  };

  # dj-stripe needs it. Docker resolves the same version.
  jsonfield = mkWheel {
    pname = "jsonfield";
    version = "3.2.0";
    wheelName = "jsonfield";
    tag = "py3";
    hash = "sha256-yk9r+JyBnyk+dwdNYTwAIePE6FIb6Vxz0Dyuy0Ny4e4=";
    dependencies = [ ps.django ];
    description = "Reusable Django field that stores validated JSON";
    homepage = "https://github.com/rpkilby/jsonfield";
    license = lib.licenses.mit;
  };

  django-preferences = mkSetuptools {
    pname = "django-preferences";
    version = "1.0.0";
    src = ps.fetchPypi {
      pname = "django-preferences";
      version = "1.0.0";
      hash = "sha256-FgHJMtour7Rkv8De1taTcdLGEIcKfyfIF2mlD42lIuk=";
    };
    dependencies = [ ps.django ];
    description = "App specific preferences set through the Django admin";
    homepage = "https://github.com/praekelt/django-preferences";
    license = lib.licenses.bsd3;
  };

  # The four git forks below pin the same commits as REQUIREMENTS.txt.
  dj-stripe = mkSetuptools {
    pname = "dj-stripe";
    version = "2.1.1";
    src = fetchFromGitHub {
      owner = "Xpirix";
      repo = "dj-stripe";
      rev = "8086235838cec63567e4bcc5061190d067bf47a6";
      hash = "sha256-9aVK1olJ30BnF1hv2a7r+bpAbAL2UNHVLtxl6lViKjc=";
    };
    dependencies = [
      ps.django
      ps.setuptools
      jsonfield
      stripe
    ];
    description = "Django and Stripe models, webhooks and sync";
    homepage = "https://github.com/Xpirix/dj-stripe";
    license = lib.licenses.mit;
  };

  django-hashedfilenamestorage = mkSetuptools {
    pname = "django-hashedfilenamestorage";
    version = "2.4.1";
    src = fetchFromGitHub {
      owner = "Xpirix";
      repo = "django-hashedfilenamestorage";
      rev = "41da62a2e099a83332be47d1d49f4dfab57379b4";
      hash = "sha256-NOwhB36lorVYbRyMQyFBW07d0GLMkDiMTuMH2fdxvUE=";
    };
    dependencies = [ ps.django ];
    description = "Django storage backend that names files by their hash";
    homepage = "https://github.com/Xpirix/django-hashedfilenamestorage";
    license = lib.licenses.bsd3;
  };

  django-pure-pagination = mkSetuptools {
    pname = "django-pure-pagination";
    version = "0.3.0";
    src = fetchFromGitHub {
      owner = "dimasciput";
      repo = "django-pure-pagination";
      rev = "34e9b94e8770b520e65becbec4d1f09214f5b068";
      hash = "sha256-L14y5CpylnAP52Wr9y4G0INJKUJJSbs/4qfhzTrAc2g=";
    };
    dependencies = [ ps.django ];
    description = "Pagination for Django that works with the core paginator";
    homepage = "https://github.com/dimasciput/django-pure-pagination";
    license = lib.licenses.bsd3;
  };

  pinax-notifications = mkSetuptools {
    pname = "pinax-notifications";
    version = "6.0.0";
    src = fetchFromGitHub {
      owner = "Xpirix";
      repo = "pinax-notifications";
      rev = "99677401f4c2efd6869b6173a592bb92e604f79f";
      hash = "sha256-X7eAQulIgG+tPRo2Ckwp6j93rjyue3SFgv1+xH9yQ08=";
    };
    dependencies = [
      ps.django
      ps.django-appconf
      ps.setuptools
    ];
    description = "User notification management for Django";
    homepage = "https://github.com/Xpirix/pinax-notifications";
    license = lib.licenses.mit;
  };
}

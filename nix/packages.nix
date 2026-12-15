{ inputs, ... }:
{
  perSystem = { pkgs, lib, ... }:
  let
    tiptapy = _:
      pkgs.python3Packages.buildPythonPackage rec {
        pname = "tiptapy";
        format = "pyproject";
        version = "0.21.0";

        nativeBuildInputs = with pkgs.python3Packages; [
          setuptools
        ];

        propagatedBuildInputs = (with pkgs.python3Packages; [
         jinja2
        ]);

        src = pkgs.fetchPypi {
          inherit pname;
          inherit version;
          hash = "sha256-G5lVXVZe8ULsBRJLrmUt8qA2dK+yUS7pi7JyaTyTq/Y=";
        };
      };
    deps = p: with p; [
      (pkgs.callPackage tiptapy {})
      authlib
      cachelib
      flask
      flask-compress
      flask-session
      gunicorn
      psycopg
      psycopg-pool
      requests
    ];
    env = (pkgs.python3.withPackages deps);
    package = pkgs.stdenv.mkDerivation rec {
      name = "blogthing";
      src = ./..;
      propagatedBuildInputs = [ env ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      installPhase = ''
        runHook preInstall

        sp="$out/${env.sitePackages}"
        bin="$out/bin"
        mkdir -p "$sp" "$bin"
        install -m644 ./*.py "$sp"

        mkdir -p "$sp/static"
        install -m644 ./static/* "$sp/static"

        makeWrapper "${lib.getExe env}" $bin/blogthing --add-flags "$sp/server.py"

        runHook postInstall
      '';
      meta.mainProgram = name;
    };
  in {
    packages = {
      blogthing = package;
    };
    make-shells.default = {
      packages = [
        (pkgs.python3.withPackages (python-pkgs: (deps python-pkgs)))
      ];
    };
  };
}

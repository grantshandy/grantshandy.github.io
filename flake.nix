{
  inputs = {
    utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    katex = {
      url = "https://github.com/KaTeX/KaTeX/releases/download/v0.16.9/katex.zip";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      utils,
      katex,
      ...
    }:
    utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        copyKatex = ''
          rm -rf static/katex
          cp -r --no-preserve=mode ${katex} static/katex
        '';
      in
      {
        defaultPackage = pkgs.stdenv.mkDerivation {
          pname = "grantshandy.github.io";
          version = "0.0.1";
          src = ./.;

          nativeBuildInputs = [
            pkgs.zola
            pkgs.cacert # zola 0.23 panics without CA certs, even offline
          ];

          buildPhase = ''
            ${copyKatex}
            zola build
          '';

          installPhase = ''
            mkdir -p $out/site
            cp -r public/* $out/site/
          '';
        };

        devShell = pkgs.mkShell {
          packages = [ pkgs.zola ];
          shellHook = copyKatex;
        };

        formatter = pkgs.nixfmt-rfc-style;
      }
    );
}

{ pkgs, craneLib }:
let
  sources = pkgs.callPackage ../../_sources/generated.nix { };
in
craneLib.buildPackage {
  inherit (sources.stax) pname version src;

  # Upstream declares rust-version 1.98; nixpkgs toolchain may lag slightly.
  postPatch = ''
    substituteInPlace Cargo.toml \
      --replace-fail 'rust-version = "1.98"' 'rust-version = "1.95"'
  '';

  nativeBuildInputs = with pkgs; [
    pkg-config
  ];

  buildInputs = with pkgs; [
    openssl
  ];

  # Tests require git in PATH and sandbox-incompatible fixtures/network.
  doCheck = false;
}

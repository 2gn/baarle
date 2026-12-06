{ pkgs, ... }:
let
  sources = pkgs.callPackage ../../_sources/generated.nix { };
  source =
    sources."notion-cli-${pkgs.stdenv.hostPlatform.system}"
      or (throw "Unsupported system: ${pkgs.stdenv.hostPlatform.system}");
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "notion-cli";
  inherit (source) version src;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 ntn $out/bin/ntn

    runHook postInstall
  '';
}

{ pkgs, craneLib }:
let
  sources = pkgs.callPackage ../../_sources/generated.nix { };
in
craneLib.buildPackage {
  inherit (sources.abtop) pname version src;

  nativeBuildInputs = [ pkgs.makeWrapper ];

  # OpenCode sessions are discovered by shelling out to `sqlite3`, which is not
  # guaranteed to be on the user's PATH.
  postInstall = ''
    wrapProgram $out/bin/abtop \
      --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.sqlite ]}
  '';
}

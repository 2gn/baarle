{ pkgs, buildGoModule }:
let
  sources = pkgs.callPackage ../../_sources/generated.nix { };
in
buildGoModule {
  inherit (sources.rustdesk-cli) pname version src;

  vendorHash = "sha256-Xw/vVGArDqniG4epWkcyFDvRHciPpKSPPaQ7E8H2vaM=";

  subPackages = [ "./cmd/rdcli" ];
}

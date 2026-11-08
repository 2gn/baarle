{ pkgs, buildGo127Module }:
let
  sources = pkgs.callPackage ../../_sources/generated.nix { };
in
buildGo127Module rec {
  inherit (sources.line-cli) pname version src;

  vendorHash = "sha256-Y6LtZb6Ol19Haw4hpRKilfBGALF9hQ4QapFqS44kgOs=";

  postPatch = ''
    substituteInPlace go.mod --replace-fail "go 1.27.2" "go 1.27.1"
  '';

  subPackages = [ "cmd/line" ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${version}"
  ];
}

{
  pkgs,
  craneLib,
  rustToolchain,
}:
let
  sources = pkgs.callPackage ../../_sources/generated.nix { };
in
# Upstream requires Rust 1.98 (rust-version in Cargo.toml), newer than the
# pinned nixpkgs toolchain.
(craneLib.overrideToolchain rustToolchain).buildPackage {
  inherit (sources.kernwatch) pname version src;

  # Tests read /proc and /sys and expect Linux kernel facilities unavailable in
  # the Nix build sandbox.
  doCheck = false;

  meta = {
    description = "Linux kernel observability in a terminal";
    homepage = "https://github.com/matthart1983/kernwatch";
    license = pkgs.lib.licenses.mit;
    mainProgram = "kernwatch";
    platforms = pkgs.lib.platforms.linux;
  };
}

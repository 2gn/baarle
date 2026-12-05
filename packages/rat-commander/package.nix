{ pkgs, craneLib }:
let
  sources = pkgs.callPackage ../../_sources/generated.nix { };
  src = sources.rat-commander.src;
in
craneLib.buildPackage {
  inherit (sources.rat-commander) pname version src;

  # The source patches `alsa-sys` to a local `vendor/alsa-sys` crate (see the
  # `[patch.crates-io]` section in Cargo.toml). Crane's dummy dependency source
  # replaces every local crate's `src/` with an empty stub, which removes the
  # generated ALSA bindings. Restore the real source of that patched crate.
  dummySrc = craneLib.mkDummySrc {
    inherit src;
    extraDummyScript = ''
      rm -rf $out/vendor/alsa-sys/src
      cp -r ${src}/vendor/alsa-sys/src $out/vendor/alsa-sys/src
    '';
  };

  # This upstream test inspects /bin/sh and expects a dynamically linked system
  # binary. The Nix build sandbox provides a statically linked /bin/sh, so the
  # test cannot observe any shared libraries there.
  checkPhaseCargoCommand = ''
    cargoWithProfile test --locked -- --skip viewer::binary::tests::a_system_executable_analyses_in_its_platforms_own_format
  '';
}

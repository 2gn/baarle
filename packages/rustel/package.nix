{
  pkgs,
  craneLib,
  rustToolchain,
}:
let
  sources = pkgs.callPackage ../../_sources/generated.nix { };
in
(craneLib.overrideToolchain rustToolchain).buildPackage {
  inherit (sources.rustel) pname version src;

  nativeBuildInputs = with pkgs; [
    pkg-config
  ];

  # ALSA and libudev are the documented Linux build dependencies. The dbus and
  # PulseAudio libraries come from the `device-audio` and `gamepad` features
  # that the default build enables.
  buildInputs = with pkgs; [
    alsa-lib
    dbus
    libpulseaudio
    udev
  ];

  # Build the optimized `local` profile, which upstream recommends for a quick
  # optimization pass, instead of the release profile's fat LTO.
  CARGO_PROFILE = "local";

  # The workspace also contains a test-only `job_interrupt_recovery` binary.
  # Building only the CLI keeps it out of the package.
  cargoBuildExtraArgs = "-p rustel";

  # The test suites need network access (sample banks), a Vulkan driver, Csound
  # and a real terminal; none of those are available in the build sandbox.
  doCheck = false;
}

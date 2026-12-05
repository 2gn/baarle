{ pkgs, craneLib }:
let
  sources = pkgs.callPackage ../../_sources/generated.nix { };
in
craneLib.buildPackage {

  buildInputs = with pkgs; [
    pkg-config
    alsa-lib
    # Cross Platform 3D Graphics API
    vulkan-loader
    # For debugging around vulkan
    vulkan-tools
    # Other dependencies
    libudev-zero
    libx11
    libxcursor
    libxi
    libxrandr
    libxkbcommon
    wayland
  ];

  LD_LIBRARY_PATH = with pkgs; lib.makeLibraryPath [
    vulkan-loader
    libx11
    libxi
    libxcursor
    libxkbcommon
    wayland
  ];

  inherit (sources.tinhorn) pname version src;
}

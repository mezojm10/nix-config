{lib, ...}: let
  inherit (lib.attrsets) optionalAttrs;
in {
  # The upstream AppImage bundles a self-contained GTK3 + webkitgtk environment
  # and is only published for x86-64 Linux.
  perSystem = {
    pkgs,
    system,
    ...
  }:
    optionalAttrs (system == "x86_64-linux") {
      packages.ps5upload = pkgs.callPackage ./ps5upload {};
    };
}

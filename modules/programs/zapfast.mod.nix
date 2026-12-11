{lib, ...}: let
  inherit (lib.modules) mkIf;
in {
  # Native WhatsApp client (Rust + egui), already packaged in nixpkgs.
  # Linux-only so the Mac profile stays unchanged.
  flake.homeModules.zapfast = {pkgs, ...}: {
    config = mkIf pkgs.stdenv.hostPlatform.isLinux {
      home.packages = [pkgs.zapfast];
    };
  };
}
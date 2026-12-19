{
  inputs,
  lib,
  ...
}: let
  inherit (lib.lists) singleton;
in {
  flake.nixosModules.dux-calendar = {...}: {
    imports = singleton inputs.dux-calendar.nixosModules.dank-calendar;

    # The upstream flake module kept its pre-rename option path: the
    # options live under `programs.dank-calendar`, while nixpkgs 26.11
    # ships the same module as `programs.dux-calendar`.
    programs.dank-calendar = {
      enable = true;

      # The hidden background daemon: account sync and event reminders
      # keep running without a window, at the session target.
      systemd.enable = true;
    };
  };
}

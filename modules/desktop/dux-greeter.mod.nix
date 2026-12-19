{
  inputs,
  lib,
  ...
}: let
  inherit (lib.lists) singleton;
in {
  flake.nixosModules.dux-greeter = {pkgs, ...}: {
    imports = singleton inputs.dux-greeter.nixosModules.default;

    programs.dms-greeter = {
      enable = true;

      compositor = {
        name = "niri";

        # A non-empty customConfig replaces the greeter's built-in niri
        # config wholesale, so this file carries the DMS_RUN_GREETER flag
        # plus the session's keyboard and cursor settings.
        customConfig = /* kdl */ ''
          hotkey-overlay {
              skip-at-startup
          }

          environment {
              DMS_RUN_GREETER "1"
          }

          input {
              keyboard {
                  xkb {
                      layout "us,ara"
                      options "grp:alt_shift_toggle"
                  }

                  numlock
              }
          }

          cursor {
              xcursor-theme "Bibata-Modern-Ice"
              xcursor-size 24
          }

          gestures {
              hot-corners {
                  off
              }
          }

          layout {
                background-color "#000000"
          }
        '';
      };

      # The greeter copies mazin's Dux settings, session state and colors
      # into /var/lib/dms-greeter at startup, the declarative equivalent
      # of noctalia-greeter's Synced scheme.
      configHome = "/home/mazin";
    };

    # The greeter's niri runs as the greeter user, so the cursor theme
    # needs to be on the system path; the session gets it from
    # home-manager.
    environment.systemPackages = [pkgs.bibata-cursors];

    # dux-qt-runtime embeds a full Qt build; without this substituter it
    # builds from source.
    nix.settings = {
      extra-substituters = ["https://nix-cache.duxlabs.dev"];
      extra-trusted-public-keys = ["dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0="];
    };
  };
}

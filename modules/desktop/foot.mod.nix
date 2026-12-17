{lib, ...}: let
  inherit (lib.meta) getExe;
  inherit (lib.modules) mkIf;
in {
  flake.homeModules.foot = {pkgs, ...}: {
    config = mkIf pkgs.stdenv.hostPlatform.isLinux {
      # Mirrors the ghostty setup in rice.mod.nix so both terminals feel
      # identical: same font, padding, opacity, nushell, bar cursor and the
      # Noctalia palette dumped from `ghostty +show-config`. Foot is the
      # default terminal now (`TERMINAL`, niri's Mod+Return); ghostty stays
      # installed, launchable from the Noctalia launcher.
      programs.foot = {
        enable = true;

        # One server per graphical session. The niri bind spawns
        # `footclient`, which attaches to it instantly and shares a single
        # process instead of paying foot's startup cost on every window.
        server.enable = true;

        settings = {
          main = {
            font = "JetBrainsMono Nerd Font:size=11";
            pad = "12x12";
            shell = getExe pkgs.nushell;
          };

          # Ghostty calls the vertical bar cursor "bar"; foot spells the
          # same shape "beam". Its colors live in colors-dark below.
          cursor = {
            style = "beam";
          };

          mouse = {
            hide-when-typing = "yes";
          };

          # Noctalia, in the shape foot >= 1.23 requires: palette in
          # [colors-dark] (1.28 rejects plain [colors]), cursor colors as
          # "text cursor" inside it, and transparency via `alpha` instead of
          # ghostty's background-opacity. Copy/paste keeps foot's defaults,
          # which already bind ctrl+shift+c/v; tabs and splits are niri's job.
          colors-dark = {
            alpha = 0.94;
            background = "0e1415";
            foreground = "dee4e4";
            regular0 = "3f484a";
            regular1 = "ffb4ab";
            regular2 = "81d3df";
            regular3 = "b1cbcf";
            regular4 = "b9c6ea";
            regular5 = "8dcff2";
            regular6 = "b5ccba";
            regular7 = "bec8ca";
            bright0 = "899294";
            bright1 = "ffcbc5";
            bright2 = "60e9fb";
            bright3 = "b7dee4";
            bright4 = "c8d7ff";
            bright5 = "a5dfff";
            bright6 = "bddfc6";
            bright7 = "dee4e4";
            selection-background = "3f484a";
            selection-foreground = "bec8ca";
            cursor = "0e1415 dee4e4";
          };
        };
      };
    };
  };
}

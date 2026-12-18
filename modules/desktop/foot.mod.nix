{lib, ...}: let
  inherit (lib.meta) getExe;
  inherit (lib.modules) mkIf;
in {
  flake.homeModules.foot = {lib, pkgs, ...}: {
    config = mkIf pkgs.stdenv.hostPlatform.isLinux {
      # Mirrors the ghostty look: same font, padding, transparency, nushell
      # and beam cursor. The palette is Noctalia's, rendered by its foot
      # template to ~/.config/foot/themes/noctalia (m3-tonal-spot of the
      # wallpaper) and pulled in through `include`. Windows are plain `foot`
      # processes so every spawn re-reads the theme file: after a retheme the
      # next window matches, while already-open ones keep their palette, since
      # foot has no config hot-reload. Ghostty stays installed as the
      # launcher alternative.
      programs.foot = {
        enable = true;

        settings = {
          main = {
            font = "JetBrainsMono Nerd Font:size=11";

            # Noctalia's foot template writes the palette to this file on
            # every scheme change; its apply.sh only ever tries to add this
            # include line, so it never touches the home-manager symlink.
            include = "~/.config/foot/themes/noctalia";

            pad = "12x12";
            shell = getExe pkgs.nushell;
          };

          # Ghostty calls the vertical bar cursor "bar"; foot spells the
          # same shape "beam". The cursor colors live in the theme file.
          cursor = {
            style = "beam";
          };

          mouse = {
            hide-when-typing = "yes";
          };

          # Noctalia's template carries no transparency, so alpha stays here
          # and merges per-key with the included palette.
          colors-dark = {
            alpha = 0.94;
          };
        };
      };

      # Seed the theme file with the current palette until the first
      # Noctalia retheme overwrites it; foot refuses to start when
      # `include` points at a missing file (--check-config exits 230).
      home.activation.seedFootTheme = lib.hm.dag.entryAfter ["writeBoundary"] /* bash */ ''
run mkdir -p "$HOME/.config/foot/themes"
if [ ! -e "$HOME/.config/foot/themes/noctalia" ]; then
  run cat >"$HOME/.config/foot/themes/noctalia" <<'EOF'
[colors-dark]
background=0e1415
foreground=dee4e4
regular0=3f484a
regular1=ffb4ab
regular2=81d3df
regular3=b1cbcf
regular4=b9c6ea
regular5=8dcff2
regular6=b5ccba
regular7=bec8ca
bright0=899294
bright1=ffcbc5
bright2=60e9fb
bright3=b7dee4
bright4=c8d7ff
bright5=a5dfff
bright6=bddfc6
bright7=dee4e4
selection-background=3f484a
selection-foreground=bec8ca
cursor=0e1415 dee4e4
EOF
fi
'';
    };
  };
}

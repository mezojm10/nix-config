{
  inputs,
  lib,
  ...
}: let
  inherit (lib.lists) singleton;
in {
  flake.homeModules.dux = {
    lib,
    pkgs,
    ...
  }: let
    inherit (lib.modules) mkIf;
    inherit (pkgs.stdenv.hostPlatform) isLinux;
  in {
      # The import must be unconditional: a conditional import that reads
      # `pkgs` recurses through _module.args. Guard the config instead; on
      # darwin the module only contributes its option declarations.
      imports = singleton inputs.dms.homeModules.dank-material-shell;

    config = mkIf isLinux {
      # Dux (formerly DankMaterialShell): Quickshell UI plus a Go backend.
      # Its matugen engine regenerates the theme files for foot, ghostty,
      # GTK and niri itself on every wallpaper or theme change, and
      # dms.service starts with the session, like the old noctalia.service.

        # `settings` stays empty on purpose: a non-empty value makes
        # home-manager own settings.json as a read-only store link, so the
        # Dux settings window cannot save. Configure the shell in its UI.
      programs.dank-material-shell = {
        enable = true;

        systemd = {
          enable = true;
          restartIfChanged = true;
        };

          # Dux Calendar is the shell's calendar backend; this toggle would
          # install and poll khal instead.
          enableCalendarEvents = false;
      };
    };
  };
}

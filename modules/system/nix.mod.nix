{lib, ...}: let
  inherit (lib.lists) singleton;
in {
  flake.darwinModules.nix = {...}: {
    # Nix itself is installed/managed outside nix-darwin (Determinate Nix).
    nix.enable = false;

    # Determinate owns /etc/nix/nix.conf and `!include`s nix.custom.conf for
    # local additions. Substituters have to be configured daemon-side: as an
    # untrusted user, a flake's `nixConfig` substituters and keys get ignored.
    environment.etc."nix/nix.custom.conf" = {
      # The installer-written original, so activation can take it over.
      knownSha256Hashes = singleton "5657556220c3a0cf57b4c079f48844a5b7993a726026a7407808167bf40d957b";
      text = /* conf */ ''
        experimental-features = nix-command flakes pipe-operators

        # Autolith's prebuilt image.
        extra-substituters = https://symbolics.cachix.org
        extra-trusted-public-keys = symbolics.cachix.org-1:Wdgpxequ4fzP4FAckIf4MqMG9OpNxWz6CttNwiGf4AI=
      '';
    };
  };

  flake.nixosModules.nix = {...}: {
    # The flake itself uses `|>`, so rebuilding needs pipe-operators enabled.
    nix.settings.experimental-features = ["nix-command" "flakes" "pipe-operators"];

    nix.settings.trusted-users = ["@wheel"];

    # Autolith's prebuilt image, the same cache the darwin module registers.
    # Daemon-side rather than accept-flake-config, so no other flake's
    # declared substituters become trusted implicitly.
    nix.settings.extra-substituters = ["https://symbolics.cachix.org"];
    nix.settings.extra-trusted-public-keys = ["symbolics.cachix.org-1:Wdgpxequ4fzP4FAckIf4MqMG9OpNxWz6CttNwiGf4AI="];

    # Weekly garbage collection, keeping generations from the last month.
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };
}

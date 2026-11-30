{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    darwin.url = "github:LnL7/nix-darwin/master";
    darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    flake-parts.url = "github:hercules-ci/flake-parts";
    helium.url = "github:oxcl/nix-flake-helium-browser";
    helium.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    zen-browser.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.inputs.home-manager.follows = "home-manager";

    # Apple Music desktop client. Upstream packages the signed release binary;
    # there is no nixpkgs package yet.
    sidra = {
      url = "github:wimpysworld/sidra";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Steam client plugin framework; the steam-notify plugin under
    # dotfiles/millennium forwards Steam's own toasts to the system daemon.
    millennium = {
      url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Rex terminal multiplexer. The snapshot channel matches the Rex Beta app
    # on the Mac, which connects to the laptop's server.
    rex.url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
    rex.inputs.nixpkgs.follows = "nixpkgs";

    # Autolith: the live, self-modifying Lisp agent. Kept on its own pinned
    # nixpkgs so the symbolics.cachix.org cache serves the prebuilt image
    # instead of rebuilding SBCL and Quicklisp against this flake's nixpkgs.
    autolith.url = "github:lambda-symbolics/autolith";
  };

  nixConfig = {
    extra-substituters = ["https://symbolics.cachix.org"];
    extra-trusted-public-keys = ["symbolics.cachix.org-1:Wdgpxequ4fzP4FAckIf4MqMG9OpNxWz6CttNwiGf4AI="];
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;}
    ({lib, ...}: let
      inherit (lib.filesystem) listFilesRecursive;
      inherit (lib.lists) filter singleton;
      inherit (lib.strings) hasSuffix;
    in {
      # Dendritic Pattern: auto-import every `*.mod.nix` top-level module.
      imports =
        listFilesRecursive ./.
        |> filter (hasSuffix ".mod.nix")
        |> (imports: imports ++ singleton inputs.flake-parts.flakeModules.modules);

      # Which systems perSystem is instantiated for (formatter, devShells).
      systems = ["aarch64-darwin" "x86_64-linux"];

      perSystem = {pkgs, ...}: {
        formatter = pkgs.alejandra;
        devShells = {
          default = pkgs.mkShell {buildInputs = [pkgs.nixd];};
        };
      };
    });
}

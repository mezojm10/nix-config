{inputs, ...}: {
  flake.homeModules.agents = {lib, pkgs, ...}: let
    inherit (lib.lists) singleton;
  in {
    # The nixpkgs claude-code wrapper defaults this to "system", which misses
    # roots the API chain needs (UNABLE_TO_GET_ISSUER_CERT_LOCALLY). Keep the
    # bundled Mozilla roots and still honor the system store.
    home.sessionVariables.CLAUDE_CODE_CERT_STORE = "bundled,system";

    nixpkgs.allowedUnfreePackages = ["claude-code"];

    home.packages = singleton
      inputs.autolith.packages.${pkgs.stdenv.hostPlatform.system}.default;

    programs.claude-code = {
      enable = true;
    };

    programs.opencode = {
      enable = true;
      context = ../../dotfiles/opencode/AGENTS.md;
    };
  };
}

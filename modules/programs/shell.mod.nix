{...}: {
  flake.homeModules.shell = {
    lib,
    pkgs,
    ...
  }: let
    inherit (lib.strings) concatMapStrings;
  in {
    # Shell aliases
    home.shellAliases = {
      cat = "bat";
      lg = "lazygit";
      vim = "nvim";
    };

    programs.carapace = {
      enable = true;
      enableNushellIntegration = true;
    };

    programs.bat = {
      enable = true;
      config = {theme = "tokyonight";};
      themes = {
        tokyonight = {
          src = pkgs.fetchFromGitHub {
            owner = "folke";
            repo = "tokyonight.nvim";
            rev = "b262293ef481b0d1f7a14c708ea7ca649672e200";
            sha256 = "sha256-pMzk1gRQFA76BCnIEGBRjJ0bQ4YOf3qecaU6Fl/nqLE=";
          };
          file = "extras/sublime/tokyonight_night.tmTheme";
        };
      };
    };

    programs.delta = {
      enable = true;
      enableGitIntegration = true;
    };

    programs.git = {
      enable = true;
    };

    programs.lazygit = {
      enable = true;
      settings = {
        git = {
          paging = {
            colorArg = "always";
            pager = "delta --color-only --dark --paging=never";
            useConfig = false;
          };
        };
      };
    };

    programs.direnv = {
      enable = true;
      enableNushellIntegration = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };

    programs.eza = {
      enable = true;
      enableZshIntegration = true;
      git = true;
      icons = "auto";
    };

    programs.fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    programs.nushell = {
      enable = true;

      # Pick up `home.sessionVariables` (e.g. CLAUDE_CODE_CERT_STORE) in env.nu.
      loadSessionVariables = true;
    };

    programs.starship = {
      enable = true;
      enableNushellIntegration = true;
      enableZshIntegration = true;
      settings = {
        add_newline = false;

        # Starship's default `$all` renders the git modules directly and never
        # `$vcs`, so spell out the default module order with the per-VCS
        # modules replaced by `$vcs`.
        format = concatMapStrings (module: "$" + module) [
          "username"
          "hostname"
          "localip"
          "shlvl"
          "singularity"
          "kubernetes"
          "nats"
          "directory"
          "vcsh"
          "vcs"
          "docker_context"
          "package"
          "bun"
          "c"
          "cmake"
          "cobol"
          "cpp"
          "daml"
          "dart"
          "deno"
          "dotnet"
          "elixir"
          "elm"
          "erlang"
          "fennel"
          "fortran"
          "gleam"
          "golang"
          "gradle"
          "haskell"
          "haxe"
          "helm"
          "java"
          "julia"
          "kotlin"
          "lua"
          "maven"
          "mojo"
          "nim"
          "nodejs"
          "ocaml"
          "odin"
          "opa"
          "perl"
          "php"
          "pulumi"
          "purescript"
          "python"
          "quarto"
          "raku"
          "rlang"
          "red"
          "ruby"
          "rust"
          "scala"
          "solidity"
          "swift"
          "terraform"
          "typst"
          "vlang"
          "vagrant"
          "xmake"
          "zig"
          "buf"
          "guix_shell"
          "nix_shell"
          "conda"
          "pixi"
          "meson"
          "spack"
          "memory_usage"
          "aws"
          "gcloud"
          "openstack"
          "azure"
          "direnv"
          "env_var"
          "mise"
          "crystal"
          "custom"
          "sudo"
          "cmd_duration"
          "line_break"
          "jobs"
          "battery"
          "time"
          "status"
          "container"
          "netns"
          "os"
          "shell"
          "character"
        ];

        # Prefer jj over git in colocated repos.
        vcs.order = ["jj" "git" "hg" "pijul" "fossil"];
      };
    };

    programs.zoxide = {
      enable = true;
      enableNushellIntegration = true;
      enableZshIntegration = true;
    };

    programs.zsh = {
      autosuggestion.enable = true;
      enable = true;
      enableCompletion = true;

      oh-my-zsh = {
        enable = true;
        plugins = ["git"];
        theme = "robbyrussell";
      };

      syntaxHighlighting.enable = true;
    };
  };
}

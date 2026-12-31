{
  inputs,
  pkgs,
  hostName,
  ...
}:
{
  imports = [
    inputs.nixvim.homeModules.nixvim

    ./shell.nix

    ./programs/fzf.nix
    ./programs/git
    ./programs/neovide.nix
    ./programs/rex
    ./programs/yazi

    # ./programs/omniwm
    # ./programs/sioyek.nix
  ];

  xdg.enable = true;

  home = {
    stateVersion = "27.05";
    sessionPath = [ "/Library/TeX/texbin" ];
    sessionVariables = {
      MANPAGER = "nvim +Man!";
    };

    packages = with pkgs; [
      # CLI
      # container # Apple
      elan # lean
      hugo
      luajit
      nodejs
      python3
      # typst

      # Language servers
      emmylua-ls
      marksman
      nixd
      pyrefly
      ruff
      # Remove the override once https://github.com/latex-lsp/texlab/pull/1657 is released
      (texlab.overrideAttrs (old: {
        version = "5.26.0-unstable-2026-12-23";
        src = old.src.override {
          tag = null;
          rev = "203f274ef5965f263ba293b85036e91d653f3027";
          hash = "sha256-u/R3khAn8/Z53d2vNu4nz6g5YeCL/vb42VfI5Ca3VP8=";
        };
        cargoHash = "sha256-fawtD0WvtpSl8YDqgUsaKbXCWwU6tyThAiAEzz0x+b0=";
      }))
      tombi

      # Fonts
      lxgw-wenkai
      # maple-mono.NF-CN # wait for 8.0
      nerd-fonts.symbols-only

      # texliveFull
    ];
  };

  programs = {
    btop.enable = true;
    eza.enable = true;
    fastfetch.enable = true;
    fd.enable = true;
    gh.enable = true;
    uv.enable = true;

    bat = {
      enable = true;
      config = {
        italic-text = "always";
        tabs = "2";
        theme = "auto:system";
        theme-light = "Catppuccin Latte";
        theme-dark = "Catppuccin Mocha";
      };
    };

    nh = {
      enable = true;
      flake = "/etc/nix-darwin";
    };

    nixvim = {
      enable = true;
      _module.args = { inherit hostName; };
      nixpkgs.useGlobalPackages = true;
      package = inputs.neovim-nightly-overlay.packages.aarch64-darwin.default;
      defaultEditor = true;
      imports = [ ../nixvim ];
    };
    fish.shellAbbrs.nv = "nvim";

    ripgrep = {
      enable = true;
      arguments = [
        "--hidden"
        "--glob-not=.git"
        "--smart-case"
      ];
    };

    sagemath = {
      enable = true;
      package = null;
      initScript =
        # py
        ''
          %colors linux
          QUIET = var("alpha beta gamma delta epsilon zeta eta theta iota kappa mu nu xi omicron rho sigma tau upsilon phi chi psi omega");
        '';
    };

    tex-fmt = {
      enable = true;
      settings = {
        tabchar = "tab";
        tabsize = 1;
      };
    };
  };
}

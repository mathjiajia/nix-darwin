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
      hunk
      luajit
      nodejs
      python3
      # typst

      # Language servers
      emmylua-ls
      marksman # with lsp/marksman.nix
      nixd
      pyrefly
      ruff
      taplo
      # Remove the patch once https://github.com/latex-lsp/texlab/pull/1657 is released
      (texlab.overrideAttrs (oldAttrs: {
        patches = (oldAttrs.patches or [ ]) ++ [
          (fetchpatch2 {
            url = "https://github.com/latex-lsp/texlab/compare/50ac0b2...mathjiajia:203f274.diff?full_index=1";
            excludes = [ "CHANGELOG.md" ];
            hash = "sha256-uhHRjc0DD2Vmk4voHVZIOC3oByNyTAW3PfBym4Z48zY=";
          })
        ];
      }))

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

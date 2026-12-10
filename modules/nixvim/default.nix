{ pkgs, ... }: {
  # luaLoader.enable = true; # already have byte compile
  withPython3 = false;
  withRuby = false;
  extraPackages = [ pkgs.tree-sitter ];

  colorscheme = "bamboo";

  performance = {
    byteCompileLua = {
      enable = true;
      nvimRuntime = true;
      plugins = true;
    };

    combinePlugins = {
      enable = true;
      pathsToLink = [ "/luasnippets" ];
    };
  };

  imports = [
    ./core
    ./lsp

    # ./colorscheme.nix
    ./rex
    ./tasks
    ./completion.nix
    ./dap.nix
    ./editor.nix
    ./format-and-lint.nix
    ./extra-plugins.nix
    ./treesitter.nix
    ./ui.nix
  ];

  extraFiles = {
    "after/ftplugin".source = ./after_ftplugin;
    "ginit.vim".source = ./ginit.vim;
    "queries/latex/highlights.scm".source = ./queries/latex/highlights.scm;
  };
}

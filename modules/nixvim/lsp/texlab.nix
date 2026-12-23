# { hmConfig, ... }:
{
  lsp.servers.texlab = {
    enable = true;
    package = null;
    config.settings.texlab = {
      build = {
        executable = "latexmk";
        args = [
          "-interaction=nonstopmode"
          "-synctex=1"
          "%f"
        ];
        onSave = true;
        forwardSearchAfter = false;
      };
      forwardSearch = {
        executable = "/Applications/Darkline.app/Contents/MacOS/Darkline";
        args = [
          "--synctex-forward"
          "%l:%f"
          "%p"
        ];
        # executable = "/Applications/Skim.app/Contents/SharedSupport/displayline";
        # args = [
        #   "-r"
        #   "%l"
        #   "%p"
        #   "%f"
        # ];
        # executable = "/Applications/sioyek.app/Contents/MacOS/sioyek";
        # args = [
        #   "--reuse-window"
        #   "--execute-command"
        #   "turn_on_synctex"
        #   "--inverse-search"
        #   "${hmConfig.home.profileDirectory}/bin/texlab inverse-search --input \"%%1\" --line1 %%2"
        #   "--forward-search-file"
        #   "%f"
        #   "--forward-search-line"
        #   "%l"
        #   "%p"
        # ];
      };
      hover.symbols = "glyph";
      chktex = {
        onOpenAndSave = false;
        onEdit = false;
      };
      diagnosticsDelay = 300;
      diagnostics.ignoredPatterns = [
        "Overfull"
        "Underfull"
        "Package hyperref Warning"
        "Float too large for page"
        "contains only floats"
      ];
      latexFormatter = "tex-fmt";
      formatterLineLength = 120;
    };
  };
}

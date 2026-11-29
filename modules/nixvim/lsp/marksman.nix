{
  lsp.servers.marksman = {
    enable = true;
    package = null;
    config = {
      cmd = [
        "marksman"
        "server"
      ];
      filetypes = [ "markdown" ];
      root_markers = [
        ".marksman.toml"
        ".git"
      ];
    };
  };
}

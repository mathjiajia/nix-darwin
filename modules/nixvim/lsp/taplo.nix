{
  lsp.servers.taplo = {
    enable = true;
    package = null;
    config = {
      cmd = [
        "taplo"
        "lsp"
        "stdio"
      ];
      filetypes = [ "toml" ];
      root_markers = [
        ".taplo.toml"
        "taplo.toml"
        ".git"
      ];
    };
  };
}

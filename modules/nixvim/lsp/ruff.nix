{
  lsp.servers.ruff = {
    enable = true;
    package = null;
    config = {
      cmd = [
        "ruff"
        "server"
      ];
      filetypes = [ "python" ];
      root_markers = [
        "pyproject.toml"
        "ruff.toml"
        ".ruff.toml"
        ".git"
      ];
      settings = { };
    };
  };
}

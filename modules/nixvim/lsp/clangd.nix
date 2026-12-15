{
  lsp.servers.clangd = {
    enable = true;
    package = null;
    config = {
      cmd = [ "/usr/bin/clangd" ];
      filetypes = [
        "c"
        "cpp"
      ];
    };
  };
}

{
  lsp.servers.sourcekit = {
    enable = true;
    package = null;
    config = {
      cmd = [ "/usr/bin/sourcekit-lsp" ];
      filetypes = [ "swift" ];
    };
  };
}

{ config, ... }: {
  lsp.servers.emmylua_ls = {
    enable = true;
    package = null;
    config.settings.emmylua = {
      runtime.version = "LuaJIT";
      diagnostics.globals = [ "vim" ];
      workspace.library = [ "${config.package}/share/nvim/runtime/lua" ];
    };
  };
}

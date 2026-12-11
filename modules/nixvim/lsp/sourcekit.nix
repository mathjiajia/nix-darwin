{
  lsp.servers.sourcekit = {
    enable = true;
    package = null;
    config = {
      cmd = [ "/usr/bin/sourcekit-lsp" ];
      filetypes = [ "swift" ];
      root_dir.__raw = ''
        function(bufnr, on_dir)
        	local function ends_with(suffix)
        		return function(name)
        			return vim.endswith(name, suffix)
        		end
        	end
        	on_dir(vim.fs.root(bufnr, {
        		"buildServer.json",
        		".bsp",
        		ends_with(".xcodeproj"),
        		ends_with(".xcworkspace"),
        		"compile_commands.json",
        		"Package.swift",
        		".git",
        	}))
        end
      '';
      capabilities = {
        workspace.didChangeWatchedFiles.dynamicRegistration = true;
        textDocument.diagnostic = {
          dynamicRegistration = true;
          relatedDocumentSupport = true;
        };
      };
    };
  };
}

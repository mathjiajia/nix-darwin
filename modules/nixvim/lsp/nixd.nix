{ hostName, hmConfig, ... }: {
  lsp.servers.nixd = {
    enable = true;
    package = null;
    config = {
      cmd = [ "nixd" ];
      filetypes = [ "nix" ];
      root_markers = [
        "flake.nix"
        ".git"
      ];
      settings.nixd =
        let
          nix-darwin = ''(builtins.getFlake "/private/etc/nix-darwin").darwinConfigurations.${hostName}.options'';
          home-manager = nix-darwin + ".home-manager.users.type.getSubOptions []";
          nixvim = "(${nix-darwin}).home-manager.users.valueMeta.attrs.${hmConfig.home.username}.configuration.options.programs.nixvim.valueMeta.configuration.options";
        in
        {
          options = {
            nix-darwin.expr = nix-darwin;
            home-manager.expr = home-manager;
            nixvim.expr = nixvim;
          };
        };
    };
  };
}

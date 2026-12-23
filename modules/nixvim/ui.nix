{ pkgs, ... }: {
  extraFiles."plugin/statusline.lua".source = ./statusline.lua;

  plugins = {
    mini-icons.enable = true;
    dropbar = {
      enable = true;
      callSetup = false;
      package = pkgs.vimPlugins.dropbar-nvim.overrideAttrs (oldAttrs: {
        version = "14.3.1";
        src = pkgs.fetchFromGitHub {
          owner = "Bekaboo";
          repo = "dropbar.nvim";
          tag = "v14.3.1";
          hash = "sha256-TO52sw0ue14bm1j95r2QIEkMELZ+GySl/gyvg7kwm5g=";
        };
        postPatch =
          (oldAttrs.postPatch or "")
          # sh
          + ''
            substituteInPlace lua/dropbar/configs.lua \
              --replace-fail 'file_icon = function(path)' \
              'file_icon = function(path)
                    if _G.MiniIcons then
                      local icon, hl = MiniIcons.get("file", path)
                      return icon .. " ", hl
                    end' \
              --replace-fail 'dir_icon = function(_)' \
              'dir_icon = function(path)
                    if _G.MiniIcons then
                      local icon, hl = MiniIcons.get("directory", path)
                      return icon .. " ", hl
                    end'
          '';
      });
    };

  };
}

{ pkgs, ... }: {
  extraFiles."plugin/statusline.lua".source = ./statusline.lua;

  plugins = {
    mini-icons.enable = true;
    dropbar = {
      enable = true;
      callSetup = false;
      package = pkgs.vimPlugins.dropbar-nvim.overrideAttrs (oldAttrs: {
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

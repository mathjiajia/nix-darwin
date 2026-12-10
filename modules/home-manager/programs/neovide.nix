{ config, ... }:
{
  programs.neovide = {
    enable = true;
    package = null;
    settings = {
      frame = "transparent";
      neovim-bin = "${config.home.profileDirectory}/bin/nvim";
      system-native-tabs = true;
      font = {
        normal = [
          "Iosevka Term"
          "LXGW Bright Code"
        ];
        size = 14;
      };
    };
  };
}

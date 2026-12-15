{ pkgs, ... }:
let
  yazi-flavors = pkgs.fetchFromGitHub {
    owner = "yazi-rs";
    repo = "flavors";
    rev = "38c08d8eb9ea0d28c8c911a249a08f27ba2151ac";
    hash = "sha256-lITDt1QvL54u6gbJiGixPyP6lk72f3rkiNPDrUg6G8I=";
  };
in
{
  programs.yazi = {
    flavors = {
      catppuccin-latte = "${yazi-flavors}/catppuccin-latte.yazi";
      catppuccin-mocha = "${yazi-flavors}/catppuccin-mocha.yazi";
    };
    theme.flavor = {
      dark = "catppuccin-mocha";
      light = "catppuccin-latte";
    };
  };
}

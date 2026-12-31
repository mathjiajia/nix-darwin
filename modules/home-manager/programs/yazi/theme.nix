{ pkgs, ... }:
let
  yazi-flavors = pkgs.fetchFromGitHub {
    owner = "yazi-rs";
    repo = "flavors";
    rev = "875233e3ef9c6423bf73e27747ab29799a146f49";
    hash = "sha256-9DePBspU+Kj/7zmPYXOQ1VmkuDp+uRsMbYExO/9Isio=";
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

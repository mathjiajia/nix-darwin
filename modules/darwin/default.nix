{ lib, ... }:
{
  imports = [
    ./homebrew.nix
    # ./mas.nix
    ./system.nix
  ];

  options.profiles.macbook.enable = lib.mkEnableOption "shared MacBook settings";
}

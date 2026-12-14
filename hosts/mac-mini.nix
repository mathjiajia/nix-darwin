{ config, ... }:
{
  # The MacBooks use the Mac mini through Rex.
  home-manager.users.${config.system.primaryUser}.programs.fish.interactiveShellInit =
    # fish
    ''
      if set -q REX_BLOCK
        set -gx PI_CLIPBOARD_OSC52 1
      end
    '';
}

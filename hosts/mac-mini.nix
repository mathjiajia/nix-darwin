{
  # The MacBooks use the Mac mini through Rex.
  home-manager.users.jia.programs.fish = {
    interactiveShellInit =
      # fish
      ''
        if set -q REX_BLOCK
          set -gx PI_CLIPBOARD_OSC52 1
        end
      '';
    functions.codex = {
      wraps = "codex";
      body = # fish
        ''
          # With SSH_TTY set, Codex copies through OSC 52, which reaches the Rex client.
          if set -q REX_BLOCK; and not set -q SSH_TTY
            env SSH_TTY=rex codex $argv
          else
            command codex $argv
          end
        '';
    };
  };
}

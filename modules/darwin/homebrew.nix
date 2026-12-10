{
  config,
  hostName,
  lib,
  ...
}:
let
  allMacs = [
    # AI
    "chatgpt"
    "codex"
    "claude"
    "claude-code@latest"
    "magpie"

    # Development
    "corretto@11" # for MATLAB
    "markedit"
    # "neovide-app" # depends on nvim
    "orbstack"
    "orchard"
    "rex-app"
    "terminal-browser"
    "visual-studio-code"

    # Fonts
    "font-mozilla-text"
    "font-new-york"
    "font-sf-compact"
    "font-sf-mono"
    "font-sf-pro"

    # Productivity
    "hazel"
    "keyboard-maestro"
    "launchbar"
    "loop"
    "soulver-cli"
    "thingsmacsandboxhelper"
    "tinycast"

    # System and hardware
    "istat-menus"
    "keyboardcleantool"
    "little-snitch"
    "mole-app"
    "omniwm"
    "onyx"
    "sandisk"
    "surge"
    "syntax-highlight"
    "tailscale-app"

    # Research
    "pdf-expert"
    "sage"
    "skim"
    "zotero"
  ];

  macbooks = [
    # Media and design
    "iina"
    "inkscape"

    # System and hardware
    "sf-symbols"

    # Productivity
    "hazeover"

    # Communication
    "discord"
    # "qq"
    "zoom"
  ];

  macbookProM3 = [
    # AI
    "llama-app"

    # Development
    "google-chrome"

    # System and hardware
    "8bitdo-firmware-updater"
    "display-pilot"
    "hhkb"

    # Games
    "openra"
  ];
in
{
  homebrew = {
    enable = true;
    enableFishIntegration = true;
    onActivation.cleanup = "uninstall";
    casks =
      allMacs
      ++ lib.optionals config.profiles.macbook.enable macbooks
      ++ lib.optionals (hostName == "macbook-pro-m3") macbookProM3;
  };
}

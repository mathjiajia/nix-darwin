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
    "raycast-agents"

    # Development
    "corretto@11" # for MATLAB
    "markedit"
    "orbstack"
    "orchard"
    # "rex-app"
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
    "darkline"
    "pdf-expert"
    "sage"
    "skim"
    "zotero"
  ];

  macbooks = [
    "discord"
    "hazeover"
    "iina"
    "inkscape"
    "sf-symbols"
    "zoom"
  ];

  macbookProM3 = [
    "8bitdo-firmware-updater"
    "display-pilot"
    "google-chrome"
    "hhkb"
    "llama-app"
    "openra"
    "vmpal"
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

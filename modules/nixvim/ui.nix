{ pkgs, ... }:
let
  theme = pkgs.vscode-extensions.pkief.material-icon-theme;
  icons =
    pkgs.runCommand "material-icon-theme-${theme.version}"
      {
        nativeBuildInputs = [
          pkgs.jq
          pkgs.librsvg
        ];
      }
      ''
        cd ${theme}/share/vscode/extensions/${theme.vscodeExtUniqueId}
        mkdir -p "$out"
        jq '.iconDefinitions[].iconPath |= (split("/")[-1] | sub("[.]svg$"; ".png"))' \
          dist/material-icons.json > "$out/icons.json"
        cd icons
        for icon in *.svg; do
          rsvg-convert -a -w 64 -h 64 "$icon" -o "$out/''${icon%.svg}.png"
        done
      '';
in
{
  performance.combinePlugins.pathsToLink = [ "/assets" ];

  extraFiles."plugin/statusline.lua".source = ./statusline.lua;

  extraPlugins = with pkgs.vimPlugins; [
    dropbar-nvim
    real-icons-nvim
  ];

  extraConfigLua = ''
    require("real-icons").setup({
      pack = "material-icon-theme",
      packs = { ["material-icon-theme"] = { type = "vscode", path = "${icons}", manifest = "icons.json" } },
      integrations = { snacks_picker = true },
    })
  '';
}

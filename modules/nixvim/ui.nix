{ pkgs, ... }:
let
  theme = pkgs.vscode-utils.extensionFromVscodeMarketplace {
    publisher = "vscode-icons-team";
    name = "vscode-icons";
    version = "13.0.0";
    hash = "sha256-DzjqQaepOV150spxK1kwAJQW+mCbmnf565AkcSUliYM=";
  };
  icons =
    pkgs.runCommand "vscode-icons-${theme.version}"
      {
        nativeBuildInputs = [
          pkgs.jq
          pkgs.librsvg
        ];
      }
      ''
        cd ${theme}/share/vscode/extensions/${theme.vscodeExtUniqueId}
        mkdir -p "$out"
        jq --slurpfile zed dist/src/vsicons-icon-theme-zed.json '
          def files($mode):
            first($zed[0].themes[] | select(.appearance == $mode))
            | {fileExtensions: .file_suffixes, fileNames: .file_stems};
          . + files("dark")
          | .light |= (map_values(objects) + files("light"))
          | .iconDefinitions |= map_values(select(.iconPath != ""))
          | .iconDefinitions[].iconPath |= (split("/")[-1] | sub("[.]svg$"; ".png"))
        ' dist/src/vsicons-icon-theme.json > "$out/icons.json"
        cd icons
        for icon in *.svg; do
          rsvg-convert -a -w 64 -h 64 "$icon" -o "$out/''${icon%.svg}.png"
        done
      '';
in
{
  extraFiles."plugin/statusline.lua".source = ./statusline.lua;
  performance.combinePlugins.pathsToLink = [ "/assets" ];

  extraPlugins = [
    pkgs.vimPlugins.dropbar-nvim
    (pkgs.vimUtils.buildVimPlugin {
      pname = "real-icons.nvim";
      version = "2026-10-14";
      src = pkgs.fetchFromGitHub {
        owner = "Mirsmog";
        repo = "real-icons.nvim";
        rev = "9c13a7a3f3072fbceb847c8db15e941b60ea666f";
        hash = "sha256-aeuW5DMUvJkmHkTFbezBgo4JlZuAoZrpT55V1TS6LQM=";
      };
    })
  ];

  extraConfigLua = ''
    local backend = vim.env.TERM_PROGRAM == "rex" and "kitty" or "auto"
    require("real-icons").setup({
      backend = #vim.api.nvim_list_uis() > 0 and backend or "disabled",
      pack = "vscode-icons",
      packs = {
        ["vscode-icons"] = { type = "vscode", path = "${icons}", manifest = "icons.json" },
      },
      integrations = { snacks_picker = true },
    })
  '';
}

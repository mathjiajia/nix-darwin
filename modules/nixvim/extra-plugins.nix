{ pkgs, ... }:
let
  # math-conceal-nvim = pkgs.vimUtils.buildVimPlugin {
  #   name = "math-conceal";
  #   version = "2026-11-20";
  #   src = pkgs.fetchFromGitHub {
  #     owner = "pxwg";
  #     repo = "math-conceal.nvim";
  #     rev = "de0ff1b75fcb53b9e078e8e78e600a20cb367654";
  #     hash = "sha256-UxsUpeVyYjOfAtmEkpl1xYrDE+Gk3Z1xeGYJfi1z2XI=";
  #   };
  # };
  # md-render-nvim = pkgs.vimUtils.buildVimPlugin {
  #   pname = "md-render";
  #   version = "2026-11-26";
  #   src = pkgs.fetchFromGitHub {
  #     owner = "delphinus";
  #     repo = "md-render.nvim";
  #     rev = "v3.15.0";
  #     hash = "sha256-gnvMBMqd9EHRXa+2e5Vt5C98zwQE2jNMXTgrgE+TJbI=";
  #   };
  # };
  # scry-nvim = pkgs.vimUtils.buildVimPlugin {
  #   pname = "scry";
  #   version = "0.0.0";
  #   src = pkgs.fetchFromCodeberg {
  #     owner = "vi6jm";
  #     repo = "scry.nvim";
  #     rev = "b643f304751cad6ed9550ddb1b0100e0452b1e6e";
  #     hash = "sha256-riai1B5dtQt661mtXXerExIxgiatfOminUXeH6ksiAA=";
  #   };
  # };
  nvim-latex-conceal = pkgs.vimUtils.buildVimPlugin {
    pname = "latex-conceal";
    version = "2026-12-14";
    src = pkgs.fetchFromGitHub {
      owner = "mathjiajia";
      repo = "nvim-latex-conceal";
      rev = "b99cd63f3cda5d8f2b4f78e9dec344560889cd92";
      hash = "sha256-jmhv/OW0CXv/Svoe38EXLmPD/FCv2VSlkCgyBwc2HCQ=";
    };
  };
  nvim-math-snippets = pkgs.vimUtils.buildVimPlugin {
    pname = "math-snippets";
    version = "2026-12-14";
    src = pkgs.fetchFromGitHub {
      owner = "mathjiajia";
      repo = "nvim-math-snippets";
      rev = "9fa0d1c1ea02fd97b54a7f805cc7081386d24af3";
      hash = "sha256-uQsIb7wLOjwOSdcDy0L4v7PDKbk79DsTXYnUGPNqC54=";
    };
    nvimSkipModules = [
      "math-snippets.conditions"
      "math-snippets.latex"
    ];
  };
in
{
  extraPlugins = [
    # math-conceal-nvim
    # md-render-nvim
    # scry-nvim
    nvim-latex-conceal
    nvim-math-snippets
  ];

  # Puts a local scry.nvim checkout first on the runtime path for testing. Edits to it take effect when Neovim next starts.
  # extraConfigLuaPre = ''
  #   local scry = vim.fn.expand("~/Projects/scry.nvim")
  #   if vim.uv.fs_stat(scry) then
  #   	vim.opt.runtimepath:prepend(scry)
  #   end
  # '';

  # plugins = {
  #   lean = {
  #     enable = true;
  #     settings.mappings = true;
  #   };
  # };
}

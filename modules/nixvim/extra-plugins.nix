{ pkgs, ... }:
{
  extraPlugins = with pkgs.vimPlugins; [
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

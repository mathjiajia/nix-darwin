{
  globals = {
    loaded_gzip = 1;
    loaded_matchit = 1;
    loaded_matchparen = 1;
    loaded_netrw = 1;
    loaded_netrwPlugin = 1;
    loaded_remote_plugins = 1;
    loaded_shada_plugin = 1;
    loaded_spellfile_plugin = 1;
    loaded_tarPlugin = 1;
    loaded_tutor_mode_plugin = 1;
    loaded_zip = 1;
    loaded_zipPlugin = 1;

    mapleader = " ";
    tex_flavor = "latex";
  };

  clipboard.register = "unnamedplus";

  extraConfigLuaPre = ''
    if vim.env.REX_BLOCK then
      local function osc52_and_pbcopy(reg)
        local osc52_copy = require("vim.ui.clipboard.osc52").copy(reg)
        return function(lines)
          osc52_copy(lines)
          vim.system({ "pbcopy" }, { stdin = table.concat(lines, "\n") }):wait()
        end
      end

      vim.g.clipboard = {
        name = "osc52+pbcopy",
        copy = { ["+"] = osc52_and_pbcopy("+"), ["*"] = osc52_and_pbcopy("*") },
        paste = { ["+"] = { "pbpaste" }, ["*"] = { "pbpaste" } },
      }
    end
  '';

  opts = {
    linebreak = true;
    pumborder = "rounded";
    winborder = "rounded";
    tabstop = 2;
    shiftwidth = 2;
    softtabstop = 2;
    spelllang = "en_gb";

    relativenumber = true;
    number = true;
    signcolumn = "yes";

    # One status line for all windows.
    laststatus = 3;
    cmdheight = 0;

    # The status line shows the mode.
    showmode = false;

    breakindent = true;
    undofile = true;

    # Searches ignore case unless the pattern has a capital letter or \C.
    ignorecase = true;
    smartcase = true;

    updatetime = 250;
    # timeout = false;
    # timeoutlen = 300;

    splitbelow = true;
    splitright = true;

    list = true;
    listchars = {
      tab = "▸ ";
      trail = "·";
      nbsp = "␣";
    };

    # Preview :substitute while typing, with off-screen matches in a split.
    inccommand = "split";

    # cursorline = true;
    # cursorlineopt = "number";

    # Keep the cursor line in the middle of the window.
    scrolloff = 999;

    # Open every fold.
    foldlevel = 99;
    foldlevelstart = 99;
    # foldmethod = "expr";
    # foldexpr.__raw = "vim.treesitter.foldexpr";
    fillchars = {
      eob = " ";
      fold = " ";
      foldopen = "";
      foldsep = " ";
      foldclose = "";
    };
  };
}

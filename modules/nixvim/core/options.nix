{
  globals = {
    loaded_gzip = 1;
    loaded_matchit = 1;
    loaded_matchparen = 1;
    loaded_netrwPlugin = 1;
    loaded_nvim_dir_plugin = 1;
    loaded_remote_plugins = 1;
    loaded_tarPlugin = 1;
    loaded_tutor_mode_plugin = 1;

    mapleader = " ";
    tex_flavor = "latex";
  };

  clipboard.register = "unnamedplus";
  extraConfigLuaPre = ''if vim.env.REX_BLOCK then vim.g.clipboard = "osc52" end'';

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

    laststatus = 3;
    cmdheight = 0;

    showmode = false;

    breakindent = true;
    undofile = true;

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

    inccommand = "split";

    # cursorline = true;
    # cursorlineopt = "number";

    scrolloff = 999;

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

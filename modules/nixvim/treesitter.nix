{
  plugins.treesitter = {
    enable = true;
    indent.enable = true;
    folding.enable = true;
    luaConfig.post = ''
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("deferred_treesitter_highlight", { clear = true }),
        callback = function(args)
          local buf = args.buf
          local filetype = vim.bo[buf].filetype
          local lang = vim.treesitter.language.get_lang(filetype)
          if
            not (lang and vim.treesitter.language.add(lang))
            or #vim.treesitter.query.get_files(lang, "highlights") == 0
          then
            return
          end

          vim.schedule(function() -- Runs after the first screen update, so it doesn't delay opening the file.
            if
              vim.api.nvim_buf_is_valid(buf)
              and vim.bo[buf].filetype == filetype
              and not vim.treesitter.highlighter.active[buf]
            then
              vim.treesitter.start(buf, lang)
            end
          end)

          -- Until Treesitter starts, load no regex syntax and spell-check no words outside @spell regions.
          vim.b[buf].ts_highlight = true
          local undo = ("call v:lua.vim.treesitter.stop(%d) | unlet! b:ts_highlight"):format(buf)
          if not vim.bo[buf].spelloptions:find("noplainbuffer", 1, true) then
            vim.cmd.setlocal("spelloptions+=noplainbuffer")
            undo = undo .. " | setlocal spelloptions-=noplainbuffer" -- Must run after stop, because stop restores spelloptions.
          end
          vim.b[buf].undo_ftplugin = (vim.b[buf].undo_ftplugin and vim.b[buf].undo_ftplugin .. " | " or "") .. undo
        end,
      })
    '';
  };
}

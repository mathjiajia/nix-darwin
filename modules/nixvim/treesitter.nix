{ lib, config, ... }:
{
  plugins.treesitter = {
    enable = true;
    grammarPackages = with config.plugins.treesitter.package.builtGrammars; [
      bash
      bibtex
      c
      comment
      cpp
      css
      diff
      fish
      gitcommit
      gitignore
      html
      javascript
      json
      latex
      lua
      luap
      make
      markdown
      markdown_inline
      matlab
      nix
      python
      query
      r
      regex
      rust
      scheme
      swift
      toml
      typst
      vim
      vimdoc
      yaml
      zsh
    ];
    luaConfig.content = lib.mkForce ''
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("nixvim_treesitter", { clear = true }),
        callback = function(args)
          local buf = args.buf
          local filetype = vim.bo[buf].filetype
          local lang = vim.treesitter.language.get_lang(filetype)
          if not (lang and vim.treesitter.language.add(lang)) then
            return
          end

          -- FileType only needs to know whether a query exists. Tree-sitter
          -- reads its modelines and resolves inheritance when it loads the query.
          local function has_query(query_name)
            local path = ("queries/%s/%s.scm"):format(lang, query_name)
            return vim.api.nvim_get_runtime_file(path, false)[1] ~= nil
          end

          local function add_undo_ftplugin(command)
            vim.b.undo_ftplugin = (vim.b.undo_ftplugin and vim.b.undo_ftplugin .. " | " or "") .. command
          end

          local function add_spelloption(option)
            local options = vim.split(vim.bo[buf].spelloptions, ",", { plain = true, trimempty = true })
            if vim.tbl_contains(options, option) then
              return false
            end
            table.insert(options, option)
            vim.bo[buf].spelloptions = table.concat(options, ",")
            return true
          end

          if has_query("highlights") then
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
            local added_noplainbuffer = add_spelloption("noplainbuffer")
            add_undo_ftplugin(("call v:lua.vim.treesitter.stop(%d) | unlet! b:ts_highlight"):format(buf))
            if added_noplainbuffer then
              add_undo_ftplugin("setlocal spelloptions-=noplainbuffer") -- Must run after stop, because stop restores spelloptions.
            end
          end

          if has_query("indents") then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            add_undo_ftplugin('setlocal indentexpr<')
          end

          if has_query("folds") then
            vim.wo[0][0].foldmethod = "expr"
            vim.wo[0][0].foldexpr = vim.treesitter.foldexpr
            add_undo_ftplugin("setlocal foldexpr< foldmethod<")
          end
        end,
      })
    '';
  };
}

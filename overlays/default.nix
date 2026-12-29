final: prev: {
  lazygit = prev.lazygit.overrideAttrs (
    finalAttrs: old: {
      version = "0.69.0";
      src = old.src.override {
        tag = "v${finalAttrs.version}";
        hash = "sha256-/Q3rI0vrPCjG4s8tEGkwrOjGQ/816LqpPdVGRKhTEV8=";
      };

      # Use Latte's red/green in light terminals and Bamboo's DiffDelete/DiffAdd in dark ones.
      postPatch = ''
        substituteInPlace pkg/diff_renderer/palette.go \
          --replace-fail 'bg("#ff0000", 0.27)' 'bg("#d20f39", 0.17)' \
          --replace-fail 'bg("#ff0000", 0.45)' 'bg("#d20f39", 0.26)' \
          --replace-fail 'bg("#00ff00", 0.27)' 'bg("#40a02b", 0.22)' \
          --replace-fail 'bg("#00f000", 0.7)' 'bg("#40a02b", 0.42)' \
          --replace-fail 'bg("#800000", 0.75)' 'bg("#893f45", 0.7)' \
          --replace-fail 'bg("#d01818", 0.8)' 'bg("#893f45", 1.0)' \
          --replace-fail 'bg("#005000", 0.75)' 'bg("#40531b", 0.7)' \
          --replace-fail 'bg("#149014", 0.8)' 'bg("#40531b", 1.0)'
      '';
    }
  );

  # NixOS/nixpkgs#567008
  lldb = prev.lldb.overrideAttrs (
    old:
    final.lib.optionalAttrs (!(builtins.elem final.darwin.sigtool old.nativeBuildInputs)) {
      nativeBuildInputs = old.nativeBuildInputs ++ [ final.darwin.sigtool ];
      cmakeFlags = old.cmakeFlags ++ [ (final.lib.cmakeFeature "CMAKE_CODESIGN" "codesign") ];
    }
  );

  vimPlugins = prev.vimPlugins.extend (
    _: prevVim: {
      conform-nvim = prevVim.conform-nvim.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + "mv $out/doc/{recipes.md,conform-nvim_recipes.md}";
      });

      overseer-nvim = prevVim.overseer-nvim.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + "mv $out/doc/{recipes.md,overseer-nvim_recipes.md}";
      });

      dropbar-nvim = prevVim.dropbar-nvim.overrideAttrs {
        postPatch = ''
          substituteInPlace lua/dropbar/configs.lua --replace-fail $'\nreturn M\n' '
          for key, category in pairs({ dir_icon = "directory", file_icon = "file" }) do
            M.opts.icons.kinds[key] = function(path)
              local icon, hl = require("real-icons").get(category, path)
              return icon .. " ", hl
            end
          end

          return M
          '
        '';
      };

      luasnip = prevVim.luasnip.overrideAttrs {
        src = final.fetchFromGitHub {
          owner = "L3MON4D3";
          repo = "LuaSnip";
          rev = "8f449f085441b134cc7c14f7b4cb55b881f6871a";
          hash = "sha256-j4Y8VweQeHlj4XvnR5gcbYkJDD6kE4CvPQbb82gFegM=";
        };
      };

      snacks-nvim = prevVim.snacks-nvim.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace lua/snacks/image/terminal.lua \
            --replace-fail 'local environments = {' \
            'local environments = {
            { name = "rex", terminal = "rex", supported = true, placeholders = true },'
        '';
        postInstall = (old.postInstall or "") + ''
          mkdir $out/after
          mv $out/{queries,after/queries}
        '';
      });

      # fff-nvim = prevVim.fff-nvim.overrideAttrs (old: {
      #   postPatch = old.postPatch + ''
      #     substituteInPlace lua/fff/file_picker/icons.lua \
      #       --replace-fail "'mini.icons'" "'real-icons'"
      #     substituteInPlace lua/fff/picker_ui/file_renderer.lua \
      #       --replace-fail "is_current_file and 'Comment' or icon_hl_group" "icon_hl_group" \
      #       --replace-fail "end_col = vim.fn.strdisplaywidth(icon)" "end_col = #icon, priority = 110"
      #   '';
      # });
    }
  );
}

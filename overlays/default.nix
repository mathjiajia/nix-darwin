final: prev: {
  # jesseduffield/lazygit#6440
  lazygit = prev.lazygit.overrideAttrs (old: {
    version = "0.69.0-unstable-2026-12-29";
    src = old.src.override {
      tag = null;
      rev = "857be9d543afb7f2db9e8c6c97fa2dbb25f242ed";
      hash = "sha256-l4gq5CG2SZ6i+YWgQdsLCLx1W41HP5bexQ2NLwDcyj4=";
    };
  });

  vimPlugins = prev.vimPlugins.extend (
    _: prevVim: {
      # blink.cmp v2, pinned to the revision tested by blink-ripgrep 2.2.9.
      blink-cmp = prevVim.blink-cmp.overrideAttrs (
        finalAttrs: old:
        let
          blink-fuzzy-lib = old.passthru.blink-fuzzy-lib.overrideAttrs {
            inherit (finalAttrs) src version;
            cargoHash = "sha256-W1itx0EY4nuPqKyKOlvdGwQH9bm5uh4Vui/gxWEBEDM=";
          };
        in
        {
          version = "2.0.0-pre-2026-12-22";
          name = "vimplugin-${old.pname}-${finalAttrs.version}";
          src = old.src.override {
            tag = null;
            rev = "450825b13c2a0053ce045c7401593e55343aa8db";
            hash = "sha256-dgeeeDuXPHHpDy46YvZ/eCHuekHmWZsOr9YDlTdTQiY=";
          };
          dependencies = [ prevVim.blink-lib ];
          preInstall = ''
            mkdir -p lib
            ln -s ${blink-fuzzy-lib}/lib/libblink_cmp_fuzzy.* lib/
          '';
          passthru = old.passthru // {
            inherit blink-fuzzy-lib;
          };
        }
      );

      blink-ripgrep-nvim = prevVim.blink-ripgrep-nvim.overrideAttrs (
        finalAttrs: old: {
          version = "2.2.9";
          name = "vimplugin-${old.pname}-${finalAttrs.version}";
          src = old.src.override {
            tag = "v${finalAttrs.version}";
            hash = "sha256-ZgIpDjdqRr9bupPA0JnMo33bdgxRbHOjME6BT4wY6xk=";
          };
        }
      );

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

      # L3MON4D3/LuaSnip#1461
      luasnip = prevVim.luasnip.overrideAttrs {
        src = final.fetchFromGitHub {
          owner = "L3MON4D3";
          repo = "LuaSnip";
          rev = "bd2f80afae3c555c3bbd293f9d00c93ebd88eb19";
          hash = "sha256-fwB3zy6z0LY9XFMT2WBiOBNgPq5BvX2psIj3iEj/w9w=";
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

      # math-conceal-nvim = final.vimUtils.buildVimPlugin {
      #   name = "math-conceal";
      #   version = "2026-11-20";
      #   src = final.fetchFromGitHub {
      #     owner = "pxwg";
      #     repo = "math-conceal.nvim";
      #     rev = "de0ff1b75fcb53b9e078e8e78e600a20cb367654";
      #     hash = "sha256-UxsUpeVyYjOfAtmEkpl1xYrDE+Gk3Z1xeGYJfi1z2XI=";
      #   };
      # };

      # md-render-nvim = final.vimUtils.buildVimPlugin {
      #   pname = "md-render";
      #   version = "2026-12-28";
      #   src = final.fetchFromGitHub {
      #     owner = "delphinus";
      #     repo = "md-render.nvim";
      #     rev = "v3.18.2";
      #     hash = "sha256-kIwX3bsurF0uVvf/JEifJzhnHtPf/gkPLZt5VVNzzLg=";
      #   };
      # };

      # scry-nvim = final.vimUtils.buildVimPlugin {
      #   pname = "scry";
      #   version = "0.0.0";
      #   src = final.fetchFromCodeberg {
      #     owner = "vi6jm";
      #     repo = "scry.nvim";
      #     rev = "b643f304751cad6ed9550ddb1b0100e0452b1e6e";
      #     hash = "sha256-riai1B5dtQt661mtXXerExIxgiatfOminUXeH6ksiAA=";
      #   };
      # };

      nvim-latex-conceal = final.vimUtils.buildVimPlugin {
        pname = "latex-conceal";
        version = "2026-12-31";
        src = final.fetchFromGitHub {
          owner = "mathjiajia";
          repo = "nvim-latex-conceal";
          rev = "8128f79a271b0ec67ed0b14b7e97b21ebe86585e";
          hash = "sha256-VoT6xqeO1kM9kFdsZHkIHJQ8zjEdyVmgINUxEMpnqQE=";
        };
      };

      nvim-math-snippets = final.vimUtils.buildVimPlugin {
        pname = "math-snippets";
        version = "2026-12-14";
        src = final.fetchFromGitHub {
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

      # Mirsmog/real-icons.nvim#8
      real-icons-nvim = final.vimUtils.buildVimPlugin {
        pname = "real-icons.nvim";
        version = "2026-12-31";
        src = final.fetchFromGitHub {
          owner = "Mirsmog";
          repo = "real-icons.nvim";
          rev = "ff82722e2c7529669130bb4dc06d619e50ef9154";
          hash = "sha256-16YZEsr1BicmAkIbbe1E6ETf+480iGUvhfNklKQopeo=";
        };
      };
    }
  );
}

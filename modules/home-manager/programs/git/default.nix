{ lib, pkgs, ... }:
let
  diffPager = pkgs.writeShellScript "git-diff-leaf" ''
    set -eu
    patch=$(mktemp)
    trap 'rm -f "$patch"' EXIT
    # Git sends ANSI colors to pagers; Leaf needs a plain patch and a TTY.
    ${lib.getExe pkgs.gnused} -E 's/\x1b\[[0-9;]*m//g' > "$patch"
    [ -s "$patch" ] || exit 0
    if grep -q '^diff --' "$patch" && command -v leaf >/dev/null; then
      leaf diff --patch "$patch" </dev/tty
    else
      cat "$patch"
    fi
  '';
  commitMessage = pkgs.writeShellScript "lazygit-commit-message" (
    builtins.readFile ./lazygit-commit-message.sh
  );
in
{
  programs.git = {
    enable = true;
    package = null;
    settings = {
      core.editor = "nvim";
      pager.diff = toString diffPager;
      user = {
        email = "mathjiajia@outlook.com";
        name = "Jia Jia";
      };
      fetch.prune = true;
      github.user = "mathjiajia";
      log.date = "iso";
      merge.conflictstyle = "zdiff3";
      pull.rebase = true;
      push.autoSetupRemote = true;
      rebase.autoStash = true;
    };
    ignores = lib.splitString "\n" (builtins.readFile ./global.gitignore);
  };

  programs.lazygit = {
    enable = true;
    package = pkgs.lazygit.overrideAttrs (
      finalAttrs: _: {
        version = "0.69.0";
        src = pkgs.fetchFromGitHub {
          owner = "jesseduffield";
          repo = "lazygit";
          tag = "v${finalAttrs.version}";
          hash = "sha256-/Q3rI0vrPCjG4s8tEGkwrOjGQ/816LqpPdVGRKhTEV8=";
        };

        # The builtin renderer hardcodes its light and dark diff backgrounds.
        # Use GitHub's line and word highlights without tinting them a second time.
        postPatch = ''
          substituteInPlace pkg/diff_renderer/palette.go \
            --replace-fail 'bg("#ff0000", 0.27)' 'bg("#ffebe9", 1.0)' \
            --replace-fail 'bg("#ff0000", 0.45)' 'bg("#ffcecb", 1.0)' \
            --replace-fail 'bg("#00ff00", 0.27)' 'bg("#dafbe1", 1.0)' \
            --replace-fail 'bg("#00f000", 0.7)' 'bg("#aceebb", 1.0)' \
            --replace-fail 'bg("#800000", 0.75)' 'bg("#3d1f28", 1.0)' \
            --replace-fail 'bg("#d01818", 0.8)' 'bg("#67252d", 1.0)' \
            --replace-fail 'bg("#005000", 0.75)' 'bg("#12261e", 1.0)' \
            --replace-fail 'bg("#149014", 0.8)' 'bg("#1b4721", 1.0)'
        '';
      }
    );
    settings = {
      customCommands = [
        {
          key = "C";
          context = "files";
          description = "Generate commit message";
          # command = toString commitMessage;
          command = "${commitMessage} openai";
          output = "terminal";
        }
      ];
      git.diffRenderers = [
        {
          type = "builtin";
          lineNumbers = true;
        }
      ];
      gui = {
        colorScheme = "auto";
        nerdFontsVersion = "3";
        sidePanelWidth = 0.25;
        tabWidth = 2;
      };
    };
  };

  programs.fish.shellAbbrs = {
    gd = "git diff";
    gP = "git push";
    gp = "git pull";
  };
}

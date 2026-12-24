{ lib, pkgs, ... }:
let
  globalGitignore = builtins.fetchurl {
    name = "global.gitignore";
    url = "https://www.toptal.com/developers/gitignore/api/lua,latex,macos,swift,python,visualstudiocode";
    sha256 = "sha256-1Qp/mvsuPFRjVzdlfYG27CsozLGkWipJk3gbmdGBZjw=";
  };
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
      diff.tool = "hunk";
      difftool = {
        hunk.cmd = ''${lib.getExe pkgs.hunk} difftool "$LOCAL" "$REMOTE" "$MERGED"'';
        prompt = false;
      };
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
    ignores = lib.splitString "\n" (builtins.readFile globalGitignore);
  };

  programs.lazygit = {
    enable = true;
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
        { command = "${lib.getExe pkgs.hunk} pager --theme=github-{{colorScheme}}-default"; }
      ];
      gui = {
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

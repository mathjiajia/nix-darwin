{ lib, pkgs, ... }:
let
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
        nerdFontsVersion = "3";
        sidePanelWidth = 0.25;
        tabWidth = 2;
        # Claude Code's diff backgrounds
        lightTheme.diffColors = {
          deletedLine.bg = "#ffdcdc";
          deletedWords.bg = "#ffc7c7";
          addedLine.bg = "#dcffdc";
          addedWords.bg = "#b2ffb2";
        };
        # Bamboo's DiffDelete/DiffAdd, dimmed for whole lines
        darkTheme.diffColors = {
          deletedLine.bg = "#643137";
          deletedWords.bg = "#893f45";
          addedLine.bg = "#313f1a";
          addedWords.bg = "#40531b";
        };
      };
    };
  };

  programs.fish.shellAbbrs = {
    gd = "git diff";
    gP = "git push";
    gp = "git pull";
  };
}

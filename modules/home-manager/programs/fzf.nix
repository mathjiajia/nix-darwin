{ lib, pkgs, ... }: {
  programs.fzf = {
    enable = true;
    changeDirWidget = {
      command = "${lib.getExe pkgs.fd} --type d";
      options = [ "--preview '${lib.getExe pkgs.eza} -T {} | head -200'" ];
    };
    defaultCommand = "${lib.getExe pkgs.fd} --type f";
    defaultOptions = [
      "--border"
      "--layout=reverse"
      "--color=base16"
    ];
    fileWidget = {
      command = "${lib.getExe pkgs.fd} --type f --follow";
      options = [
        "--preview '${lib.getExe pkgs.bat} --style=numbers --color=always --paging=never --line-range=:500 -- {}'"
        "--preview-window=right,60%"
        "--preview2 'git --no-pager --literal-pathspecs log -20 --oneline --color=always -- {} 2>/dev/null'"
        "--preview2-window=30%"
        "--bind=ctrl-/:toggle-preview,ctrl-g:toggle-preview2"
      ];
    };
    historyWidget.command = "";
  };
}

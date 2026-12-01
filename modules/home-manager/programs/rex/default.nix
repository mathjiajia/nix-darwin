{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  files = [
    "floats.lua"
    "agents.lua"
    "codex-resume.sh"
    # "ui_bridge.lua"
    ".emmyrc.json"
  ];
  rexProjects = pkgs.fetchFromGitHub {
    owner = "almonk";
    repo = "rex-projects";
    rev = "0838ed4579afa30048c5efdde2171f6a43d637de";
    hash = "sha256-cm4fUpIu5HSuA230iIVL+TTRX3rL49guJhfBaiakp4E=";
  };

  # Rex.app installs and updates this CLI.
  rex = "${config.home.homeDirectory}/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex";

  edit = lib.getExe (
    pkgs.writeShellApplication {
      name = "rex-edit";
      runtimeInputs = [ pkgs.jq ];
      text = builtins.readFile ./edit.sh;
    }
  );
in
{
  imports = [ inputs.rex.homeManagerModules.default ];

  programs.rex = {
    enable = true;
    package = null;
    config = ./init.lua;
  };

  xdg.configFile = {
    "rex/projects.lua".source = "${rexProjects}/projects.lua";
    "fish/completions/rex.fish".text = # fish
      ''
        rex completion fish | source
      '';
  }
  // lib.listToAttrs (map (f: lib.nameValuePair "rex/${f}" { source = ./. + "/${f}"; }) files);

  # When the Yazi float exits, float_cd writes its last directory to a file
  # and sends SIGWINCH to fish. The handler changes directory and preserves
  # any text at the prompt. Fish must load the handler before the signal arrives.
  programs.fish.interactiveShellInit =
    # fish
    ''
      function __rex_float_cd --on-signal SIGWINCH
        set -l file $HOME/.cache/rex/float-cd.$fish_pid
        test -r $file; or return
        read --null --local dir <$file
        rm -f $file
        test -n "$dir"; and builtin cd -- $dir; and commandline -f repaint
      end
    '';

  # From a floating lazygit or Yazi, rex-edit opens files in the Neovim of the
  # pane under the float, or in a new Neovim pane. Otherwise it starts Neovim in
  # the terminal running lazygit or Yazi.
  # Git opens commit messages in the terminal and waits for its editor to exit.
  programs.lazygit.settings.os = {
    edit = "${edit} -- {{filename}}";
    editAtLine = "${edit} +{{line}} -- {{filename}}";
    openDirInEditor = "${edit} -- {{dir}}";
    editInTerminal = true;
  };
  programs.yazi.settings.opener.edit = [
    {
      run = "${edit} %s";
      desc = "Neovim";
      block = true;
      for = "unix";
    }
  ];

  # Rex needs a reload to pick up changes to the Lua modules that init.lua imports.
  home.activation.rexReload =
    lib.hm.dag.entryAfter [ "linkGeneration" ]
      # sh
      ''
        rex=${lib.escapeShellArg rex}
        if [[ -x $rex ]] && "$rex" --autostart=false server status >/dev/null 2>&1; then
          run "$rex" --autostart=false config reload
        fi
      '';
}

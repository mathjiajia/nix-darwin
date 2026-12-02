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
    ".emmyrc.json"
    "codex-resume.sh"
  ];
  rexProjects = pkgs.fetchFromGitHub {
    owner = "almonk";
    repo = "rex-projects";
    rev = "0838ed4579afa30048c5efdde2171f6a43d637de";
    hash = "sha256-cm4fUpIu5HSuA230iIVL+TTRX3rL49guJhfBaiakp4E=";
  };

  rexAppCli = "${config.home.homeDirectory}/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex";

  rexEdit = lib.getExe (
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

  programs.lazygit.settings.os = {
    edit = "${rexEdit} -- {{filename}}";
    editAtLine = "${rexEdit} +{{line}} -- {{filename}}";
    openDirInEditor = "${rexEdit} -- {{dir}}";
    editInTerminal = true; # rex-edit may start Neovim in lazygit's terminal
  };
  programs.yazi.settings.opener.edit = [
    {
      run = "${rexEdit} %s";
      desc = "Neovim";
      block = true;
      for = "unix";
    }
  ];

  # Rex needs a reload to pick up changes to the Lua modules that init.lua imports.
  # Activation has its own PATH, so it calls the CLI inside Rex.app.
  home.activation.rexReload =
    lib.hm.dag.entryAfter [ "linkGeneration" ]
      # sh
      ''
        rex=${lib.escapeShellArg rexAppCli}
        if [[ -x $rex ]] && "$rex" --autostart=false server status >/dev/null 2>&1; then
          run "$rex" --autostart=false config reload
        fi
      '';
}

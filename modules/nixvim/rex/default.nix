{
  extraFiles = {
    "plugin/rex-agent.lua".source = ./agent.lua;
    "plugin/rex-resume.lua".source = ./resume.lua;
    # agent.lua runs these scripts with rex do. Rex's Lua can't run Neovim's bytecode.
    # Nixvim byte-compiles a single .lua file, but not the files in a folder.
    "rex".source = ./scripts;
  };
}

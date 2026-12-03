{
  extraFiles = {
    "plugin/rex-agent.lua".source = ./agent.lua;
    "rex".source = ./scripts; # Rex's Lua can't run Neovim's bytecode.
  };
}

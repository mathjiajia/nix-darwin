-- Home Manager installs this file from modules/home-manager/programs/rex in /etc/nix-darwin.

rex.bind("cmd+`", "client.visibility.toggle")
rex.bind("ctrl+`", "client.quick_terminal.toggle")

require("floats")
rex.bind("ctrl+cmd+g", "toggle_lazygit")
rex.bind("ctrl+cmd+y", "toggle_yazi")
rex.bind("ctrl+cmd+b", "toggle_btop")
rex.bind("ctrl+cmd+e", "toggle_files")

require("projects")

-- >>> leaf >>>
dofile("/Users/jia/.config/rex/plugins/leaf/init.lua").setup({ bin = { "/Users/jia/.local/bin/leaf" } })
-- <<< leaf <<<

-- Home Manager installs this file from modules/home-manager/programs/rex in /etc/nix-darwin.

rex.bind("cmd+`", "client.visibility.toggle")
rex.bind("ctrl+`", "client.quick_terminal.toggle")

-- Toggles for floating lazygit, Yazi and btop terminals.
require("floats")
rex.bind("ctrl+cmd+g", "toggle_lazygit")
rex.bind("ctrl+cmd+y", "toggle_yazi")
rex.bind("ctrl+cmd+b", "toggle_btop")

-- Neovim calls agent_send to paste text into the agent in another pane.
require("agents")

require("projects")

rex.set("resume.trust.nvim", {
	command = { "nvim", "-S", rex.match.under("~/.local/state/nvim/sessions") }
})

-- require("ui_bridge") -- stored with Neovim's rex-ui

-- >>> leaf >>>
dofile("/Users/jia/.config/rex/plugins/leaf/init.lua").setup({ bin = { "/Users/jia/.local/bin/leaf" } })
-- <<< leaf <<<

set autochdir

lua << EOF
local map = vim.keymap.set

map({ "n", "i", "v" }, "<D-s>", "<Cmd>write<CR>", { desc = "Save" })
map("v", "<D-c>", [["+y]], { silent = true, desc = "Copy" })
map({ "n", "i", "v", "c", "t" }, "<D-v>", function() vim.api.nvim_paste(vim.fn.getreg("+"), true, -1) end, { silent = true, desc = "Paste" })

vim.g.neovide_window_blurred = true
vim.g.neovide_opacity = 0.8
vim.g.neovide_normal_opacity = 0.8

vim.g.neovide_floating_corner_radius = 0.2
vim.g.neovide_light_angle_degrees = 15

vim.g.neovide_progress_bar_height = 5.0
vim.g.neovide_progress_bar_animation_speed = 200.0
vim.g.neovide_progress_bar_hide_delay = 0.2

vim.g.neovide_hide_mouse_when_typing = true
vim.g.neovide_input_macos_option_key_is_meta = "only_left"

vim.g.neovide_cursor_smooth_blink = true
vim.g.neovide_cursor_vfx_mode = "railgun"
vim.g.neovide_cursor_animation_length = 0.1
vim.g.neovide_cursor_trail_size = 0.5
EOF

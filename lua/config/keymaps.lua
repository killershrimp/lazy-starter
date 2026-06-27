-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

vim.keymap.set("n", "<leader>cce", "<cmd>Copilot enable<CR>", { desc = "Enable Copilot" })
vim.keymap.set("n", "<leader>ccd", "<cmd>Copilot disable<CR>", { desc = "Disable Copilot" })

-- run last command easily
local def_opts = { silent = false, noremap = true }
vim.keymap.set({ "n", "v" }, "<CR>", ":<up>", def_opts)

-- for shitty macos terminal
vim.keymap.set({ "n", "t" }, "<C-_>", "<cmd>ToggleTerm<cr>")

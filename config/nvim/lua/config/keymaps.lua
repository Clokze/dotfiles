-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here (LazyVim already binds <A-j/k> line-move,
-- <Esc> clear-search, window/buffer nav, etc. — don't duplicate those).

local map = vim.keymap.set

-- Move visually-selected lines up/down, keeping the selection + reindenting
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Keep the cursor centered when jumping through search matches / half-pages
map("n", "n", "nzzzv", { desc = "Next search result (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev search result (centered)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half-page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half-page up (centered)" })

-- Paste over a selection without clobbering the unnamed register
map("x", "<leader>p", [["_dP]], { desc = "Paste (keep register)" })

-- Yank to the system clipboard explicitly (clipboard=unnamedplus already does
-- this by default, but <leader>y is handy for muscle memory across machines)
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })

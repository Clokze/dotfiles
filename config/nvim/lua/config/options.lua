-- General settings
-- (LazyVim already sets number/relativenumber, scrolloff=4, splitbelow/right,
-- termguicolors, etc. — only add what it doesn't, or what differs.)
vim.opt.clipboard = "unnamedplus"
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.updatetime = 250
vim.wo.signcolumn = "yes"
vim.o.completeopt = "menuone,noselect"
vim.o.conceallevel = 2
vim.g.mapleader = "\\"
vim.g.maplocalleader = "\\"

-- Editing / UX
vim.o.scrolloff = 8 -- keep more context above/below the cursor
vim.o.confirm = true -- prompt to save instead of failing on :q with unsaved changes
vim.opt.timeoutlen = 400 -- snappier which-key / mapped-sequence timeout

-- language server settings
vim.g.lazyvim_rust_diagnostics = "rust-analyzer"
vim.g.lazyvim_python_lsp = "pyright"

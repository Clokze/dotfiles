-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- (LazyVim already provides highlight-on-yank, cursor-restore, auto-create-dir,
-- checktime, resize-splits, etc. — only add what it doesn't.)

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Trim trailing whitespace on save, except where it's significant.
-- (Belt-and-suspenders alongside LSP/conform format-on-save: this catches
--  filetypes with no formatter configured.)
autocmd("BufWritePre", {
  group = augroup("trim_trailing_whitespace", { clear = true }),
  pattern = "*",
  callback = function(ev)
    if vim.tbl_contains({ "markdown", "diff", "gitcommit" }, vim.bo[ev.buf].filetype) then
      return
    end
    local view = vim.fn.winsaveview()
    vim.cmd([[silent! keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

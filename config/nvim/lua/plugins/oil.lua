-- oil.nvim: edit the filesystem like a normal buffer — rename/move/delete files
-- with ordinary vim edits, then :w to apply. `-` opens the parent directory.
-- Complements neo-tree (tree view) with a fast buffer-based file-ops workflow.
return {
  "stevearc/oil.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  lazy = false, -- oil should own directory buffers from startup
  opts = {
    view_options = { show_hidden = true },
  },
  keys = {
    { "-", "<cmd>Oil<cr>", desc = "Open parent directory (oil)" },
  },
}

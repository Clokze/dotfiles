-- Label our custom <leader> prefixes in the which-key popup so the menu reads
-- cleanly (LazyVim already groups its own; these are the ones we added).
return {
  "folke/which-key.nvim",
  opts = {
    spec = {
      { "<leader>c", group = "claude/code" },
      { "<leader>h", group = "harpoon" },
      -- (<leader>t test, <leader>d debug groups come from the test/dap extras)
    },
  },
}

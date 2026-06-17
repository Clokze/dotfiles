-- Sticky context: pins the enclosing function/class/block to the top of the
-- window while you scroll through its body.
return {
  "nvim-treesitter/nvim-treesitter-context",
  event = "LazyFile",
  opts = {
    max_lines = 3, -- cap the sticky header height
    multiline_threshold = 1, -- collapse multi-line declarations to one line
  },
  keys = {
    {
      "<leader>ut",
      function()
        require("treesitter-context").toggle()
      end,
      desc = "Toggle Treesitter Context",
    },
  },
}

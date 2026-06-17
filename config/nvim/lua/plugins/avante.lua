return {
  "yetone/avante.nvim",
  event = "VeryLazy",
  version = false,
  opts = {
    -- Drive the official Claude Code agent over ACP. It wraps the local `claude`
    -- executable, which is already logged in (Claude subscription) — so no API key
    -- or OAuth token in the env is needed; auth rides the claude CLI's own session.
    -- This is the sanctioned way to use a Pro/Max sub from a third-party editor
    -- (Anthropic bans direct subscription-OAuth via avante's auth_type="max", but
    -- driving the real `claude` binary via ACP is allowed).
    provider = "claude-code",
    acp_providers = {
      ["claude-code"] = {
        command = "claude-agent-acp", -- ACP bridge (Nix: pkgs.claude-agent-acp)
        env = {
          NODE_NO_WARNINGS = "1",
          ACP_PATH_TO_CLAUDE_CODE_EXECUTABLE = vim.fn.exepath("claude"),
          ACP_PERMISSION_MODE = "acceptEdits",
        },
      },
    },

    behaviour = {
      enable_claude_text_editor_tool_mode = true,
    },
  },
  -- Build the native libs from source (cargo) instead of downloading a prebuilt
  -- release — the download hits GitHub's unauthenticated API rate limit and
  -- fails. Source build is reproducible and rate-limit-free (needs cargo on PATH).
  build = "make BUILD_FROM_SOURCE=true",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "stevearc/dressing.nvim",
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "hrsh7th/nvim-cmp",
    "ibhagwan/fzf-lua",
    "nvim-tree/nvim-web-devicons",
    {
      "HakonHarnes/img-clip.nvim",
      event = "VeryLazy",
      opts = {
        default = {
          embed_image_as_base64 = false,
          prompt_for_file_name = false,
          drag_and_drop = {
            insert_mode = true,
          },
          use_absolute_path = true,
        },
      },
    },
    {
      "MeanderingProgrammer/render-markdown.nvim",
      opts = {
        file_types = { "markdown", "Avante" },
      },
      ft = { "markdown", "Avante" },
    },
  },
}

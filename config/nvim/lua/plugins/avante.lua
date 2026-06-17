return {
  "yetone/avante.nvim",
  event = "VeryLazy",
  version = false,
  opts = {
    -- Default: drive the official Claude Code agent over ACP, which uses the
    -- Claude subscription (CLAUDE_CODE_OAUTH_TOKEN). This is the sanctioned way
    -- to use a Pro/Max subscription from a third-party editor — Anthropic bans
    -- direct subscription-OAuth in third-party tools (avante's auth_type="max"),
    -- but driving the real `claude` binary via ACP is allowed.
    provider = "claude-code",
    acp_providers = {
      ["claude-code"] = {
        command = "claude-code-acp", -- from pkgs.claude-code-acp (on PATH via Nix)
        args = {},
        env = {
          NODE_NO_WARNINGS = "1",
          -- Subscription auth (preferred). Generated via `claude setup-token`,
          -- stored in 1Password, exported by .zprofile. Falls back to the API
          -- key if the OAuth token isn't present.
          CLAUDE_CODE_OAUTH_TOKEN = os.getenv("CLAUDE_CODE_OAUTH_TOKEN"),
        },
      },
    },

    -- API-key providers kept available as a fallback (switch in-session with the
    -- avante model picker). These use ANTHROPIC_API_KEY (pay-per-use).
    providers = {
      claude = {
        endpoint = "https://api.anthropic.com",
        model = "claude-sonnet-4-6",
      },
      claude_opus = {
        __inherited_from = "claude",
        model = "claude-opus-4-8",
      },
    },
    behaviour = {
      enable_claude_text_editor_tool_mode = true,
    },
  },
  build = "make",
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

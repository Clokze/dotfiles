return {
  "yetone/avante.nvim",
  event = "VeryLazy",
  version = false,
  opts = {
    -- Default: drive the official Claude Code agent over ACP, which uses the
    -- Claude subscription. This is the sanctioned way to use a Pro/Max sub from a
    -- third-party editor — Anthropic bans direct subscription-OAuth in third-party
    -- tools (avante's auth_type="max"), but driving the real `claude` binary via
    -- ACP is allowed. avante ships a built-in "claude-code" ACP provider that
    -- wraps the `claude` executable (the `claude-code-acp` bridge); we only
    -- override its env to pass the subscription token + locate the binary.
    provider = "claude-code",
    acp_providers = {
      ["claude-code"] = {
        command = "claude-code-acp", -- ACP bridge (npm @zed-industries/claude-code-acp)
        env = {
          NODE_NO_WARNINGS = "1",
          ACP_PATH_TO_CLAUDE_CODE_EXECUTABLE = vim.fn.exepath("claude"),
          ACP_PERMISSION_MODE = "acceptEdits",
          -- Subscription auth: generated via `claude setup-token`, stored in
          -- 1Password, loaded into the env by the .zshrc nvim wrapper.
          CLAUDE_CODE_OAUTH_TOKEN = os.getenv("CLAUDE_CODE_OAUTH_TOKEN"),
        },
      },
    },

    -- API-key providers kept available as a fallback (switch in-session with
    -- :AvanteSwitchProvider). These use ANTHROPIC_API_KEY (pay-per-use).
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

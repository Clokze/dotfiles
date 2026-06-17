{ config, lib, ... }:
let
  # Neovim config entries to symlink verbatim. lazy-lock.json is intentionally
  # EXCLUDED — see the seedLazyLock activation below.
  nvimEntries = [ ".gitignore" ".neoconf.json" "init.lua" "lazyvim.json" "LICENSE" "lua" "README.md" "stylua.toml" ];
in
{
  xdg.configFile = lib.mkMerge [
    # Neovim (LazyVim) — config files symlinked verbatim, but lazy.nvim OWNS
    # plugin management. lazy-lock.json is NOT symlinked (a read-only Nix symlink
    # makes `:Lazy update` fail to write the lock); it's seeded writable on
    # activation instead. Plugin installs live in ~/.local/share/nvim (writable).
    (lib.listToAttrs (map
      (e: lib.nameValuePair "nvim/${e}" { source = ../../config/nvim + "/${e}"; })
      nvimEntries))

    {
      # tmux — verbatim modular config. tmux >=3.1 reads ~/.config/tmux/tmux.conf
      # natively, so no legacy ~/.tmux.conf loader is needed.
      "tmux" = {
        source = ../../config/tmux;
        recursive = true;
      };

      # Ghostty — minimal GPU renderer; tmux handles multiplexing.
      "ghostty" = {
        source = ../../config/ghostty;
        recursive = true;
      };
    }
  ];

  # Seed lazy-lock.json from the repo if absent (fresh machine), then leave it to
  # lazy. Copies only when missing, so `:Lazy update` edits are never clobbered.
  home.activation.seedLazyLock = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    _lock="${config.xdg.configHome}/nvim/lazy-lock.json"
    if [ ! -e "$_lock" ]; then
      run cp ${../../config/nvim/lazy-lock.json} "$_lock"
      run chmod u+w "$_lock"
    fi
  '';

  # Monaco Nerd Font — Apple's Monaco is proprietary and has no Nerd Fonts
  # cask, so the patched Regular face is vendored in-repo and installed
  # declaratively. Regular-only: Ghostty synthesizes bold/italic (see
  # font-synthetic-style in config/ghostty/config).
  home.file."Library/Fonts/MonacoNerdFont-Regular.ttf".source =
    ../../config/fonts/MonacoNerdFont-Regular.ttf;
}

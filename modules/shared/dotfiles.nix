{ config, lib, ... }:
let
  # Neovim config entries to symlink verbatim. lazy-lock.json and lazyvim.json
  # are intentionally EXCLUDED — lazy/LazyVim WRITE them (plugin lock, enabled
  # extras, "news seen" marker), so a read-only Nix symlink breaks updates and
  # makes the changelog popup repeat. They're seeded writable on activation below.
  nvimEntries = [ ".gitignore" ".neoconf.json" "init.lua" "LICENSE" "lua" "README.md" "stylua.toml" ];
  # Files lazy/LazyVim own and must be able to write (seeded from the repo if absent).
  nvimSeedFiles = [ "lazy-lock.json" "lazyvim.json" ];
in
{
  xdg.configFile = lib.mkMerge [
    # Neovim (LazyVim) — config files symlinked verbatim, but lazy/LazyVim OWN
    # their state files (lazy-lock.json, lazyvim.json), which they must WRITE; a
    # read-only Nix symlink breaks `:Lazy update`/`:LazyExtras` and makes the news
    # popup repeat. Those are excluded here and seeded writable on activation.
    # Plugin installs live in ~/.local/share/nvim (writable).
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

  # Seed lazy/LazyVim's writable state files from the repo if absent (fresh
  # machine), then leave them to nvim. Copies only when missing, so in-editor
  # edits (`:Lazy update`, `:LazyExtras`, news marker) are never clobbered.
  home.activation.seedNvimState = lib.hm.dag.entryAfter [ "writeBoundary" ] (
    lib.concatMapStrings
      (f: ''
        _dst="${config.xdg.configHome}/nvim/${f}"
        if [ ! -e "$_dst" ]; then
          run cp ${../../config/nvim}/${f} "$_dst"
          run chmod u+w "$_dst"
        fi
      '')
      nvimSeedFiles
  );

  # Monaco Nerd Font — Apple's Monaco is proprietary and has no Nerd Fonts
  # cask, so the patched Regular face is vendored in-repo and installed
  # declaratively. Regular-only: Ghostty synthesizes bold/italic (see
  # font-synthetic-style in config/ghostty/config).
  home.file."Library/Fonts/MonacoNerdFont-Regular.ttf".source =
    ../../config/fonts/MonacoNerdFont-Regular.ttf;
}

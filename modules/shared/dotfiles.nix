{ config, lib, ... }:
{
  # Neovim (LazyVim) — verbatim; lazy.nvim manages plugins via lazy-lock.json.
  xdg.configFile."nvim" = {
    source = ../../config/nvim;
    recursive = true;
  };

  # tmux — verbatim modular config. tmux >=3.1 reads ~/.config/tmux/tmux.conf
  # natively, so no legacy ~/.tmux.conf loader is needed.
  xdg.configFile."tmux" = {
    source = ../../config/tmux;
    recursive = true;
  };

  # Ghostty — minimal GPU renderer; tmux handles multiplexing.
  xdg.configFile."ghostty" = {
    source = ../../config/ghostty;
    recursive = true;
  };

  # Monaco Nerd Font — Apple's Monaco is proprietary and has no Nerd Fonts
  # cask, so the patched Regular face is vendored in-repo and installed
  # declaratively. Regular-only: Ghostty synthesizes bold/italic (see
  # font-synthetic-style in config/ghostty/config).
  home.file."Library/Fonts/MonacoNerdFont-Regular.ttf".source =
    ../../config/fonts/MonacoNerdFont-Regular.ttf;
}

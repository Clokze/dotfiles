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
}

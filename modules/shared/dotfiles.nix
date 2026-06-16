{ config, lib, ... }:
{
  # Neovim (LazyVim) — verbatim; lazy.nvim manages plugins via lazy-lock.json.
  xdg.configFile."nvim" = {
    source = ../../config/nvim;
    recursive = true;
  };

  # tmux — verbatim modular config + top-level ~/.tmux.conf.
  xdg.configFile."tmux" = {
    source = ../../config/tmux;
    recursive = true;
  };
  home.file.".tmux.conf".source = ../../config/tmux/dot-tmux.conf;
}

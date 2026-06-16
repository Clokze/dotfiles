{ config, pkgs, inputs, ... }:
{
  # zsh dotfiles, symlinked verbatim from the repo (zinit self-bootstraps at runtime).
  home.file.".zshrc".source      = ../../config/zsh/zshrc;
  home.file.".zshenv".source     = ../../config/zsh/zshenv;
  home.file.".zprofile".source   = ../../config/zsh/zprofile;
  home.file.".zpreztorc".source  = ../../config/zsh/zpreztorc;

  # zprezto framework: pinned flake input placed at ~/.zprezto (replaces yadm submodule).
  home.file.".zprezto".source = inputs.zprezto;

  # iTerm2 shell integration (sourced by the verbatim .zshrc on macOS).
  home.file.".iterm2_shell_integration.zsh".source =
    ../../config/iterm2/iterm2_shell_integration.zsh;
}

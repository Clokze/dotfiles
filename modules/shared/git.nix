{ pkgs, lib, ... }:
{
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      side-by-side = true;
      line-numbers = true;
      syntax-theme = "Catppuccin Mocha";
    };
  };

  programs.git = {
    enable = true;

    lfs.enable = true;

    settings = {
      user.name = "Alex Bularca";
      user.email = "alexandru.bularca@everymatrix.com";

      alias = {
        tags = "tag -l";
        branches = "branch -a";
        remotes = "remote -v";
        co = "checkout";
        st = "status";
        br = "branch";
        ci = "commit";
        d = "diff";
        ds = "diff --staged";
        cb = "checkout -b";
        amend = "!git log -n 1 --pretty=tformat:%s%n%n%b | git commit -F - --amend";
        fixup = "commit --fixup=HEAD";
        fpush = "push --force-with-lease";
        undo = "reset --soft HEAD~1";
        wip = "!git add -A && git commit -m 'WIP'";
        l = "log -16 --color=always --all --topo-order --pretty='%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative";
        lg = "log -10 --color=always --all --graph --topo-order --pretty='%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative";
        dft = "!f() { GIT_EXTERNAL_DIFF=difft git diff \"$@\"; }; f";
      };

      init.defaultBranch = "master";
      pull.rebase = true;
      merge.conflictstyle = "zdiff3";
      diff.colorMoved = "default";
      tag.forceSignAnnotated = true;
      core.excludesfile = "~/.config/git/ignore";

      # URL rewrites (SSH instead of HTTPS)
      url."git@gitlab.com:".insteadOf = "https://gitlab.com/";
      url."git@git.everymatrix.com:".insteadOf = "https://git.everymatrix.com/";

      # 1Password SSH commit signing
      gpg.format = "ssh";
      "gpg \"ssh\"".program = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
      user.signingKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPJwFc+rgTUYbnsIUyyD3WjntSbwJOGadcQS8WAATFJh General";
      commit.gpgSign = true;
    };

    ignores = [
      ".DS_Store" "._*" "*.swp" "*.swo" "*~"
      ".idea/" ".vscode/" ".direnv/" ".env.local"
    ];
  };
}

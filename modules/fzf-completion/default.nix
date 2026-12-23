{ config, pkgs, lib, ... }:

let
  fzf-tab-completion = builtins.fetchGit {
    url = "https://github.com/lincheney/fzf-tab-completion.git";
    rev = "7014e0a7cd68fe3530e2f58c45740d17e98f05b8";
  };
in
{
  programs.fzf.enable = true;

  programs.bash.initExtra = lib.mkAfter ''
    source "${fzf-tab-completion}/bash/fzf-bash-completion.sh"
  '';
}

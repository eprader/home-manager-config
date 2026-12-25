{ lib, ... }:
let
  unstable = import <unstable> {
    config = {
      allowUnfree = true;
    };
  };
in
{
  programs.opencode = {
    enable = true;
    package = unstable.opencode;
    cli = lib.importJSON ./cli.json;
  };
}

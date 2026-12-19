{ pkgs, ... }:
let
  # Read at evaluation so this public repository names no account.
  env =
    name:
    let
      value = builtins.getEnv name;
    in
    if value != "" then value else throw "Run home-manager with --impure.";
in
{
  home.username = env "USER";
  home.homeDirectory = env "HOME";

  home.packages = import ./common-packages.nix pkgs ++ import ./linux-packages.nix pkgs;

  programs.home-manager.enable = true;
}

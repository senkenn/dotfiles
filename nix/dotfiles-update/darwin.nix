{ config, pkgs, ... }:
let
  dotfilesUpdate = pkgs.writeShellApplication {
    name = "dotfiles-update";
    runtimeInputs = [
      config.nix.package
      config.system.build.darwin-rebuild
      pkgs.coreutils
      pkgs.jq
      pkgs.terminal-notifier
    ];
    runtimeEnv.DOTFILES_USER = config.system.primaryUser;
    text = builtins.readFile ./darwin.sh;
  };
in
{
  environment.systemPackages = [ dotfilesUpdate ];

  # Hourly rather than on a calendar date: launchd drops a calendar run missed while the Mac was off.
  launchd.daemons.dotfiles-update = {
    # A store path here would change the plist on most updates, and activation unloads a changed job, killing this run.
    command = "/run/current-system/sw/bin/dotfiles-update";
    serviceConfig.StartInterval = 3600;
  };
}

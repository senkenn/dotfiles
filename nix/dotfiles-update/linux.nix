{ config, pkgs, ... }:
let
  dotfilesUpdate = pkgs.writeShellApplication {
    name = "dotfiles-update";
    runtimeInputs = [
      config.programs.home-manager.package
      pkgs.coreutils
      pkgs.git
    ];
    text = builtins.readFile ./linux.sh;
  };
in
{
  home.packages = [ dotfilesUpdate ];

  systemd.user.services.dotfiles-update = {
    Unit.Description = "Switch to dotfiles main when it has moved";
    Service = {
      Type = "oneshot";
      # A store path here would change the unit on most updates, and the switch stops a running unit that changed, killing this run.
      ExecStart = "${config.home.profileDirectory}/bin/dotfiles-update";
    };
  };

  systemd.user.timers.dotfiles-update = {
    Unit.Description = "Hourly check for a new dotfiles main to install";
    Timer = {
      OnCalendar = "hourly";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}

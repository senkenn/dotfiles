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
  launcher = pkgs.runCommandCC "dotfiles-update-launcher" { nativeBuildInputs = [ pkgs.rustc ]; } ''
    rustc -O -o $out ${./darwin-launcher.rs}
  '';
  launcherPath = "/usr/local/libexec/dotfiles-update-launcher";
in
{
  environment.systemPackages = [ dotfilesUpdate ];

  # Copied once and never replaced: the App Management grant is tied to this file's code hash,
  # which every rebuild of the launcher changes.
  system.activationScripts.preActivation.text = ''
    if [ ! -e ${launcherPath} ]; then
      mkdir -p ${dirOf launcherPath}
      install -m 0755 -o root -g wheel ${launcher} ${launcherPath}
    fi
  '';

  launchd.daemons.dotfiles-update = {
    # A store path here would change the plist on most updates, and activation unloads a changed job, killing this run.
    command = launcherPath;
    serviceConfig.StartInterval = 3600;
  };
}

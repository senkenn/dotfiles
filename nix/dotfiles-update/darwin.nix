{ config, pkgs, ... }:
let
  home = config.users.users.${config.system.primaryUser}.home;
  dotfilesUpdate = pkgs.writeShellApplication {
    name = "dotfiles-update";
    runtimeInputs = [
      config.nix.package
      config.system.build.darwin-rebuild
      pkgs.coreutils
      pkgs.jq
      pkgs.terminal-notifier
    ];
    runtimeEnv = {
      DOTFILES_USER = config.system.primaryUser;
      DOTFILES_LAUNCHER = launcherPath;
      GIT_SSH_COMMAND = "/usr/bin/ssh -i ${home}/.ssh/id_ed25519 -o UserKnownHostsFile=${home}/.ssh/known_hosts";
    };
    text = builtins.readFile ./darwin.sh;
  };
  launcher =
    pkgs.runCommandCC "dotfiles-update-launcher"
      {
        nativeBuildInputs = [ pkgs.rustc ];
        # The copy outside the store must not load anything garbage collection can delete.
        allowedReferences = [ ];
      }
      ''
        cp ${./darwin-launcher.rs} launcher.rs
        rustc -O launcher.rs
        cp launcher $out
      '';
  launcherPath = "/usr/local/libexec/dotfiles-update-launcher";
in
{
  environment.systemPackages = [ dotfilesUpdate ];

  # Copied once and never replaced: the Full Disk Access grant is tied to this file's code hash,
  # which every rebuild of the launcher changes.
  system.activationScripts.preActivation.text = ''
    if [ ! -e ${launcherPath} ]; then
      mkdir -p ${dirOf launcherPath}
      install -m 0755 -o root -g wheel ${launcher} ${launcherPath}.new
      mv ${launcherPath}.new ${launcherPath}
    fi
  '';

  launchd.daemons.dotfiles-update = {
    # A store path here would change the plist on most updates, and activation unloads a changed job, killing this run.
    command = launcherPath;
    serviceConfig.StartInterval = 3600;
  };
}

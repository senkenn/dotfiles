{
  config,
  pkgs,
  lib,
  ...
}:
let
  # Read at evaluation so this public repository names no account.
  user =
    let
      sudoUser = builtins.getEnv "SUDO_USER";
    in
    if sudoUser != "" then sudoUser else throw "Run darwin-rebuild through sudo, with --impure.";
  home = "/Users/${user}";
  updateLog = "${home}/Library/Logs/dotfiles-update.log";
  updateState = "/var/db/dotfiles-update.rev";
  failedState = "/var/db/dotfiles-update.failed-rev";

  dotfilesUpdate = pkgs.writeShellApplication {
    name = "dotfiles-update";
    runtimeInputs = [
      config.nix.package
      config.system.build.darwin-rebuild
      pkgs.coreutils
      pkgs.jq
      pkgs.terminal-notifier
    ];
    text = ''
      set -E
      exec >>${updateLog} 2>&1

      notify() {
        launchctl asuser "$(id -u ${user})" sudo -u ${user} \
          terminal-notifier -title "dotfiles update" -message "$1" -open "file://${updateLog}"
      }
      # Retry every hour, but notify once per revision.
      on_error() {
        local key="''${rev:-lookup}"
        if [ "$key" != "$(cat ${failedState} 2>/dev/null)" ]; then
          echo "$key" >${failedState}
          notify "Failed. Click to open the log."
        fi
      }
      trap on_error ERR

      # Apps without a Developer ID lose their privacy permissions when their binary changes.
      adhoc_apps() {
        for app in "/Applications/Nix Apps"/*.app; do
          info=$(codesign -dvvv "$app" 2>&1)
          if grep -q Signature=adhoc <<<"$info"; then
            echo "$(basename "$app" .app) $(grep ^CDHash= <<<"$info")"
          fi
        done
      }

      # Offline (for example just after wake) is not a failure; the next hourly run retries.
      if ! /usr/sbin/scutil -r github.com | grep -q ^Reachable; then
        exit 0
      fi

      rev=$(nix flake metadata --refresh --json github:senkenn/dotfiles | jq -r .revision)
      if [ "$rev" = "$(cat ${updateState} 2>/dev/null)" ]; then
        rm -f ${failedState}
        exit 0
      fi
      echo "--- $(date) $rev"
      before=$(adhoc_apps)
      SUDO_USER=${user} darwin-rebuild switch --impure --flake "github:senkenn/dotfiles/$rev#mac"
      echo "$rev" >${updateState}
      rm -f ${failedState}
      regrant=$(comm -13 <(echo "$before") <(adhoc_apps) | cut -d' ' -f1 | paste -s -d, -)
      if [ -n "$regrant" ]; then
        notify "Updated. Grant $regrant its permissions again in Privacy & Security."
      else
        notify "Updated. Click to open the log."
      fi
    '';
  };
in
{
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfreePredicate = import ./unfree.nix lib;

  system.stateVersion = 6;
  system.primaryUser = user;
  users.users.${user}.home = home;

  programs.zsh.loginShellInit = ''
    if [ -z "$LANG" ]; then
      export LANG=C.UTF-8
    fi
    # path_helper would put /usr/bin ahead of the Nix profiles.
    for f in /etc/paths.d/*; do
      while IFS= read -r p; do PATH="$PATH:$p"; done <"$f"
    done
  '';

  # Prezto sets up the prompt and completion; nix-darwin's compinit would also ask about Homebrew's group-writable completion directory in every new shell.
  programs.zsh.enableCompletion = false;
  programs.zsh.enableBashCompletion = false;
  programs.zsh.promptInit = "";

  # Writing /etc/pam.d is refused with "Operation not permitted" on this Mac.
  security.pam.services.sudo_local.enable = false;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      user
    ];
  };

  nix.gc = {
    automatic = true;
    options = "--delete-older-than 60d";
  };
  nix.optimise.automatic = true;

  environment.systemPackages =
    import ./cli-packages.nix pkgs
    ++ [ dotfilesUpdate ]
    ++ (with pkgs; [
      _1password-cli
      android-tools
      clipy
      coreutils
      ghostty-bin
      honyo
      postgresql
      scroll-reverser
      terminal-notifier
      watch
    ]);

  services.neru = {
    enable = true;
    # An absolute path, not a store copy, so edits apply with `neru config reload`.
    configFile = "${home}/.config/neru/config.toml";
  };

  launchd.user.agents = lib.listToAttrs (
    map
      (app: {
        name = lib.replaceStrings [ " " ] [ "" ] app;
        value.serviceConfig = {
          ProgramArguments = [
            "/usr/bin/open"
            "-a"
            "/Applications/Nix Apps/${app}.app"
          ];
          RunAtLoad = true;
        };
      })
      [
        "Clipy"
        "Honyo"
        "Scroll Reverser"
      ]
  );

  # Hourly rather than on a calendar date: launchd drops a calendar run missed while the Mac was off.
  launchd.daemons.dotfiles-update = {
    # A store path here would change the plist on most updates, and activation unloads a changed job, killing this run.
    command = "/run/current-system/sw/bin/dotfiles-update";
    serviceConfig.StartInterval = 3600;
  };
}

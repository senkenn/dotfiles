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

  dotfilesUpdate = pkgs.writeShellApplication {
    name = "dotfiles-update";
    runtimeInputs = [
      config.nix.package
      config.system.build.darwin-rebuild
      pkgs.coreutils
      pkgs.jq
      pkgs.terminal-notifier
    ];
    runtimeEnv.DOTFILES_USER = user;
    text = builtins.readFile ./dotfiles-update.sh;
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

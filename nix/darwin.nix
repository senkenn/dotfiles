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

  # Keyed by the .app bundle name.
  loginApps = with pkgs; {
    Honyo = honyo;
    "Scroll Reverser" = scroll-reverser;
  };

  btHandoff = pkgs.writeShellApplication {
    name = "bt-handoff";
    runtimeInputs = [ pkgs.blueutil ];
    text = ''
      trap 'blueutil --power 1' EXIT
      blueutil --power 0
      echo "Bluetooth is off for 30 seconds. Connect from the phone now (Ctrl+C turns it back on early)."
      sleep 30
    '';
  };
in
{
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfreePredicate = import ./unfree.nix lib;

  system.stateVersion = 6;
  # config/common/zsh/.zshrc loads them from /run/current-system/sw/share.
  environment.pathsToLink = [
    "/share/zinit"
    "/share/zsh-prezto"
  ];
  system.primaryUser = user;
  users.users.${user}.home = home;

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.${user} = {
      imports = [ ./home.nix ];
      # Apps come from nix-darwin, in /Applications/Nix Apps; this would only add an empty ~/Applications/Home Manager Apps.
      targets.darwin.copyApps.enable = false;
    };
  };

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
    import ./common-packages.nix pkgs
    ++ lib.attrValues loginApps
    ++ (with pkgs; [
      _1password-cli
      android-tools
      btHandoff
      coreutils
      ghostty-bin
      postgresql
      terminal-notifier
      watch
    ]);

  services.neru = {
    enable = true;
    # The checkout, not a store copy, so edits apply with `neru config reload`; not ~/.config/neru either, since nix-darwin starts Neru before Home Manager links it.
    configFile = "${config.home-manager.users.${user}.dotfiles.path}/config/macos/neru/config.toml";
  };

  system.activationScripts.postActivation.text = ''
    ${lib.getExe pkgs.rsync} --archive --checksum --delete --chmod=-w --no-group --no-owner \
      "${pkgs.azookey}/Library/Input Methods/azooKeyMac.app" "/Library/Input Methods/"
    for installer in \
      ${pkgs.clipboard-manager}/libexec/clipboard-manager/install-from-nix.sh \
      ${pkgs.senkenn-ime}/libexec/senkenn-ime/install-from-nix.sh; do
      launchctl asuser "$(id -u ${user})" sudo -u ${user} --set-home /bin/sh "$installer"
    done
  '';

  launchd.user.agents = lib.mapAttrs' (
    app: _:
    lib.nameValuePair (lib.replaceStrings [ " " ] [ "" ] app) {
      serviceConfig = {
        ProgramArguments = [
          "/usr/bin/open"
          "-a"
          "/Applications/Nix Apps/${app}.app"
        ];
        RunAtLoad = true;
      };
    }
  ) loginApps;
}

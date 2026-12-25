{
  config,
  lib,
  pkgs,
  ...
}:
let
  dotfiles = config.dotfiles.path;
  pathFile = "${config.home.homeDirectory}/.local/state/dotfiles/path";
  # Into the checkout, not the store, so edits apply without a switch.
  link = path: { source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}"; };
  os = if pkgs.stdenv.hostPlatform.isDarwin then "macos" else "linux";
  # git reads config/common/git only through the include below; a linked ~/.config/git would put the files git and other tools write there into this repository.
  configDirs =
    dir:
    lib.mapAttrs (name: _: link "config/${dir}/${name}") (
      removeAttrs (builtins.readDir ../config/${dir}) [ "git" ]
    );
  git = lib.getExe pkgs.git;
  gitconfig = lib.escapeShellArg "${dotfiles}/config/common/git/dotfiles.gitconfig";
  gitconfigPattern = lib.escapeShellArg "/config/common/git/dotfiles\\.gitconfig$";
in
{
  options.dotfiles.path = lib.mkOption {
    type = lib.types.str;
    default =
      if builtins.pathExists pathFile then
        lib.trim (builtins.readFile pathFile)
      else
        throw "${pathFile} is missing: run install.sh from the dotfiles checkout.";
    readOnly = true;
    description = "Where this repository is checked out, as install.sh recorded it.";
  };

  config = {
    home.stateVersion = "26.11";

    xdg.configFile = configDirs "common" // configDirs os;

    home.file =
      lib.genAttrs [ ".zshenv" ".zprofile" ".zpreztorc" ] (file: link "config/common/zsh/${file}")
      // {
        # A store file, not a link into the checkout: installers that append to ~/.zshrc fail here instead of writing into this public repository.
        ".zshrc".text = ''
          source "$HOME/.config/zsh/.zshrc"
          if [[ -r "$HOME/.zshrc.local" ]]; then
            source "$HOME/.zshrc.local"
          fi
        '';
      };

    programs.gh = {
      enable = true;
      extensions = with pkgs; [
        gh-actions-lock
        gh-markdown-preview
        gh-poi
        gh-stack
      ];
      settings = {
        git_protocol = "https";
        aliases.co = "pr checkout";
      };
    };

    # ~/.gitconfig stays the user's own file, where `git config --global` writes.
    # The include from an earlier checkout location is replaced, so moving the checkout leaves one.
    home.activation.gitInclude = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [[ "$(${git} config --global --get-all include.path ${gitconfigPattern} || true)" != ${gitconfig} ]]; then
        run ${git} config --global --replace-all include.path ${gitconfig} ${gitconfigPattern}
      fi
    '';
  };
}

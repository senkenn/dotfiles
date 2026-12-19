{
  runCommand,
  writeShellApplication,
  coreutils,
  git,
}:
let
  script = writeShellApplication {
    name = "dotfiles-update";
    runtimeInputs = [
      coreutils
      git
    ];
    text = builtins.readFile ./linux.sh;
  };
in
runCommand "dotfiles-update" { } ''
  mkdir -p $out/bin $out/share/systemd/user
  ln -s ${script}/bin/dotfiles-update $out/bin/
  cp ${./linux.service} $out/share/systemd/user/dotfiles-update.service
  cp ${./linux.timer} $out/share/systemd/user/dotfiles-update.timer
''

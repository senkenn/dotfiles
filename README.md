# dotfiles

## Download

```bash
git clone git@github.com:senkenn/dotfiles.git
cd dotfiles
```

## Install

```bash
./install.sh
```

Home Manager links the config files into the checkout that `install.sh` last ran from. After moving the checkout, run `install.sh` again.

Home Manager owns `~/.zshrc`. Put lines for one machine only, such as secrets, in `~/.zshrc.local`, which `~/.zshrc` reads last.

On macOS, the hourly update can replace the apps in `/Applications/Nix Apps` only with App Management. Grant it once: System Settings > Privacy & Security > App Management > +, press Cmd+Shift+G, and choose `/usr/local/libexec/dotfiles-update-launcher`. Running `darwin-rebuild` from a terminal without App Management resets every App Management grant; the update then notifies you to grant it again.

## Install with Docker

```bash
docker compose up -d && docker compose exec --user ubuntu -e USER=ubuntu -e XDG_RUNTIME_DIR=/run/user/1000 app ./install.sh
```

## Tests

Installs this checkout with Nix in the Docker environment and runs the update service once. CI runs it on every pull request.

```bash
tests/linux.sh
```

CI also runs `tests/macos.sh` on a macOS runner. It installs nix-darwin on the machine it runs on, so it refuses to run outside CI.

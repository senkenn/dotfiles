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

On macOS, the hourly update can replace the apps in `/Applications/Nix Apps` only with Full Disk Access. Grant it once: System Settings > Privacy & Security > Full Disk Access > +, press Cmd+Shift+G, and choose `/usr/local/libexec/dotfiles-update-launcher`.

The macOS setup builds `senkenn-ime` from a private repository, so `~/.ssh/id_ed25519` must be able to read it. CI reads it with the `SENKENN_IME_DEPLOY_KEY` secret, a read-only deploy key. The monthly update skips `clipboard-manager` and `senkenn-ime`; bump them with `nix flake update clipboard-manager senkenn-ime`.

### New Mac

1. Put an SSH key that can read `senkenn-ime` at `~/.ssh/id_ed25519`, then run `./install.sh`. It skips SenkennIME because its model is missing.
2. Fetch the model as described in the `senkenn-ime` README.
3. Run `./install.sh` again to install SenkennIME.
4. In System Settings, allow Clipboard Manager under Privacy & Security > System & App Protection Override, and add SenkennIME under Keyboard > Input Sources.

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

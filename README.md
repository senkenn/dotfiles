# dotfiles

## Download

```bash
git clone https://github.com/senkenn/dotfiles.git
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

1. Run `./install.sh`. The first run asks for the Mac's password, installs Nix, then asks for the SenkennIME model key and a GitHub login in the browser. After "No more questions", it needs nobody until it is done.
2. In System Settings, allow Clipboard Manager under Privacy & Security > System & App Protection Override, and add SenkennIME under Keyboard > Input Sources.

Later runs ask only for the password.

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

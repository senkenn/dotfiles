# dotfiles

## Download

Home Manager links the config files into this checkout, so it must be at `~/senkenn/dotfiles`.

```bash
git clone git@github.com:senkenn/dotfiles.git ~/senkenn/dotfiles
cd ~/senkenn/dotfiles
```

## Install

```bash
./install.sh
```

Home Manager owns `~/.zshrc`. Put lines for one machine only, such as secrets, in `~/.zshrc.local`, which `~/.zshrc` reads last.

## Install with Docker

```bash
docker compose up -d && docker compose exec --user ubuntu -e USER=ubuntu -e XDG_RUNTIME_DIR=/run/user/1000 app \
  bash -c 'mkdir -p ~/senkenn && cp -r /workspace ~/senkenn/dotfiles && ~/senkenn/dotfiles/install.sh'
```

## Tests

Installs this checkout with Nix in the Docker environment and runs the update service once. CI runs it on every pull request.

```bash
tests/linux.sh
```

CI also runs `tests/macos.sh` on a macOS runner. It installs nix-darwin on the machine it runs on, so it refuses to run outside CI.

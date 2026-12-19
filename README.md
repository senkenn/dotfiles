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

## Install with Docker

```bash
docker compose up -d && docker compose exec --user ubuntu -e XDG_RUNTIME_DIR=/run/user/1000 app ./install.sh
```

## Tests

Installs this checkout with Nix in the Docker environment and runs the update service once. CI runs it on every pull request.

```bash
tests/linux.sh
```

CI also runs `tests/macos.sh` on a macOS runner. It installs nix-darwin on the machine it runs on, so it refuses to run outside CI.

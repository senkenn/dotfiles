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

## Test the Linux install

Installs this checkout with Nix in the Docker environment and runs the update service once. CI runs it on every pull request.

```bash
tests/linux.sh
```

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

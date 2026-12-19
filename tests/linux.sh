#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$(realpath "$0")")/.."
export COMPOSE_PROJECT_NAME=dotfiles-test
mkdir -p .nix-cache

docker compose up -d --build
trap 'docker compose down' EXIT

for _ in $(seq 60); do
  docker compose exec -T app test -S /run/user/1000/bus && break
  sleep 1
done

docker compose exec -T app bash -c \
  'apt-get update -qq && apt-get install -y -qq curl xz-utils >/dev/null'

docker compose exec -T --user ubuntu -e USER=ubuntu -e XDG_RUNTIME_DIR=/run/user/1000 app \
  bash /workspace/tests/linux-in-container.sh

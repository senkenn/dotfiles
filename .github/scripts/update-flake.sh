#!/usr/bin/env bash
# Takes every flake input and release-pinned app as it stood a week ago, so a release withdrawn within a week never lands.
set -euo pipefail

cd "$(dirname "$0")/../.."
cutoff=$(jq -nr 'now - 7 * 86400 | todate')

for input in $(jq -r '.nodes as $n | $n.root.inputs | to_entries[] | select($n[.value].flake != false) | .key' flake.lock); do
  original=$(jq -c --arg i "$input" '.nodes[.nodes.root.inputs[$i]].original' flake.lock)
  repo=$(jq -r '"\(.owner)/\(.repo)"' <<<"$original")
  ref=$(jq -r '.ref // empty' <<<"$original")
  [ -n "$ref" ] || ref=$(gh api "repos/$repo" --jq .default_branch)
  rev=$(gh api "repos/$repo/activity?ref=refs/heads/$ref&per_page=100" \
    --jq "map(select(.timestamp <= \"$cutoff\"))[0].after // error(\"$repo $ref: no push before $cutoff in the last 100\")")
  nix flake lock --override-input "$input" "github:$repo/$rev"
done

for file in nix/own-packages/*.nix; do
  pkg=$(basename "$file" .nix)
  repo=$(grep -o 'github.com/[^/]*/[^/]*/releases' "$file" | cut -d/ -f2,3)
  version=$(gh api "repos/$repo/releases" \
    --jq "map(select((.draft or .prerelease | not) and .published_at <= \"$cutoff\"))[0].tag_name // error(\"$repo: no release before $cutoff\") | ltrimstr(\"v\")")
  nix run --inputs-from . nixpkgs#nix-update -- --flake --system aarch64-darwin --version "$version" "$pkg"
done

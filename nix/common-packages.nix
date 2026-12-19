pkgs: with pkgs; [
  claude-code
  cloc
  direnv
  ffmpeg
  fzf
  gh
  gitui
  go
  (google-cloud-sdk.withExtraComponents [
    google-cloud-sdk.components.beta
    google-cloud-sdk.components.gke-gcloud-auth-plugin
  ])
  google-cloud-sql-proxy
  imagemagick
  keifu
  neovim
  nodejs
  pnpm
  ripgrep
  rustup
  terraform
  tmux
  trash-cli
  tree
  uv
  yt-dlp
]

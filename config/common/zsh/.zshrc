# シンボリックリンクを解決して、このファイルの実際のディレクトリを取得
DOTFILES_ZSH_DIR="${${(%):-%x}:A:h}"

if [[ "$OSTYPE" == darwin* ]]; then
  nix_share=/run/current-system/sw/share
else
  nix_share="$HOME/.nix-profile/share"
fi

#--------------------------------------------------------------#
##          Prezto, zinit                                     ##
#--------------------------------------------------------------#
source "$nix_share"/zsh-prezto/init.zsh

source "$nix_share"/zinit/zinit.zsh
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit
zinit light-mode for \
    zdharma-continuum/zinit-annex-as-monitor \
    zdharma-continuum/zinit-annex-bin-gem-node \
    zdharma-continuum/zinit-annex-patch-dl \
    zdharma-continuum/zinit-annex-rust

#--------------------------------------------------------------#
##          Aliases                                           ##
#--------------------------------------------------------------#
source "$DOTFILES_ZSH_DIR"/alias.zsh

#--------------------------------------------------------------#
##          Plugin                                            ##
#--------------------------------------------------------------#
source "$DOTFILES_ZSH_DIR"/plugin-list.zsh
# After zsh-autosuggestions and F-Sy-H, or a partly accepted suggestion loses its colour.
pmodload history-substring-search

# Pasted text in reverse video hides the cursor.
zle_highlight=(paste:none)

#--------------------------------------------------------------#
##          Completions                                       ##
#--------------------------------------------------------------#
source "$DOTFILES_ZSH_DIR"/completions.zsh

#--------------------------------------------------------------#
##          Powerlevel10k                                     ##
#--------------------------------------------------------------#
source "$DOTFILES_ZSH_DIR"/.p10k.zsh

#
# Defines environment variables.
#
# Authors:
#   Sorin Ionescu <sorin.ionescu@gmail.com>
#

# Ensure that a non-login, non-interactive shell has a defined environment.
if [[ ( "$SHLVL" -eq 1 && ! -o LOGIN ) && -s "${ZDOTDIR:-$HOME}/.zprofile" ]]; then
  source "${ZDOTDIR:-$HOME}/.zprofile"
fi

# Like the env files of the uv and rustup installers, add each only when PATH lacks it.
for dir in "$HOME/.local/bin" "$HOME/.cargo/bin"; do
  (( ${path[(Ie)$dir]} )) || path=("$dir" $path)
done

export GOPATH="$HOME/go"
path=("$GOPATH/bin" $path)

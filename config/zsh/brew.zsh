# Cache `brew shellenv`. Output is per machine; delete the cache
# file after a Homebrew upgrade or prefix change
brew_env="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/brew_shellenv"

if [[ ! -s $brew_env ]] && command -v brew >/dev/null 2>&1; then
  mkdir -p "${brew_env:h}"
  brew shellenv >| "$brew_env"
fi

[[ -r $brew_env ]] && source "$brew_env"
unset brew_env

# PATH additions — each entry is added only when the directory exists.
typeset -U path PATH

_add_path() { [[ -d "$1" ]] && path=("$1" $path); }

_add_path "$HOME/.local/bin"
_add_path "$HOME/.cargo/bin"
_add_path "${KREW_ROOT:-$HOME/.krew}/bin"
_add_path "${GOPATH:-$HOME/go}/bin"

# bun
if [[ -d "$HOME/.bun" ]]; then
  export BUN_INSTALL="$HOME/.bun"
  _add_path "$BUN_INSTALL/bin"
  [[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"
fi

# Homebrew / Linuxbrew
for _brew in /home/linuxbrew/.linuxbrew/bin/brew /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [[ -x "$_brew" ]]; then eval "$("$_brew" shellenv)"; break; fi
done
unset _brew

# nvm (lazy-loading is better for startup time; this is the simple form)
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"

unfunction _add_path
export PATH

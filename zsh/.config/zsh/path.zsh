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

# nvm: the git-clone install keeps nvm.sh in ~/.nvm; `brew install nvm` keeps it
# in the brew prefix (Node versions still go to ~/.nvm). Load whichever exists.
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
for _nvm_sh in "$NVM_DIR/nvm.sh" "${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/opt/nvm/nvm.sh}"; do
  if [[ -n "$_nvm_sh" && -s "$_nvm_sh" ]]; then source "$_nvm_sh"; break; fi
done
unset _nvm_sh

unfunction _add_path
export PATH

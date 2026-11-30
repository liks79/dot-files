# =============================================================================
# ~/.zshrc  —  portable zsh config
#
# Layout (all under ~/.config/zsh/, each file is optional & safe to remove):
#   path.zsh      PATH additions for common toolchains
#   tools.zsh     prompt / zoxide / pyenv / brew ... (only if installed)
#   aliases.zsh   aliases
#   k8s.zsh       kubectl / kubecolor / krew (only if kubectl is installed)
#   local.zsh     machine-specific stuff, git-ignored (see local.zsh.example)
# The fzf integration lives in ~/.config/fzf/fzf.zsh.
# =============================================================================

ZDOTDIR_CONF="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"

# ----- Oh My Zsh (optional) --------------------------------------------------
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  ZSH_THEME="robbyrussell"   # overridden by starship when it is installed
  plugins=()
  source "$ZSH/oh-my-zsh.sh"
fi

# Plain zsh (no oh-my-zsh): make sure completion is initialised
if (( ! $+functions[compdef] )); then
  autoload -Uz compinit && compinit
fi

# ----- Shell behaviour -------------------------------------------------------
: "${LANG:=C.UTF-8}"; export LANG
: "${LC_CTYPE:=C.UTF-8}"; export LC_CTYPE

if (( $+commands[nvim] )); then
  export EDITOR=nvim VISUAL=nvim
elif (( $+commands[vim] )); then
  export EDITOR=vim VISUAL=vim
fi

bindkey -v                 # vi key bindings (same as `set -o vi`)
export KEYTIMEOUT=10       # snappier <Esc>

HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=100000
SAVEHIST=100000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY EXTENDED_HISTORY

# ----- Modular config --------------------------------------------------------
_zsh_source() { [[ -r "$1" ]] && source "$1"; }

_zsh_source "$ZDOTDIR_CONF/path.zsh"
_zsh_source "$ZDOTDIR_CONF/tools.zsh"
_zsh_source "$ZDOTDIR_CONF/aliases.zsh"
_zsh_source "$ZDOTDIR_CONF/k8s.zsh"
_zsh_source "${XDG_CONFIG_HOME:-$HOME/.config}/fzf/fzf.zsh"   # after `bindkey -v`
_zsh_source "$ZDOTDIR_CONF/local.zsh"                         # always last

unfunction _zsh_source

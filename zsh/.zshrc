# =============================================================================
# ~/.zshrc  —  portable zsh config
#
# Layout (all under ~/.config/zsh/, each file is optional & safe to remove):
#   path.zsh      PATH additions for common toolchains (brew, cargo, bun, ...)
#   tools.zsh     prompt / zoxide / pyenv ... (only if installed)
#   aliases.zsh   aliases
#   k8s.zsh       kubectl / kubecolor (only if kubectl is installed)
#   local.zsh     machine-specific stuff, git-ignored (see local.zsh.example)
# The fzf integration lives in ~/.config/fzf/fzf.zsh.
#
# NOTE: modules are sourced at top level (not from a helper function) so that
# `typeset` / `path=(...)` inside them stay global.
# =============================================================================

ZDOTDIR_CONF="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"

# ----- PATH first, so completion (fpath) sees brew & co. ---------------------
[[ -r "$ZDOTDIR_CONF/path.zsh" ]] && source "$ZDOTDIR_CONF/path.zsh"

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
if [[ -z "$LANG" ]]; then
  if [[ "$OSTYPE" == darwin* ]]; then export LANG=en_US.UTF-8; else export LANG=C.UTF-8; fi
fi
: "${LC_CTYPE:=$LANG}"; export LC_CTYPE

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

# ----- Modules ---------------------------------------------------------------
for _zsh_mod in \
    "$ZDOTDIR_CONF/tools.zsh" \
    "$ZDOTDIR_CONF/aliases.zsh" \
    "$ZDOTDIR_CONF/k8s.zsh" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/fzf/fzf.zsh" \
    "$ZDOTDIR_CONF/local.zsh"; do          # fzf after `bindkey -v`; local last
  [[ -r "$_zsh_mod" ]] && source "$_zsh_mod"
done
unset _zsh_mod

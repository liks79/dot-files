# Third-party tool integrations — each one is skipped if the tool is missing.

# Prompt
(( $+commands[starship] )) && eval "$(starship init zsh)"

# Smarter cd
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# pyenv
if [[ -d "$HOME/.pyenv" ]]; then
  export PYENV_ROOT="$HOME/.pyenv"
  [[ -d "$PYENV_ROOT/bin" ]] && path=("$PYENV_ROOT/bin" $path)
  (( $+commands[pyenv] )) && eval "$(pyenv init -)"
fi

# broot launcher (`br`)
[[ -r "$HOME/.config/broot/launcher/bash/br" ]] && source "$HOME/.config/broot/launcher/bash/br"

# scm_breeze (interactive shells only)
if [[ -o interactive && -s "$HOME/.scm_breeze/scm_breeze.sh" ]]; then
  source "$HOME/.scm_breeze/scm_breeze.sh"
fi

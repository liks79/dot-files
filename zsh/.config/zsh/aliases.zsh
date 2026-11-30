# Aliases — modern replacements are used only when installed.

if (( $+commands[lsd] )); then
  alias ls="lsd"
  alias lst="lsd --tree"
fi
alias ll="ls -alhF"

(( $+commands[nvim] )) && alias vi="nvim" vim="nvim"

# Debian/Ubuntu ship these under different names
(( $+commands[batcat] && ! $+commands[bat] )) && alias bat="batcat"
(( $+commands[fdfind] && ! $+commands[fd] )) && alias fd="fdfind"

alias ..="cd .."
alias ...="cd ../.."

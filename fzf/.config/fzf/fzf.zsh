# =============================================================================
# fzf integration (key bindings, completion, default options)
#   Ctrl-T files · Ctrl-R history · Alt-C cd
# =============================================================================
(( $+commands[fzf] )) || return 0

# --- Key bindings & completion (fzf >= 0.48 has built-in `--zsh`) ------------
if fzf --zsh >/dev/null 2>&1; then
  source <(fzf --zsh)
else
  for _f in "$HOME/.fzf.zsh" \
            /usr/share/doc/fzf/examples/key-bindings.zsh \
            /usr/share/doc/fzf/examples/completion.zsh; do
    [[ -r "$_f" ]] && source "$_f"
  done
  unset _f
fi

# --- Helpers: pick the available bat / fd binary -----------------------------
_bat=; (( $+commands[bat] )) && _bat=bat || { (( $+commands[batcat] )) && _bat=batcat; }
_fd=;  (( $+commands[fd] ))  && _fd=fd  || { (( $+commands[fdfind] )) && _fd=fdfind; }

# --- Use fd for file listing (respects .gitignore) ---------------------------
if [[ -n "$_fd" ]]; then
  export FZF_DEFAULT_COMMAND="$_fd --type f --hidden --follow --exclude .git"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND="$_fd --type d --hidden --follow --exclude .git"
fi

# --- Look & feel -------------------------------------------------------------
export FZF_DEFAULT_OPTS="--height=60% --layout=reverse --border --info=inline \
--bind 'ctrl-/:toggle-preview' --bind 'ctrl-u:preview-half-page-up,ctrl-d:preview-half-page-down'"

# Ctrl-T: file preview (bat), `?` toggles the preview window
if [[ -n "$_bat" ]]; then
  export FZF_CTRL_T_OPTS="--preview '$_bat --color=always --style=numbers {}' \
--preview-window=right:60% --bind '?:toggle-preview'"
else
  export FZF_CTRL_T_OPTS="--preview 'head -200 {}' --preview-window=right:60% --bind '?:toggle-preview'"
fi

# Alt-C: directory preview
if (( $+commands[tree] )); then
  export FZF_ALT_C_OPTS="--preview 'tree -C {} | head -200'"
elif (( $+commands[lsd] )); then
  export FZF_ALT_C_OPTS="--preview 'lsd --tree --depth 2 --color always {}'"
fi

# Ctrl-R: preview the full command line, `?` toggles the preview
export FZF_CTRL_R_OPTS="--preview 'echo {2..}' --preview-window=down:3:wrap --bind '?:toggle-preview'"

unset _bat _fd

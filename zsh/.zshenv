# Loaded for every zsh invocation (interactive or not). Keep it minimal.
typeset -U path PATH   # de-duplicate PATH entries

[[ -d "$HOME/.local/bin" ]] && path=("$HOME/.local/bin" $path)
[[ -d "$HOME/.cargo/bin" ]] && path=("$HOME/.cargo/bin" $path)
export PATH

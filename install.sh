#!/usr/bin/env bash
# dot-files installer: symlinks every file of each package into $HOME.
#
#   ./install.sh                  install all packages
#   ./install.sh zsh tmux         install selected packages
#   ./install.sh -n               dry run (show what would happen)
#   ./install.sh -u [pkg...]      uninstall (remove symlinks created by this repo)
#   ./install.sh -l               list packages
#   ./install.sh -d               also create the neovim python venv (pynvim)
#
# Each package directory mirrors $HOME (GNU stow compatible), e.g.
#   zsh/.config/zsh/aliases.zsh  ->  ~/.config/zsh/aliases.zsh
# Existing files are renamed to <name>_<yyyymmdd> (same directory) before linking.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${HOME}"
PACKAGES=(zsh fzf tmux nvim git starship terminal bin)
STAMP="$(date +%Y%m%d)"
NVIM_VENV="${XDG_DATA_HOME:-$TARGET/.local/share}/nvim/venv"

DRY=0 UNINSTALL=0 DEPS=0
log() { printf '%s\n' "$*"; }
# Portable `realpath` (macOS ships without GNU readlink -f)
resolve() { (cd "$(dirname "$1")" && printf '%s/%s\n' "$(pwd -P)" "$(basename "$1")"); }
run() { if (( DRY )); then log "  [dry-run] $*"; else "$@"; fi; }

link_file() {
  local src="$1" rel="${1#"$2"/}" dst
  dst="$TARGET/$rel"

  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    log "  ok      $rel"; return
  fi
  # A parent dir may already be a symlink into this repo (e.g. stow folding):
  # then $dst *is* the repo file, and moving it would destroy the source.
  if [[ -e "$dst" && "$(resolve "$dst")" == "$(resolve "$src")" ]]; then
    log "  ok      $rel (via linked parent dir)"; return
  fi
  run mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" || -L "$dst" ]]; then
    # Back up next to the original as <name>_<yyyymmdd> (never overwrite a backup)
    local bak="${dst}_${STAMP}" n=1
    while [[ -e "$bak" || -L "$bak" ]]; do bak="${dst}_${STAMP}_$n"; n=$((n + 1)); done
    log "  backup  $rel -> ${bak#"$TARGET"/}"
    run mv "$dst" "$bak"
  fi
  log "  link    $rel"
  run ln -s "$src" "$dst"
}

unlink_file() {
  local src="$1" rel="${1#"$2"/}" dst
  dst="$TARGET/$rel"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    log "  unlink  $rel"; run rm "$dst"
    local bak
    for bak in "${dst}"_[0-9]*; do
      if [[ -e "$bak" || -L "$bak" ]]; then
        log "          backup kept: ${bak#"$TARGET"/} (restore with mv if needed)"
      fi
    done
  fi
}

# neovim (coc.nvim etc.) needs node + python3 with the `pynvim` package.
check_nvim_deps() {
  log "[nvim dependencies]"
  local missing=0

  if command -v node >/dev/null 2>&1; then
    log "  ok      node $(node --version)  (coc.nvim)"
  else
    missing=1
    log "  MISSING node (>= 18) - required by coc.nvim"
    log "          brew install node   |   sudo apt install nodejs npm   |   nvm install --lts"
  fi

  if ! command -v python3 >/dev/null 2>&1; then
    missing=1
    log "  MISSING python3 - required for neovim python providers"
    log "          sudo apt install python3 python3-venv   |   brew install python"
  elif [[ -x "$NVIM_VENV/bin/python" ]] && "$NVIM_VENV/bin/python" -c 'import pynvim' 2>/dev/null; then
    log "  ok      pynvim in ${NVIM_VENV/#$TARGET/\~}"
  elif python3 -c 'import pynvim' 2>/dev/null; then
    log "  ok      pynvim (system python3)"
  elif (( DEPS )); then
    log "  create  venv ${NVIM_VENV/#$TARGET/\~} + pynvim"
    run python3 -m venv "$NVIM_VENV"
    run "$NVIM_VENV/bin/pip" install --quiet --upgrade pynvim
  else
    missing=1
    log "  MISSING pynvim - python3 package for neovim"
    log "          re-run with -d to create a venv automatically, or:"
    log "          python3 -m venv ~/.local/share/nvim/venv && ~/.local/share/nvim/venv/bin/pip install pynvim"
  fi

  if (( missing )); then
    log "  -> install the missing items, then run :checkhealth and :CocInfo in nvim"
  fi
}

while getopts ":nuldh" opt; do
  case $opt in
    n) DRY=1 ;;
    u) UNINSTALL=1 ;;
    d) DEPS=1 ;;
    l) printf '%s\n' "${PACKAGES[@]}"; exit 0 ;;
    h|*) sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
  esac
done
shift $((OPTIND - 1))
(( $# )) && PACKAGES=("$@")

for pkg in "${PACKAGES[@]}"; do
  [[ "$pkg" == nvim ]] && (( ! UNINSTALL )) && check_nvim_deps
  dir="$REPO/$pkg"
  [[ -d "$dir" ]] || { log "unknown package: $pkg" >&2; exit 1; }
  log "[$pkg]"
  while IFS= read -r -d '' f; do
    if (( UNINSTALL )); then unlink_file "$f" "$dir"; else link_file "$f" "$dir"; fi
  done < <(find "$dir" -type f ! -name '*.example' -print0 | sort -z)
done

if (( ! UNINSTALL )); then
  log
  log "Done. Next steps:"
  log "  cp git/.gitconfig.local.example ~/.gitconfig.local   # set your name/email"
  log "  cp zsh/.config/zsh/local.zsh.example ~/.config/zsh/local.zsh   # optional"
  log "  neovim needs node + python3/pynvim (see README); ./install.sh -d sets up pynvim"
  log "  open nvim once to bootstrap plugins; tmux: prefix + r to reload"
fi

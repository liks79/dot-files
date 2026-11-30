#!/usr/bin/env bash
# dot-files installer: symlinks every file of each package into $HOME.
#
#   ./install.sh                  install all packages
#   ./install.sh zsh tmux         install selected packages
#   ./install.sh -n               dry run (show what would happen)
#   ./install.sh -u [pkg...]      uninstall (remove symlinks created by this repo)
#   ./install.sh -l               list packages
#
# Each package directory mirrors $HOME (GNU stow compatible), e.g.
#   zsh/.config/zsh/aliases.zsh  ->  ~/.config/zsh/aliases.zsh
# Existing regular files are moved to ~/.dotfiles-backup/<timestamp>/ first.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${HOME}"
PACKAGES=(zsh fzf tmux nvim git starship terminal bin)
BACKUP_DIR="$TARGET/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

DRY=0 UNINSTALL=0
log() { printf '%s\n' "$*"; }
run() { if (( DRY )); then log "  [dry-run] $*"; else "$@"; fi; }

link_file() {
  local src="$1" rel="${1#"$2"/}" dst
  dst="$TARGET/$rel"

  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    log "  ok      $rel"; return
  fi
  run mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" || -L "$dst" ]]; then
    log "  backup  $rel -> ${BACKUP_DIR/#$TARGET/\~}/$rel"
    run mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
    run mv "$dst" "$BACKUP_DIR/$rel"
  fi
  log "  link    $rel"
  run ln -s "$src" "$dst"
}

unlink_file() {
  local src="$1" rel="${1#"$2"/}" dst
  dst="$TARGET/$rel"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    log "  unlink  $rel"; run rm "$dst"
  fi
}

while getopts ":nulh" opt; do
  case $opt in
    n) DRY=1 ;;
    u) UNINSTALL=1 ;;
    l) printf '%s\n' "${PACKAGES[@]}"; exit 0 ;;
    h|*) sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
  esac
done
shift $((OPTIND - 1))
(( $# )) && PACKAGES=("$@")

for pkg in "${PACKAGES[@]}"; do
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
  log "  open nvim once to bootstrap plugins; tmux: prefix + r to reload"
fi

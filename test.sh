#!/usr/bin/env bash
# Smoke test: installs every package into a throw-away $HOME and checks that
# each config loads. Never touches your real $HOME, and fails if any tracked
# file in the repo changed while testing.
#
#   ./test.sh            run all checks (needs zsh; tmux/nvim checks skip if missing)
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-test.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP/home"
unset XDG_CONFIG_HOME XDG_DATA_HOME ZSH
mkdir -p "$HOME"

fails=0
pass() { printf '  \033[32mok\033[0m    %s\n' "$*"; }
fail() { printf '  \033[31mFAIL\033[0m  %s\n' "$*"; fails=$((fails + 1)); }
skip() { printf '  skip  %s\n' "$*"; }
check() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then pass "$name"; else fail "$name"; fi; }

before="$(cd "$REPO" && git status --porcelain 2>/dev/null; git -C "$REPO" diff 2>/dev/null | cksum)"

echo "[syntax]"
check "install.sh (bash -n)" bash -n "$REPO/install.sh"
check "tmux-file-picker (bash -n)" bash -n "$REPO/bin/.local/bin/tmux-file-picker"
while IFS= read -r f; do
  check "${f#"$REPO"/} (zsh -n)" zsh -n "$f"
done < <(find "$REPO/zsh" "$REPO/fzf" -type f \( -name '.zsh*' -o -name '*.zsh' \))
if command -v shellcheck >/dev/null; then
  check "shellcheck install.sh test.sh" shellcheck "$REPO/install.sh" "$REPO/test.sh"
fi

echo "[install]"
# Pre-existing files must be backed up as <name>_<yyyymmdd>
printf 'old\n' > "$HOME/.zshrc"
mkdir -p "$HOME/go/bin"            # only added to PATH by zsh/.config/zsh/path.zsh
check "install all packages" "$REPO/install.sh"
check ".zshrc backed up" test -f "$HOME/.zshrc_$(date +%Y%m%d)"
check ".zshrc is a link into repo" test "$(readlink "$HOME/.zshrc")" = "$REPO/zsh/.zshrc"
out="$("$REPO/install.sh" 2>&1)"
check "re-run is idempotent" bash -c '! grep -qE "backup|link  " <<<"$1"' _ "$out"

echo "[zsh]"
# shellcheck disable=SC2016  # expanded by zsh, not bash
zout="$(zsh -i -c '
  typeset -p path >/dev/null; print -r -- "PATHLOCAL=${path[(I)$HOME/go/bin]}"
  print -r -- "EDITOR=${EDITOR-}"
  print -r -- "KEYMAP=$(bindkey -lL main)"
' 2>&1 < /dev/null)"
grep -q "PATHLOCAL=[1-9]" <<<"$zout" && pass "PATH changes from modules persist" || fail "PATH changes from modules persist"
grep -q "viins" <<<"$zout" && pass "vi keymap active" || fail "vi keymap active"
grep -qiE "(^|: )(command not found|parse error|no such file)" <<<"$zout" && fail "zsh startup errors: $(grep -iE 'not found|parse error|no such file' <<<"$zout" | head -3)" || pass "no zsh startup errors"

echo "[tmux]"
if command -v tmux >/dev/null; then
  sock="dotfiles-test-$$"
  if terr="$(tmux -L "$sock" -f "$HOME/.tmux.conf" new-session -d 2>&1)" && [[ -z "$terr" ]]; then
    check "prefix is C-a" bash -c '[[ "$(tmux -L "$1" show -gv prefix)" == C-a ]]' _ "$sock"
    pass ".tmux.conf loads without errors"
  else
    fail ".tmux.conf: $terr"
  fi
  tmux -L "$sock" kill-server 2>/dev/null
else
  skip "tmux not installed"
fi

echo "[nvim]"
if command -v nvim >/dev/null; then
  # Skip the vim-plug download (network); just make sure init.vim parses.
  nerr="$(NVIM_NO_PLUG_BOOTSTRAP=1 nvim --headless -c 'qa!' 2>&1 || true)"
  if grep -qE '^E[0-9]+:' <<<"$nerr"; then fail "init.vim errors: $(grep -E '^E[0-9]+' <<<"$nerr" | head -3)"; else pass "init.vim loads"; fi
else
  skip "nvim not installed"
fi

echo "[git]"
check ".gitconfig parses" git config -f "$HOME/.gitconfig" --list
check "include of ~/.gitconfig.local is last" bash -c 'tail -n 2 "$1" | grep -q "gitconfig.local"' _ "$REPO/git/.gitconfig"

echo "[uninstall]"
check "uninstall" "$REPO/install.sh" -u
check "links removed" bash -c '[[ ! -L "$1/.zshrc" && ! -L "$1/.tmux.conf" ]]' _ "$HOME"

echo "[repo integrity]"
after="$(cd "$REPO" && git status --porcelain 2>/dev/null; git -C "$REPO" diff 2>/dev/null | cksum)"
[[ "$before" == "$after" ]] && pass "no repo file was modified by the test" || fail "repo files changed during test!"

echo
if (( fails )); then echo "$fails check(s) failed"; exit 1; fi
echo "all checks passed"

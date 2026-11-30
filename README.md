# dot-files

터미널 도구(zsh · tmux · neovim · fzf …) 설정 모음. 어느 머신/프로젝트에서도 `git clone` 후 한 줄로 적용할 수 있게 구성했습니다.

```bash
git clone <this-repo> ~/dot-files && cd ~/dot-files
./install.sh -n     # 먼저 dry-run 으로 확인
./install.sh        # 전체 설치 (심볼릭 링크)
```

기존에 같은 경로의 파일이 있으면 `~/.dotfiles-backup/<timestamp>/` 로 옮겨 둔 뒤 링크합니다.
특정 패키지만: `./install.sh zsh tmux` · 제거: `./install.sh -u` · 목록: `./install.sh -l`

## 구성

각 디렉터리는 `$HOME` 구조를 그대로 본뜬 "패키지"입니다 (GNU stow 호환).

| 패키지 | 링크되는 파일 | 설명 |
|---|---|---|
| `zsh` | `~/.zshrc`, `~/.zshenv`, `~/.config/zsh/*.zsh` | oh-my-zsh(선택) + starship/zoxide, vi 모드, 모듈형 설정 |
| `fzf` | `~/.config/fzf/fzf.zsh` | 키바인딩/자동완성, fd·bat 연동 미리보기 |
| `tmux` | `~/.tmux.conf` | prefix `C-a`, vim 스타일 이동, 팝업(파일 피커), 상태바 |
| `nvim` | `~/.config/nvim/init.vim` | vim-plug 자동 부트스트랩, fzf/coc/NERDTree/lazygit 등 |
| `git` | `~/.gitconfig`, `~/.config/git/ignore` | 공용 설정 (이름/이메일은 `~/.gitconfig.local`) |
| `starship` | `~/.config/starship.toml` | 프롬프트 |
| `terminal` | ghostty / alacritty 설정 | 한글 폰트 fallback, URL hint |
| `bin` | `~/.local/bin/tmux-file-picker` | `prefix + C-f` 로 쓰는 fzf 파일 선택 스크립트 |

## 설계 원칙

- **이식성**: 모든 도구 연동은 `command -v` / 파일 존재 여부로 가드되어 있어, 설치되지 않은 도구는 조용히 건너뜁니다. 하드코딩된 `/home/<user>` 경로 없음.
- **머신별 설정 분리**: 아래 파일들은 git 에서 제외되며 있으면 자동으로 읽습니다.
  - `~/.config/zsh/local.zsh` (예: `zsh/.config/zsh/local.zsh.example`)
  - `~/.gitconfig.local` (예: `git/.gitconfig.local.example`) — user.name / email
  - `~/.tmux.local.conf`, `~/.config/nvim/local.vim`
- **비밀 정보 금지**: 토큰, 키, 호스트 전용 값은 이 저장소에 넣지 않습니다.

## 권장 의존성

`zsh`, `tmux (>=3.2)`, `neovim`, `fzf (>=0.48)`, `fd`, `bat`, `ripgrep`, `zoxide`, `starship`, `lsd`, `git`, `curl`, `node`(coc.nvim), Nerd Font.

```bash
# 예) Homebrew
brew install zsh tmux neovim fzf fd bat ripgrep zoxide starship lsd git node
```

## 키 바인딩 요약

| 도구 | 키 | 동작 |
|---|---|---|
| tmux | `C-a r` | 설정 리로드 |
| tmux | `C-a -` / `C-a \|` | 가로/세로 분할 (현재 경로 유지) |
| tmux | `C-h/j/k` | pane 이동 (vim 분할과 연동) |
| tmux | `C-a C-f` / `C-a C-e` | 파일 피커 / 스크래치 셸 팝업 |
| zsh+fzf | `C-t` / `C-r` / `Alt-c` | 파일 / 히스토리 / 디렉터리 검색 |
| nvim | `\f` `\b` `\a` | fzf Files / Buffers / Ag |
| nvim | `\nt` · `\gg` · `\/` | NERDTree · LazyGit · 주석 토글 |

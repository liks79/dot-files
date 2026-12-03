# dot-files

터미널 도구(zsh · tmux · neovim · fzf …) 설정 모음. 어느 머신/프로젝트에서도 `git clone` 후 한 줄로 적용할 수 있게 구성했습니다.

```bash
git clone <this-repo> ~/dot-files && cd ~/dot-files
./install.sh -n     # 먼저 dry-run 으로 확인
./install.sh        # 전체 설치 (심볼릭 링크)
```

기존에 같은 경로의 파일이 있으면 **같은 디렉터리에 `<이름>_<yyyymmdd>`** 로 먼저 백업(예: `~/.zshrc_20261202`)한 뒤 링크합니다. 같은 날 백업이 이미 있으면 `_1`, `_2` … 가 붙어 덮어쓰지 않습니다.

제거(`-u`)하면 링크만 지우고 백업 파일은 남겨 두며, 백업 위치를 알려줍니다. 상위 디렉터리가 이미 이 저장소로 링크된 경우(stow 방식)에는 그대로 둡니다.

특정 패키지만: `./install.sh zsh tmux` · 제거: `./install.sh -u` · 목록: `./install.sh -l` · neovim 의존성(pynvim venv) 자동 구성: `./install.sh -d`

## 구성

각 디렉터리는 `$HOME` 구조를 그대로 본뜬 "패키지"입니다 (GNU stow 호환).

| 패키지 | 링크되는 파일 | 설명 |
|---|---|---|
| `zsh` | `~/.zshrc`, `~/.zshenv`, `~/.config/zsh/*.zsh` | oh-my-zsh(선택) + starship/zoxide, vi 모드, 모듈형 설정 |
| `fzf` | `~/.config/fzf/fzf.zsh` | 키바인딩/자동완성, fd·bat 연동 미리보기 |
| `tmux` | `~/.tmux.conf` | prefix `C-a`, vim 스타일 이동, 팝업(파일 피커), 상태바 |
| `nvim` | `~/.config/nvim/init.vim` | vim-plug 자동 부트스트랩, fzf.vim/coc/NERDTree/lazygit 등 |
| `git` | `~/.gitconfig`, `~/.config/git/ignore` | 공용 설정 (이름/이메일은 `~/.gitconfig.local`) |
| `starship` | `~/.config/starship.toml` | 프롬프트 |
| `terminal` | ghostty / alacritty 설정 | 한글 폰트 fallback, URL hint |
| `bin` | `~/.local/bin/tmux-file-picker` | `prefix + C-f` 로 쓰는 fzf 파일 선택 스크립트 |

## 환경 구성 시 필수: neovim (coc.nvim) 의존성

neovim 의 `coc.nvim` 등 플러그인은 **node** 와 **python3 + pynvim 패키지**가 있어야 정상 동작합니다. `install.sh` 는 nvim 패키지를 설치하기 전에 이를 점검하고, 없으면 설치 방법을 안내합니다.

```bash
# 1) node (>= 18) — coc.nvim
brew install node            # 또는: sudo apt install nodejs npm / nvm install --lts

# 2) python3 + pynvim — neovim python provider
sudo apt install python3 python3-venv     # macOS: brew install python
./install.sh -d                           # ~/.local/share/nvim/venv 생성 + pynvim 설치
#   (수동) python3 -m venv ~/.local/share/nvim/venv && ~/.local/share/nvim/venv/bin/pip install pynvim

# 3) 확인 (nvim 안에서)
:checkhealth provider
:CocInfo
```

`init.vim` 은 위 venv(없으면 `~/.pyenv/versions/neovim3`)를 `g:python3_host_prog` 로 자동 지정합니다. coc 확장은 필요에 따라 `:CocInstall coc-json coc-pyright coc-tsserver` 로 설치하세요.

## 테스트

```bash
./test.sh
```

임시 `$HOME` 에 전체 패키지를 설치한 뒤 문법, zsh 로드(PATH 유지·시작 오류), tmux/nvim/git 설정 로드, 백업·재실행·제거를 점검합니다. 실제 `$HOME` 은 건드리지 않으며, 테스트 중 저장소 파일이 바뀌면 실패합니다. 설정을 고친 뒤 커밋 전에 실행하세요.

## 설계 원칙

- **이식성**: 모든 도구 연동은 `command -v` / 파일 존재 여부로 가드되어 있어, 설치되지 않은 도구는 조용히 건너뜁니다. 하드코딩된 `/home/<user>` 경로 없음.
- **머신별 설정 분리**: 아래 파일들은 git 에서 제외되며 있으면 자동으로 읽습니다.
  - `~/.config/zsh/local.zsh` (예: `zsh/.config/zsh/local.zsh.example`)
  - `~/.gitconfig.local` (예: `git/.gitconfig.local.example`) — user.name / email
  - `~/.tmux.local.conf`, `~/.config/nvim/local.vim`
- **비밀 정보 금지**: 토큰, 키, 호스트 전용 값은 이 저장소에 넣지 않습니다.

## 권장 의존성

`zsh`, `tmux (>=3.3)`, `neovim`, `fzf (>=0.48)`, `fd`, `bat`, `ripgrep`, `zoxide`, `starship`, `lsd`, `git`, `curl`, `node`(coc.nvim), `python3` + `pynvim`(neovim), Nerd Font.

```bash
# 예) Homebrew
brew install zsh tmux neovim fzf fd bat ripgrep zoxide starship lsd git node
```

## 키 바인딩 요약

| 도구 | 키 | 동작 |
|---|---|---|
| tmux | `C-a r` | 설정 리로드 |
| tmux | `C-a -` / `C-a \|` | 가로/세로 분할 (현재 경로 유지) |
| tmux | `C-h/j/k` | pane 이동 (vim/nvim 안에서는 nvim 창 이동으로 전달) |
| tmux | copy mode `v` / `C-v` / `y` | 선택 시작 / 사각 선택 / 복사 |
| tmux | `C-a C-f` / `C-a C-e` | 파일 피커 / 스크래치 셸 팝업 |
| zsh+fzf | `C-t` / `C-r` / `Alt-c` | 파일 / 히스토리 / 디렉터리 검색 |
| nvim | `\f` `\b` `\a` | fzf Files / Buffers / Ag |
| nvim | `\nt` · `\gg` · `\/` (또는 `gcc`, `gc{motion}`) | NERDTree · LazyGit · 주석 토글 (vim-commentary) |
| nvim | `\oo` / `\ot` / `\on` / `\op` | 플로팅 터미널 토글 / 새로 / 다음 / 이전 |
| nvim | `C-h/j/k/l` | 창 이동 |
| nvim (coc) | `gd` `gy` `gi` `gr` · `K` | 정의 / 타입 / 구현 / 참조 · 문서 |
| nvim (coc) | `[g` `]g` · `\rn` · `\ca` | 진단 이동 · 이름 변경 · 코드 액션 |
| nvim (coc) | `Tab` / `S-Tab` / `Enter` | 자동완성 선택 / 확정 |

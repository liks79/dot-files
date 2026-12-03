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
| nvim | — | [Neovim 키 설정](#neovim-키-설정) 섹션 참고 |

## Neovim 키 설정

`nvim/.config/nvim/init.vim` 에서 정의한 키입니다. 리더 키는 기본값인 `\` 를 그대로 씁니다.

리더 키 매핑은 **서로 접두사가 겹치지 않게** 유지합니다. 예를 들어 `\f` 와 `\ff` 가 함께 있으면 `\f` 를 눌렀을 때 다음 키를 기다리느라 `timeoutlen`(기본 1초)만큼 늦게 실행됩니다. 새 키를 추가할 때는 아래 접두사와 겹치지 않는지 확인하세요.

| 접두사 | 용도 |
|---|---|
| `\n` | NERDTree |
| `\t` | 탭 / Tagbar |
| `\o` | 플로팅 터미널 (floaterm) |
| `\g` | Git (LazyGit) |
| `\r` `\c` | coc (이름 변경 / 코드 액션) |
| 한 글자 | `\1`–`\0` `\b` `\w` `\f` `\h` `\a` `\/` |

### 파일 · 검색 (fzf.vim)

| 키 | 명령 | 동작 |
|---|---|---|
| `\f` | `:Files` | 현재 디렉터리의 파일 검색 |
| `\b` | `:Buffers` | 열린 버퍼 목록 (이미 열린 창이 있으면 그 창으로 이동) |
| `\w` | `:Windows` | 열린 창 목록 |
| `\h` | `:History:` | 명령(`:`) 실행 기록 |
| `\a` | `:Ag ` | 내용 검색. 검색어를 입력하고 Enter (`ag` 필요) |

### 파일 탐색기 · 태그 (NERDTree, Tagbar)

| 키 | 명령 | 동작 |
|---|---|---|
| `\nt` | `:NERDTreeToggle` | 파일 트리 열기/닫기 |
| `\nn` | `:NERDTreeFocus` | 파일 트리로 커서 이동 |
| `\nf` | `:NERDTreeFind` | 현재 파일 위치를 트리에서 표시 |
| `\tb` | `:TagbarToggle` | 함수·클래스 목록 열기/닫기 (`ctags` 필요) |

### 탭

| 키 | 동작 |
|---|---|
| `\1` … `\9` | 1–9번 탭으로 이동 |
| `\0` | 마지막 탭으로 이동 |
| `Alt-←` / `Alt-→` | 이전 / 다음 탭 |
| `\tn` | 새 탭 |

### 창 이동

| 키 | 동작 |
|---|---|
| `Ctrl-h` / `Ctrl-j` / `Ctrl-k` / `Ctrl-l` | 왼쪽 / 아래 / 위 / 오른쪽 창으로 이동 |

tmux 안에서 nvim을 쓸 때 tmux가 `Ctrl-h/j/k` 를 nvim으로 넘겨주므로, 같은 키로 nvim 창을 오갑니다. nvim 밖(셸 pane)에서는 같은 키가 tmux pane 이동입니다.

### 편집 · Git · 터미널

| 키 | 동작 |
|---|---|
| `\/` | 현재 줄 주석 토글. 비주얼 모드에서는 선택 영역 (vim-commentary) |
| `\gg` | LazyGit 열기 (`lazygit` 필요) |
| `\oo` | 플로팅 터미널 열기/닫기 |
| `\ot` | 플로팅 터미널 새로 만들기 |
| `\on` / `\op` | 다음 / 이전 플로팅 터미널 |

vim-commentary의 기본 키 `gcc`(현재 줄), `gc{motion}`(예: `gcap` 문단)도 그대로 쓸 수 있습니다.

### 코드 탐색 · 자동완성 (coc.nvim)

coc.nvim 플러그인이 설치되어 있을 때만 적용됩니다. node가 필요하고, 언어별 확장을 설치해야 동작합니다(예: `:CocInstall coc-pyright`).

| 키 | 모드 | 동작 |
|---|---|---|
| `Tab` / `Shift-Tab` | 입력 | 자동완성 목록에서 다음 / 이전 항목. 목록이 없으면 `Tab` 은 탭 입력 또는 자동완성 호출 |
| `Enter` | 입력 | 자동완성 목록이 떠 있으면 선택 항목 확정, 아니면 줄바꿈 |
| `gd` | 일반 | 정의로 이동 |
| `gy` | 일반 | 타입 정의로 이동 |
| `gi` | 일반 | 구현으로 이동 |
| `gr` | 일반 | 참조 목록 |
| `K` | 일반 | 커서 위 심볼의 문서 보기 |
| `[g` / `]g` | 일반 | 이전 / 다음 진단(오류·경고) |
| `\rn` | 일반 | 심볼 이름 변경 |
| `\ca` | 일반 | 커서 위치의 코드 액션 |

coc가 설치되어 있으면 `gi`(마지막 입력 위치에서 입력 모드)와 `K`(man 페이지 조회)의 Vim 기본 동작 대신 위 동작이 실행됩니다.

# dot-files

터미널 도구(zsh · tmux · neovim · fzf …) 설정 모음. 어느 머신/프로젝트에서도 `git clone` 후 한 줄로 적용할 수 있게 구성했습니다.

1. [사전 준비](#사전-준비): 필요한 도구를 Homebrew 로 설치
2. [설치](#설치): `./install.sh` 로 설정 파일 링크
3. [설치 후 마무리](#설치-후-마무리): Node, Python venv, git 사용자 정보

## 사전 준비

`install.sh` 는 설정 파일을 링크할 뿐 프로그램을 설치하지는 않습니다. 아래 도구를 **먼저 설치**하세요. 설치하지 않은 도구는 관련 설정이 조용히 건너뛰어지므로 오류는 나지 않지만, 그 기능을 쓸 수 없습니다.

모든 명령은 [Homebrew](https://brew.sh) 기준입니다. macOS 와 Linux 에서 같게 쓸 수 있습니다.

### 1. Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

설치가 끝나면 화면에 나오는 안내대로 `brew shellenv` 를 현재 셸에 적용하세요. 이 저장소의 zsh 설정을 설치한 뒤에는 zsh 가 brew 를 자동으로 찾습니다. Linux 에서는 먼저 `sudo apt install build-essential` 이 필요할 수 있습니다.

### 2. 셸 (zsh)

```bash
brew install zsh git curl
```

macOS 는 zsh 가 기본 셸이라 따로 바꿀 필요가 없습니다. Linux 에서는 brew 로 설치한 zsh 를 기본 셸로 지정하세요.

```bash
command -v zsh | sudo tee -a /etc/shells   # 로그인 셸로 쓸 수 있게 등록
chsh -s "$(command -v zsh)"                # 다음 로그인부터 적용
```

### 3. 터미널 도구 (tmux, neovim)

```bash
brew install tmux neovim
```

tmux 는 **3.3 이상**(팝업 테두리 옵션), neovim 은 **0.8 이상**(coc.nvim)이 필요합니다. brew 는 최신 버전을 설치합니다.

### 4. 검색 도구 (fzf 와 함께 쓰는 도구)

```bash
brew install fzf fd bat ripgrep the_silver_searcher tree
```

fzf 는 **0.48 이상**을 쓰세요. 이 버전부터 zsh 키(`Ctrl-t`, `Ctrl-r`, `Alt-c`)를 fzf 자체에서 바로 불러옵니다. 나머지는 fzf 의 파일 목록과 미리보기, Neovim 의 내용 검색에 씁니다.

### 5. 셸 꾸미기 (starship, zoxide, lsd)

```bash
brew install starship zoxide lsd
```

### 6. 개발 도구 (lazygit, ctags)

```bash
brew install lazygit universal-ctags
```

Neovim 의 `\gg`(LazyGit)와 `\tb`(Tagbar)에 씁니다.

### 7. Node (nvm)

```bash
brew install nvm
mkdir -p ~/.nvm          # Node 버전이 설치될 디렉터리
```

Node 자체는 nvm 이 셸에서 켜진 뒤에 설치하므로 [설치 후 마무리](#설치-후-마무리)에서 합니다. coc.nvim 은 Node **18 이상**이 필요합니다.

### 8. Python

```bash
brew install python
```

Neovim 이 쓰는 `pynvim` 패키지는 시스템 Python 을 건드리지 않도록 전용 venv 에 설치합니다. 이것도 [설치 후 마무리](#설치-후-마무리)에서 `./install.sh -d` 로 합니다.

### 9. Nerd Font

```bash
brew install --cask font-jetbrains-mono-nerd-font
```

설치한 뒤 **터미널 설정에서 글꼴을 `JetBrainsMono Nerd Font` 로 바꾸세요.** 이 글꼴이 있어야 starship 프롬프트, vim-airline, NERDTree 의 아이콘이 깨지지 않습니다. Linux 에서 cask 설치가 안 되면 [nerdfonts.com](https://www.nerdfonts.com/font-downloads) 에서 받아 `~/.local/share/fonts` 에 풀고 `fc-cache -f` 를 실행하세요. 다른 Nerd Font 를 써도 됩니다.

### 선택: Kubernetes 도구

kubectl 을 쓴다면 설치하세요. 있으면 자동완성과 `k` alias, 색상 출력(kubecolor)이 켜집니다.

```bash
brew install kubectl kubecolor
```

### 한 번에 설치

위 2–8 단계를 한 줄로 실행할 수 있습니다. Homebrew 설치(1단계)와 Nerd Font(9단계), 기본 셸 지정은 따로 하세요.

```bash
brew install zsh git curl tmux neovim fzf fd bat ripgrep the_silver_searcher tree \
  starship zoxide lsd lazygit universal-ctags nvm python
mkdir -p ~/.nvm
```

### 각 도구가 쓰이는 곳

| 도구 | 쓰이는 곳 | 없으면 |
|---|---|---|
| `zsh` | 셸 설정 전체 | 셸 설정을 쓸 수 없음 |
| `tmux` | tmux 설정 | tmux 설정을 쓸 수 없음 |
| `neovim` | Neovim 설정 | Neovim 설정을 쓸 수 없음 |
| `git`, `curl` | 저장소 받기, Neovim 플러그인 자동 설치 | 플러그인이 설치되지 않음 |
| `fzf` | zsh 검색 키, tmux 파일 선택 팝업, Neovim 검색 | 검색 키 없음 |
| `fd` | fzf 파일 목록(`.gitignore` 반영), tmux 파일 선택 팝업 | 팝업이 오류로 끝남 |
| `bat` | fzf 파일 미리보기(색상 강조) | 미리보기가 일반 텍스트 |
| `ripgrep` (`rg`) | Neovim `:Rg` 내용 검색 (fzf.vim, 키 없이 명령으로) | `:Rg` 가 동작하지 않음 |
| `the_silver_searcher` (`ag`) | Neovim `\a` 내용 검색 | `\a` 가 동작하지 않음 |
| `tree` | fzf `Alt-c` 디렉터리 미리보기 | `lsd` 로 대신 표시 |
| `starship` | 프롬프트 | oh-my-zsh 테마나 기본 프롬프트 |
| `zoxide` | 자주 가는 디렉터리로 이동(`z`) | `z` 명령 없음 |
| `lsd` | `ls` 대체(아이콘, 트리) | 기본 `ls` |
| `lazygit` | Neovim `\gg` | `\gg` 가 동작하지 않음 |
| `universal-ctags` | Neovim `\tb`(Tagbar) | Tagbar 가 비어 있음 |
| `nvm` + Node | coc.nvim(자동완성·코드 탐색) | coc.nvim 이 동작하지 않음 |
| `python` + `pynvim` | Neovim Python 플러그인(UltiSnips 스니펫) | 스니펫이 동작하지 않고 `:checkhealth` 에 경고 |
| Nerd Font | 프롬프트·Neovim 아이콘 | 아이콘이 네모로 깨짐 |

## 설치

```bash
git clone https://github.com/liks79/dot-files.git ~/dot-files && cd ~/dot-files
./install.sh -n     # 먼저 dry-run 으로 확인
./install.sh        # 전체 설치 (심볼릭 링크)
```

기존에 같은 경로의 파일이 있으면 **같은 디렉터리에 `<이름>_<yyyymmdd>`** 로 먼저 백업(예: `~/.zshrc_20261202`)한 뒤 링크합니다. 같은 날 백업이 이미 있으면 `_1`, `_2` … 가 붙어 덮어쓰지 않습니다.

제거(`-u`)하면 링크만 지우고 백업 파일은 남겨 두며, 백업 위치를 알려줍니다. 상위 디렉터리가 이미 이 저장소로 링크된 경우(stow 방식)에는 그대로 둡니다.

특정 패키지만: `./install.sh zsh tmux` · 제거: `./install.sh -u` · 목록: `./install.sh -l` · neovim 의존성(pynvim venv) 자동 구성: `./install.sh -d`

## 설치 후 마무리

새 터미널을 열거나 `exec zsh` 로 셸을 다시 시작한 뒤 진행하세요. 그래야 nvm 과 brew 경로가 잡힙니다.

```bash
# 1) Node LTS 설치 (coc.nvim)
nvm install --lts

# 2) Neovim 용 Python venv + pynvim (~/.local/share/nvim/venv)
./install.sh -d nvim

# 3) git 사용자 정보
cp git/.gitconfig.local.example ~/.gitconfig.local   # 열어서 name / email 입력

# 4) Neovim 을 한 번 실행하면 플러그인이 자동으로 설치됩니다
nvim
```

머신마다 다른 셸 설정이 있으면 `cp zsh/.config/zsh/local.zsh.example ~/.config/zsh/local.zsh` 로 만들어 쓰세요.

## 구성

각 디렉터리는 `$HOME` 구조를 그대로 본뜬 "패키지"입니다 (GNU stow 호환).

| 패키지 | 링크되는 파일 | 설명 |
|---|---|---|
| `zsh` | `~/.zshrc`, `~/.zshenv`, `~/.config/zsh/*.zsh` | oh-my-zsh(선택) + starship/zoxide, vi 모드, 모듈형 설정 |
| `fzf` | `~/.config/fzf/fzf.zsh` | 키바인딩/자동완성, fd·bat 연동 미리보기 |
| `tmux` | `~/.tmux.conf` | prefix `C-a`, vim 스타일 이동, 팝업(파일 피커), 상태바 |
| `nvim` | `~/.config/nvim/init.vim` | vim-plug 자동 부트스트랩, fzf.vim/coc/NERDTree/lazygit 등 |
| `git` | `~/.gitconfig`, `~/.config/git/ignore` | 공용 설정 (이름/이메일은 `~/.gitconfig.local`) |
| `starship` | `~/.config/starship.toml` | 프롬프트 ([starship 프롬프트 설정](#starship-프롬프트-설정)) |
| `terminal` | ghostty / alacritty 설정 | 한글 폰트 fallback, URL hint |
| `bin` | `~/.local/bin/tmux-file-picker` | `prefix + C-f` 로 쓰는 fzf 파일 선택 스크립트 |

## Neovim 의존성 확인

Neovim 의 `coc.nvim` 등 플러그인은 **Node** 와 **Python + pynvim 패키지**가 있어야 정상 동작합니다. 설치 방법은 [사전 준비](#사전-준비)의 7·8단계와 [설치 후 마무리](#설치-후-마무리)를 보세요. `install.sh` 는 nvim 패키지를 링크하기 전에 이 둘을 점검하고, 없으면 설치 방법을 안내합니다.

Neovim 안에서 다음 명령으로 확인합니다.

```vim
:checkhealth provider
:CocInfo
```

`init.vim` 은 `./install.sh -d` 로 만든 venv(없으면 `~/.pyenv/versions/neovim3`)를 `g:python3_host_prog` 로 자동 지정합니다. coc 확장은 필요에 따라 `:CocInstall coc-json coc-pyright coc-tsserver` 로 설치하세요.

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

## 키 바인딩 요약

| 도구 | 키 | 동작 |
|---|---|---|
| tmux | — | [tmux 키 설정](#tmux-키-설정) 섹션 참고 |
| zsh | — | [zsh 키 설정](#zsh-키-설정) 섹션 참고 |
| fzf | — | [fzf 키 설정](#fzf-키-설정) 섹션 참고 |
| nvim | — | [Neovim 키 설정](#neovim-키-설정) 섹션 참고 |

## tmux 키 설정

`tmux/.tmux.conf` 에서 정의한 키입니다.

- **prefix 는 `Ctrl-a`** 입니다(기본값 `Ctrl-b` 대신). 아래 표에서 `prefix x` 는 `Ctrl-a` 를 눌렀다 뗀 뒤 `x` 를 누른다는 뜻입니다.
- 셸이나 앱에 `Ctrl-a` 자체를 보내려면(예: 셸에서 줄 맨 앞으로 이동) `Ctrl-a` 를 두 번 누릅니다.
- **반복 가능** 표시가 있는 키는 prefix 를 한 번만 누르고 이어서 여러 번 누를 수 있습니다(기본 0.5초 안에).
- 창과 pane 번호는 0이 아니라 **1부터** 시작하고, 창을 닫으면 번호가 다시 매겨집니다.

### 기본

| 키 | 동작 |
|---|---|
| `prefix r` | 설정 파일(`~/.tmux.conf`) 다시 읽기 |
| `prefix Ctrl-a` | `Ctrl-a` 를 현재 pane 으로 전달 |

### 창(window) · pane 만들기

새 창과 분할한 pane 은 모두 **현재 pane 의 디렉터리**에서 시작합니다.

| 키 | 동작 |
|---|---|
| `prefix c` | 새 창 |
| `prefix -` 또는 `prefix "` | 위아래로 분할 (새 pane 이 아래) |
| `prefix \|` 또는 `prefix %` | 좌우로 분할 (새 pane 이 오른쪽) |

### pane 이동 · 크기 조절

| 키 | 동작 |
|---|---|
| `Ctrl-h` / `Ctrl-j` / `Ctrl-k` | 왼쪽 / 아래 / 위 pane 으로 이동 (prefix 없이) |
| `prefix h` / `j` / `k` / `l` | 왼쪽 / 아래 / 위 / 오른쪽 pane 으로 이동 |
| `prefix H` / `J` / `K` / `L` | pane 크기를 왼쪽 / 아래 / 위 / 오른쪽으로 5칸 조절 (반복 가능) |

prefix 없는 `Ctrl-h/j/k` 는 현재 pane 에서 vim/nvim 이 실행 중이면 tmux 가 가로채지 않고 그대로 넘깁니다. nvim 은 같은 키로 nvim 창을 이동하므로([Neovim 키 설정](#neovim-키-설정) 참고), 하나의 키로 nvim 창과 tmux pane 을 오갈 수 있습니다.

- `Ctrl-l` 은 셸의 화면 지우기로 쓰도록 남겨 두었습니다. 오른쪽 pane 이동은 `prefix l` 을 쓰세요.
- 셸에서 `Ctrl-k`(커서 뒤 지우기)는 pane 이동에 쓰이므로 동작하지 않습니다.

### 창 전환

| 키 | 동작 |
|---|---|
| `prefix Ctrl-h` / `prefix Ctrl-l` | 이전 / 다음 창 (반복 가능) |

### 복사 모드 (vi 방식)

| 키 | 동작 |
|---|---|
| `prefix Esc` | 복사 모드 시작 (기본 키 `prefix [` 도 그대로 동작) |
| `v` | 선택 시작 |
| `Ctrl-v` | 사각형 선택 전환 |
| `y` | 선택 영역을 복사하고 복사 모드 종료 |
| `q` | 복사 모드 종료 (tmux 기본) |
| `prefix p` | 복사한 내용 붙여넣기 |

복사 모드 안에서는 `h/j/k/l`, `w/b`, `/`(검색) 같은 vi 이동 키를 씁니다. 마우스가 켜져 있어서 휠을 위로 굴리면 자동으로 복사 모드로 들어가 스크롤되고, 드래그로 선택하거나 pane 경계를 끌어 크기를 바꿀 수도 있습니다.

### 팝업

| 키 | 동작 | 필요 |
|---|---|---|
| `prefix Ctrl-f` | 파일 선택 팝업. 고른 파일 경로를 현재 pane 에 입력 | `fd`, `fzf` (`bin` 패키지의 `tmux-file-picker`) |
| `prefix Ctrl-e` | 현재 디렉터리에서 임시 셸 팝업. `exit` 로 닫힘 | — |
| `prefix Ctrl-t` | Claude Code 기록을 검색해 현재 pane 에 붙여넣기 (`Esc` 로 취소) | `cc-hist` (없으면 이 키는 등록되지 않음) |

`prefix Ctrl-f` 로 고른 경로는 셸 이스케이프되어 입력됩니다. 현재 pane 에서 Claude Code, Gemini, Codex 가 실행 중이면 대신 `@경로` 형식으로 입력됩니다.

## zsh 키 설정

`zsh/.zshrc` 에서 정한 키입니다. oh-my-zsh 설치 여부와 관계없이 같게 동작합니다.

### vi 모드

명령줄 편집은 **vi 방식**(`bindkey -v`)입니다. 셸은 입력 모드로 시작하고, `Esc` 를 누르면 일반 모드로 바뀝니다. `Esc` 후 모드 전환 대기 시간은 0.1초(`KEYTIMEOUT=10`)라 바로 전환됩니다.

| 모드 | 키 | 동작 |
|---|---|---|
| 입력 | `Esc` | 일반 모드로 전환 |
| 입력 | `↑` / `↓` | 이전 / 다음 명령 기록 |
| 입력 | `Ctrl-w` / `Ctrl-u` | 단어 지우기 / 줄 지우기 |
| 입력 | `Ctrl-l` | 화면 지우기 |
| 일반 | `i` `a` `A` `I` | 입력 모드로 (vi 와 같음) |
| 일반 | `h` `l` `w` `b` `0` `$` / `x` `dw` `cw` `dd` | 커서 이동 / 편집 (vi 와 같음) |
| 일반 | `k` / `j` | 이전 / 다음 명령 기록 |
| 일반 | `/` / `?` | 명령 기록 검색 (뒤로 / 앞으로) |
| 일반 | `v` | 비주얼 모드 (선택) |

#### `Ctrl-a`, `Ctrl-e` 가 동작하지 않는 이유

다른 셸에서 많이 쓰는 두 키는 다음 뜻입니다.

| 키 | 동작 | 기억하는 법 |
|---|---|---|
| `Ctrl-a` | 커서를 명령줄 **맨 앞**으로 | a 는 알파벳의 처음 |
| `Ctrl-e` | 커서를 명령줄 **맨 끝**으로 | e 는 end |

예를 들어 긴 명령 앞에 `sudo` 를 붙일 때 `Ctrl-a` 로 한 번에 맨 앞으로 갑니다. 이 키들은 Emacs 편집기에서 온 것이고, bash 와 zsh 의 기본 편집 방식(emacs 모드)에 들어 있어 널리 익숙합니다.

zsh 의 명령줄 편집 방식은 두 가지입니다.

- **emacs 모드**: zsh 의 기본값. `Ctrl-a`, `Ctrl-e`, `Ctrl-k`, `Ctrl-p` 같은 키가 정해져 있습니다.
- **vi 모드**: vi 처럼 입력 모드와 일반 모드를 오갑니다. 줄 맨 앞·끝은 일반 모드에서 `0` / `$` 로 갑니다.

이 설정은 `.zshrc` 의 `bindkey -v` 로 vi 모드를 씁니다. vi 모드의 입력 상태에는 emacs 식 키가 거의 없어서, `Ctrl-a` · `Ctrl-e` 를 누르면 아무 동작 없이 그 문자가 그대로 입력됩니다. 같은 이유로 `Ctrl-k`(커서 뒤 지우기)와 `Ctrl-p` / `Ctrl-n`(기록 이동)도 동작하지 않습니다. 대신 이렇게 씁니다.

- 줄 맨 앞 / 끝: `Esc` 후 `0` / `$` (입력 모드로 바로 들어가려면 `I` / `A`)
- 기록 이동: `↑` / `↓`

tmux 안에서는 이유가 하나 더 있습니다. `Ctrl-a` 가 tmux prefix 라서 tmux 가 먼저 가져가므로, 셸까지 보내려면 `Ctrl-a` 를 두 번 눌러야 합니다. `Ctrl-e` 는 tmux 와 상관없습니다. 마찬가지로 tmux 안에서는 `Ctrl-h/j/k` 가 pane 이동에 쓰입니다([tmux 키 설정](#tmux-키-설정) 참고).

vi 모드는 그대로 두고 입력 상태에서 두 키만 쓰고 싶다면, `~/.config/zsh/local.zsh` 에 다음 줄을 추가하세요.

```zsh
bindkey -M viins '^A' beginning-of-line '^E' end-of-line
```

### fzf 검색 키

`Ctrl-t`, `Ctrl-r`, `Alt-c`, `**<Tab>` 같은 fzf 검색 키는 [fzf 키 설정](#fzf-키-설정) 섹션에 정리했습니다.

## fzf 키 설정

fzf 는 목록에서 글자를 입력해 걸러 고르는 검색 도구입니다. 이 설정에서는 세 곳에서 씁니다.

| 쓰는 곳 | 여는 키 | 설정 파일 |
|---|---|---|
| zsh 명령줄 | `Ctrl-t` `Ctrl-r` `Alt-c` `**<Tab>` | `fzf/.config/fzf/fzf.zsh` |
| tmux 팝업 | `prefix Ctrl-f` | `bin/.local/bin/tmux-file-picker` |
| Neovim | `\f` `\b` `\w` `\h` `\a` | `nvim/.config/nvim/init.vim` (fzf.vim) |

fzf 화면 모양과 화면 안의 키(`FZF_DEFAULT_OPTS`)는 세 곳에 모두 똑같이 적용됩니다. 검색창이 위에 있고, 터미널 높이의 60% 만 쓰며 테두리가 있습니다.

### zsh 명령줄에서

vi 입력 모드와 일반 모드 모두에서 동작합니다.

| 키 | 동작 |
|---|---|
| `Ctrl-t` | 파일을 골라 커서 위치에 경로 입력. `Tab` 으로 여러 개 선택. 오른쪽에 파일 미리보기(`bat`) |
| `Ctrl-r` | 명령 기록 검색. 고른 명령을 명령줄에 넣음(바로 실행하지 않음). 아래쪽에 긴 명령 전체 미리보기 |
| `Alt-c` | 디렉터리를 골라 그 디렉터리로 `cd`. 미리보기로 하위 구조 표시(`tree` 또는 `lsd`) |
| `**` 뒤 `Tab` | 경로 자동완성을 fzf 로. 예: `vim **<Tab>`, `cd src/**<Tab>` |
| 명령별 자동완성 | `kill <Tab>` 은 프로세스, `ssh **<Tab>` 은 호스트, `export **<Tab>` · `unset **<Tab>` 은 환경변수를 fzf 로 선택 |

`fd` 가 설치되어 있으면 파일·디렉터리 목록은 숨김 파일을 포함하되 `.gitignore` 에 있는 것과 `.git` 은 빼고 보여줍니다.

### tmux 에서

| 키 | 동작 |
|---|---|
| `prefix Ctrl-f` | 현재 pane 의 디렉터리에서 파일을 고르는 팝업. `Tab` 으로 여러 개 선택, `Enter` 를 누르면 경로가 현재 pane 에 입력됨. 오른쪽에 파일 미리보기 |

현재 pane 에서 Claude Code, Gemini, Codex 가 실행 중이면 경로가 `@경로` 형식으로 입력됩니다. `fd` 가 필요합니다. 자세한 내용은 [tmux 키 설정](#tmux-키-설정)의 팝업 표를 보세요.

### Neovim 에서 (fzf.vim)

| 키 | 동작 |
|---|---|
| `\f` | 파일 검색 (`:Files`) |
| `\b` | 열린 버퍼 (`:Buffers`). 이미 열린 창이 있으면 그 창으로 이동 |
| `\w` | 열린 창 (`:Windows`) |
| `\h` | `:` 명령 실행 기록 (`:History:`) |
| `\a` | 파일 내용 검색 (`:Ag`, `ag` 필요). 검색어를 입력하고 Enter |

Neovim 의 fzf 화면에서는 파일을 여는 방식을 고를 수 있습니다(fzf.vim 기본 키).

| 키 | 동작 |
|---|---|
| `Enter` | 현재 창에서 열기 |
| `Ctrl-t` | 새 탭에서 열기 |
| `Ctrl-x` | 위아래로 나눈 창에서 열기 |
| `Ctrl-v` | 좌우로 나눈 창에서 열기 |

### fzf 화면 안에서 쓰는 키

| 키 | 동작 |
|---|---|
| `↑` `↓` 또는 `Ctrl-p` `Ctrl-n` | 항목 이동 |
| `Tab` / `Shift-Tab` | 현재 항목을 선택·해제하고 아래 / 위로 이동 (여러 개 고를 수 있는 곳에서) |
| `Enter` / `Esc` | 선택 / 취소 |
| `Ctrl-w` | 검색어를 단어 단위로 지우기 |
| `Ctrl-/` | 미리보기 창 보이기·숨기기 |
| `?` | 미리보기 창 보이기·숨기기 (zsh 의 `Ctrl-t`, `Ctrl-r` 에서만) |
| `Ctrl-u` / `Ctrl-d` | 미리보기를 반 페이지 위 / 아래로 스크롤 |

주의할 점:

- **tmux 안의 셸에서는 `Ctrl-j` / `Ctrl-k` 로 항목을 이동할 수 없습니다.** fzf 기본 키이지만, tmux 가 이 키를 pane 이동에 쓰기 때문에 fzf 대신 옆 pane 으로 넘어갑니다. `Ctrl-n` / `Ctrl-p` 나 화살표를 쓰세요. tmux 팝업(`prefix Ctrl-f`)과 Neovim 안의 fzf 에서는 `Ctrl-j` / `Ctrl-k` 도 동작합니다.
- zsh 의 `Ctrl-t` 와 `Ctrl-r` 에서는 `?` 가 미리보기 전환에 쓰여, 검색어에 `?` 를 입력할 수 없습니다.
- `Ctrl-u` 를 미리보기 스크롤에 쓰므로, fzf 기본 동작인 "검색어 전체 지우기"는 쓸 수 없습니다. `Ctrl-w` 로 단어 단위로 지우세요.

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

## starship 프롬프트 설정

[starship](https://starship.rs) 은 명령줄 앞에 표시되는 프롬프트를 만들어 주는 도구입니다. 현재 디렉터리, git 브랜치, 사용 중인 언어 버전 등을 상황에 맞게 보여줍니다. 설정 파일은 `starship/.config/starship.toml` 입니다.

### 적용 방식

- `zsh/.config/zsh/tools.zsh` 에서 starship 이 설치되어 있을 때만 켭니다.
- starship 이 있으면 oh-my-zsh 테마(`robbyrussell`) 대신 starship 프롬프트가 나옵니다. starship 이 없으면 oh-my-zsh 테마가, oh-my-zsh 도 없으면 zsh 기본 프롬프트가 나옵니다.
- 설정 파일에 적지 않은 부분은 모두 starship 기본값을 따릅니다.

### 기본 모양

프롬프트는 두 줄입니다. 첫 줄에 정보가, 둘째 줄에 입력 위치 표시가 나옵니다.

```text
user in 🌐 host in on ⎈ dev-cluster (backend) proj on  main via 🐍 v3.13.5 (venv)
❯
```

| 부분 | 언제 보이나 |
|---|---|
| `user in 🌐 host` | SSH 로 접속했거나 root 일 때만 |
| `⎈ dev-cluster (backend)` | kubeconfig 에 현재 컨텍스트가 있을 때 ([아래](#kubernetes-표시) 참고) |
| `proj` / `~/proj` | 현재 디렉터리. git 저장소 안에서는 저장소 기준 경로로 줄여 보여줌 |
| `on  main` | git 저장소 안일 때 브랜치 |
| `via 🐍 v3.13.5 (venv)` | 언어 버전과 가상환경. 해당 언어 파일이 있거나 venv 가 켜져 있을 때 |
| `❯` / `❮` | 입력 위치. 직전 명령이 실패하면 빨간색 |

마지막 줄의 기호는 zsh vi 모드에 따라 바뀝니다. 입력 모드에서는 `❯`, `Esc` 를 눌러 일반 모드가 되면 `❮` 로 바뀝니다([zsh 키 설정](#zsh-키-설정) 참고).

git 브랜치 기호(``) 같은 일부 기호는 **Nerd Font** 가 있어야 제대로 보입니다. 터미널 글꼴을 Nerd Font 로 설정하세요. 쿠버네티스 기호 `⎈` 와 이모지는 일반 글꼴로도 보입니다.

### kubernetes 표시

starship 기본값에서는 kubernetes 표시가 꺼져 있습니다. 이 설정에서는 켜고, 모양을 바꿨습니다.

```toml
[kubernetes]
format = 'on [⎈ $context \($namespace\)](blue bold) '
disabled = false
```

| 항목 | 뜻 |
|---|---|
| `disabled = false` | kubernetes 표시 켜기 (기본값은 `true`) |
| `$context` | 현재 kubectl 컨텍스트 이름 |
| `$namespace` | 그 컨텍스트에 지정된 namespace |
| `(blue bold)` | 굵은 파란색으로 표시 |

- `~/.kube/config` (또는 `$KUBECONFIG`)에 현재 컨텍스트가 있으면 **어느 디렉터리에서나** 표시됩니다. kubeconfig 가 없으면 표시되지 않습니다.
- 컨텍스트에 namespace 가 지정되어 있지 않으면 `⎈ dev-cluster ()` 처럼 빈 괄호가 나옵니다.

### 바꾸고 싶을 때

- 이 머신에서만 다르게 쓰려면 다른 설정 파일을 만들고 `~/.config/zsh/local.zsh` 에서 `export STARSHIP_CONFIG=~/.config/starship.local.toml` 로 지정하세요.
- 현재 적용된 전체 설정은 `starship print-config`, 프롬프트 각 부분이 무엇인지는 `starship explain` 으로 볼 수 있습니다.
- 모듈별 옵션은 [starship 설정 문서](https://starship.rs/config/)를 참고하세요.

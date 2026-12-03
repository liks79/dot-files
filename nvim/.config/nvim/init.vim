" =============================================================================
" Neovim config (vim-plug based)
"
" Dependencies (optional but recommended):
"   fzf, ripgrep (rg), the_silver_searcher (ag), bat, delta, lazygit,
"   ctags, node (for coc.nvim), a Nerd Font (for devicons / airline)
"
" First launch bootstraps vim-plug and installs plugins automatically.
" Machine-specific overrides: ~/.config/nvim/local.vim (git-ignored, optional)
" =============================================================================

" ----- Basic options ---------------------------------------------------------
set nocompatible
set showmatch               " highlight matching bracket
set ignorecase              " case-insensitive search
set smartcase               " ...unless the pattern has uppercase
set hlsearch                " highlight search results
set incsearch               " incremental search
set tabstop=4               " columns occupied by a tab
set softtabstop=4
set shiftwidth=4            " width for autoindent
set expandtab               " tabs -> spaces
set autoindent
set number                  " line numbers
set cursorline              " highlight current line
set colorcolumn=80          " 80-column guide
set wildmode=longest,list   " bash-like tab completion
set mouse=a                 " mouse support
set clipboard=unnamedplus   " use system clipboard
set ttyfast
filetype plugin indent on
syntax on

" set spell                 " spell check
" set noswapfile            " do not create swap files

" ----- Plugins ---------------------------------------------------------------
let s:plug_dir  = stdpath('data') . '/plugged'
let s:plug_file = stdpath('data') . '/site/autoload/plug.vim'

" Bootstrap vim-plug when missing (needs curl + network)
if empty(glob(s:plug_file)) && executable('curl') && empty($NVIM_NO_PLUG_BOOTSTRAP)
  silent execute '!curl -fLo ' . shellescape(s:plug_file) . ' --create-dirs '
        \ . 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
  autocmd VimEnter * ++once PlugInstall --sync | source $MYVIMRC
endif

if !empty(glob(s:plug_file))
  " site/ may not be in 'runtimepath' yet right after bootstrapping
  if !exists('*plug#begin') | execute 'source ' . fnameescape(s:plug_file) | endif
  call plug#begin(s:plug_dir)
    " Look & feel
    Plug 'dracula/vim', { 'as': 'dracula' }
    Plug 'ryanoasis/vim-devicons'
    Plug 'vim-airline/vim-airline'
    Plug 'vim-airline/vim-airline-themes'
    Plug 'mhinz/vim-startify'

    " Navigation / search
    Plug 'scrooloose/nerdtree'
    Plug 'majutsushi/tagbar'
    Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
    Plug 'junegunn/fzf.vim'        " :Files / :Buffers / :Ag ... (fzf above is its core)

    " Editing
    Plug 'tpope/vim-commentary'    " gc{motion} / gcc / \/
    Plug 'tpope/vim-surround'
    Plug 'SirVer/ultisnips'
    Plug 'honza/vim-snippets'
    Plug 'djoshea/vim-autoread'

    " Completion / LSP (requires node)
    Plug 'neoclide/coc.nvim', { 'branch': 'release' }

    " Git / terminal
    Plug 'tpope/vim-fugitive'
    Plug 'kdheepak/lazygit.nvim'
    Plug 'voldikss/vim-floaterm'

    " Languages
    Plug 'hashivim/vim-terraform'
    Plug 'raimon49/requirements.txt.vim'
  call plug#end()
endif

" ----- Plugin settings -------------------------------------------------------
let g:airline_powerline_fonts = 1

" vim-floaterm: \o = "open terminal" (\f is :Files, \t is tabs/tagbar)
let g:floaterm_keymap_new    = '<Leader>ot'
let g:floaterm_keymap_prev   = '<Leader>op'
let g:floaterm_keymap_next   = '<Leader>on'
let g:floaterm_keymap_toggle = '<Leader>oo'

" fzf.vim
let g:fzf_buffers_jump = 1                 " jump to existing window if possible
let g:fzf_tags_command = 'ctags -R'
let g:fzf_commands_expect = 'alt-enter,ctrl-x'
let g:fzf_commits_log_options =
      \ '--graph --color=always --format="%C(auto)%h%d %s %C(black)%C(bold)%cr"'

" Python host (needs the `pynvim` package). Prefer the venv created by
" `./install.sh -d`, fall back to a pyenv virtualenv named neovim3.
for s:py_host in [stdpath('data') . '/venv/bin/python', expand('~/.pyenv/versions/neovim3/bin/python')]
  if filereadable(s:py_host)
    let g:python3_host_prog = s:py_host
    break
  endif
endfor

" coc.nvim needs node; install extensions you use, e.g.
"   :CocInstall coc-json coc-pyright coc-tsserver

" ----- Key mappings (leader = \ by default) ----------------------------------
" Keep leader maps prefix-free (no map may be the start of another), otherwise
" the shorter one waits 'timeoutlen' before firing. Prefixes in use:
"   \n NERDTree  \t tabs/tagbar  \o floaterm  \g git  \r \c coc
"   single keys: \1-\0 \b \w \f \h \a \/
" NERDTree
nnoremap <leader>nt :NERDTreeToggle<CR>
nnoremap <leader>nn :NERDTreeFocus<CR>
nnoremap <leader>nf :NERDTreeFind<CR>

" Tabs
noremap <leader>1 1gt
noremap <leader>2 2gt
noremap <leader>3 3gt
noremap <leader>4 4gt
noremap <leader>5 5gt
noremap <leader>6 6gt
noremap <leader>7 7gt
noremap <leader>8 8gt
noremap <leader>9 9gt
noremap <leader>0 :tablast<CR>
nnoremap <A-Left>   :tabprevious<CR>
nnoremap <A-Right>  :tabnext<CR>
nnoremap <leader>tn :tabnew<CR>

" Tagbar / fzf / comment / lazygit
nnoremap <leader>tb :TagbarToggle<CR>
nnoremap <leader>b  :Buffers<CR>
nnoremap <leader>w  :Windows<CR>
nnoremap <leader>f  :Files<CR>
nnoremap <leader>h  :History:<CR>
nnoremap <leader>a  :Ag<Space>
nnoremap <leader>/  :Commentary<CR>
xnoremap <leader>/  :Commentary<CR>
nnoremap <leader>gg :LazyGit<CR>

" Window moves with Ctrl+h/j/k/l (tmux passes these through to (n)vim)
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" ----- coc.nvim (only when the plugin is installed) -------------------------
if exists('g:plugs') && has_key(g:plugs, 'coc.nvim') && isdirectory(g:plugs['coc.nvim'].dir)
  set updatetime=300
  set signcolumn=yes

  " <Tab>/<S-Tab> cycle completion, <CR> confirms the selected item
  function! s:check_back_space() abort
    let col = col('.') - 1
    return !col || getline('.')[col - 1] =~# '\s'
  endfunction
  inoremap <silent><expr> <Tab>
        \ coc#pum#visible() ? coc#pum#next(1) :
        \ <SID>check_back_space() ? "\<Tab>" : coc#refresh()
  inoremap <expr> <S-Tab> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"
  inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#confirm() : "\<CR>"

  " Navigation / docs / refactor
  nmap <silent> gd <Plug>(coc-definition)
  nmap <silent> gy <Plug>(coc-type-definition)
  nmap <silent> gi <Plug>(coc-implementation)
  nmap <silent> gr <Plug>(coc-references)
  nmap <silent> [g <Plug>(coc-diagnostic-prev)
  nmap <silent> ]g <Plug>(coc-diagnostic-next)
  nmap <leader>rn <Plug>(coc-rename)
  nmap <leader>ca <Plug>(coc-codeaction-cursor)
  nnoremap <silent> K :call CocActionAsync('doHover')<CR>
endif

" ----- Local overrides -------------------------------------------------------
let s:local = stdpath('config') . '/local.vim'
if filereadable(s:local)
  execute 'source ' . fnameescape(s:local)
endif

" Vim 9.1+ 零插件（内置 Flexoki Light；沿用 defaults.vim 与内置 packadd）
" 约束：不开 undofile/textwidth；不覆盖 0/,/C-h/j/k/l；终端真彩样式须用 cterm=

" 1. Vim 9.1 内置可选包（须在 defaults.vim 开启 filetype 之前加入 runtimepath）
for s:pkg in ['comment', 'nohlsearch', 'matchit', 'editorconfig', 'hlyank']
  silent! execute 'packadd!' s:pkg
endfor
unlet s:pkg

" 2. 官方基础默认（nocompatible / filetype / syntax / 安全光标恢复 / :DiffOrig）
unlet! skip_defaults_vim
silent! source $VIMRUNTIME/defaults.vim

" 3. 终端、编码与文件
set encoding=utf-8
set fileencodings=ucs-bom,utf-8,gb18030,latin1
set ttimeoutlen=10
set hidden
set confirm
set autoread
set nobackup noswapfile

augroup user_autoread
  autocmd!
  autocmd FocusGained,BufEnter * if mode() !=# 'c' | silent! checktime | endif
augroup END

" 4. 编辑、搜索与界面
set number
set cursorline
set wrap linebreak breakindent
set smoothscroll
set autoindent expandtab tabstop=4 shiftwidth=4 softtabstop=-1
set ignorecase smartcase hlsearch
set splitbelow splitright
set wildignorecase
set wildoptions=pum
let &fillchars = 'vert:│,eob: '
set laststatus=2
let &statusline = ' %f %m%r%h%w%=%{&filetype !=# "" ? &filetype : "text"} │ %{&fileencoding !=# "" ? &fileencoding : &encoding}[%{&fileformat}] │ %l:%c %p%% '

" 5. 命令与快捷键（零入侵原生键位）
command! W execute 'write !sudo tee ' . shellescape(expand('%'), 1) . ' >/dev/null' | edit!
let mapleader = ' '
nnoremap <expr> j v:count == 0 ? 'gj' : 'j'
nnoremap <expr> k v:count == 0 ? 'gk' : 'k'
xnoremap <expr> j v:count == 0 ? 'gj' : 'j'
xnoremap <expr> k v:count == 0 ? 'gk' : 'k'
nnoremap Y y$
vnoremap < <gv
vnoremap > >gv
nnoremap <leader>w :update<CR>
nnoremap <leader>q :quit<CR>
nnoremap <silent> <leader><Space> :nohlsearch<CR>

function! s:osc52(text) abort
  let l:b64 = exists('*base64_encode')
        \ ? base64_encode(str2blob(split(a:text, "\n", 1)))
        \ : substitute(system('base64', a:text), '\n', '', 'g')
  call echoraw("\<Esc>]52;c;" . l:b64 . "\x07")
endfunction
xnoremap <silent> <leader>y y:call <SID>osc52(@")<CR>
nnoremap <silent> <leader>yy yy:call <SID>osc52(@")<CR>

" 6. Flexoki Light 配色（内置完整 UI 高亮，禁用 colorresp 自动覆盖）
let g:loaded_colorresp = 1
unlet! g:colors_name
set background=light
if has('termguicolors')
  if empty(&t_8f) | let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum" | endif
  if empty(&t_8b) | let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum" | endif
  set termguicolors
endif
if !exists('g:syntax_on') | syntax enable | endif

if exists('&termguicolors') && &termguicolors
  hi clear
  if exists('g:syntax_on') | syntax reset | endif

  " 基础与界面
  hi Normal        guifg=#100F0F guibg=NONE    cterm=NONE
  hi NonText       guifg=#B7B5AC guibg=NONE    cterm=NONE
  hi SpecialKey    guifg=#B7B5AC guibg=NONE    cterm=NONE
  hi LineNr        guifg=#B7B5AC guibg=NONE    cterm=NONE
  hi CursorLine    guifg=NONE    guibg=#F2F0E5 cterm=NONE
  hi CursorLineNr  guifg=#100F0F guibg=#F2F0E5 cterm=bold
  hi SignColumn    guifg=#878580 guibg=NONE    cterm=NONE
  hi FoldColumn    guifg=#878580 guibg=NONE    cterm=NONE
  hi Folded        guifg=#6F6E69 guibg=#F2F0E5 cterm=NONE
  hi ColorColumn   guifg=NONE    guibg=#F2F0E5 cterm=NONE
  hi Visual        guifg=NONE    guibg=#DCE7F3 cterm=NONE
  hi MatchParen    guifg=#100F0F guibg=#DAD8CE cterm=bold
  hi StatusLine    guifg=#100F0F guibg=#E6E4D9 cterm=NONE
  hi StatusLineNC  guifg=#878580 guibg=#F2F0E5 cterm=NONE
  hi VertSplit     guifg=#CECDC3 guibg=NONE    cterm=NONE
  hi TabLine       guifg=#6F6E69 guibg=#F2F0E5 cterm=NONE
  hi TabLineSel    guifg=#205EA6 guibg=#DCE7F3 cterm=bold
  hi TabLineFill   guifg=NONE    guibg=#F2F0E5 cterm=NONE
  hi Pmenu         guifg=#100F0F guibg=#F2F0E5 cterm=NONE
  hi PmenuSel      guifg=#205EA6 guibg=#DCE7F3 cterm=bold
  hi PmenuSbar     guifg=NONE    guibg=#E6E4D9 cterm=NONE
  hi PmenuThumb    guifg=NONE    guibg=#B7B5AC cterm=NONE
  hi WildMenu      guifg=#205EA6 guibg=#DCE7F3 cterm=bold
  hi Directory     guifg=#205EA6 guibg=NONE    cterm=NONE
  hi Title         guifg=#100F0F guibg=NONE    cterm=bold
  hi ErrorMsg      guifg=#AF3029 guibg=NONE    cterm=bold
  hi WarningMsg    guifg=#BC5215 guibg=NONE    cterm=bold
  hi ModeMsg       guifg=#205EA6 guibg=NONE    cterm=bold
  hi MoreMsg       guifg=#66800B guibg=NONE    cterm=bold
  hi Question      guifg=#66800B guibg=NONE    cterm=bold

  " 搜索与 Diff
  hi Search        guifg=#100F0F guibg=#FCEEB8 cterm=NONE
  hi IncSearch     guifg=#100F0F guibg=#D0A215 cterm=bold
  hi CurSearch     guifg=#100F0F guibg=#D0A215 cterm=bold
  hi DiffAdd       guifg=NONE    guibg=#EDEECF cterm=NONE
  hi DiffChange    guifg=NONE    guibg=#DCE7F3 cterm=NONE
  hi DiffDelete    guifg=#AF3029 guibg=#FFE1D5 cterm=NONE
  hi DiffText      guifg=#100F0F guibg=#B8D4EE cterm=bold

  " 语法高亮（Keyword/Conditional/Repeat/Label/Exception 等已由 syncolor 默认链接）
  hi Comment       guifg=#878580 guibg=NONE    cterm=NONE
  hi Constant      guifg=#AD8301 guibg=NONE    cterm=NONE
  hi String        guifg=#24837B guibg=NONE    cterm=NONE
  hi Character     guifg=#24837B guibg=NONE    cterm=NONE
  hi Number        guifg=#5E409D guibg=NONE    cterm=NONE
  hi Boolean       guifg=#A02F6F guibg=NONE    cterm=NONE
  hi Identifier    guifg=#205EA6 guibg=NONE    cterm=NONE
  hi Function      guifg=#BC5215 guibg=NONE    cterm=NONE
  hi Statement     guifg=#66800B guibg=NONE    cterm=NONE
  hi Operator      guifg=#6F6E69 guibg=NONE    cterm=NONE
  hi Special       guifg=#6F6E69 guibg=NONE    cterm=NONE
  hi SpecialChar   guifg=#A02F6F guibg=NONE    cterm=NONE
  hi Tag           guifg=#24837B guibg=NONE    cterm=NONE
  hi PreProc       guifg=#A02F6F guibg=NONE    cterm=NONE
  hi Include       guifg=#AF3029 guibg=NONE    cterm=NONE
  hi Type          guifg=#66800B guibg=NONE    cterm=NONE
  hi StorageClass  guifg=#BC5215 guibg=NONE    cterm=NONE
  hi Structure     guifg=#BC5215 guibg=NONE    cterm=NONE
  hi Typedef       guifg=#BC5215 guibg=NONE    cterm=NONE
  hi Underlined    guifg=#205EA6 guibg=NONE    cterm=underline
  hi Error         guifg=#AF3029 guibg=#FFE1D5 cterm=bold
  hi Todo          guifg=#A02F6F guibg=#FCEEB8 cterm=bold
  hi Added         guifg=#66800B guibg=NONE    cterm=NONE
  hi Removed       guifg=#AF3029 guibg=NONE    cterm=NONE
  hi Changed       guifg=#BC5215 guibg=NONE    cterm=NONE
endif

{ lib, pkgs, ... }:
let
  bufpicker = pkgs.vimUtils.buildVimPlugin {
    pname = "bufpicker";
    version = "0-unstable-2022-04-09";
    src = pkgs.fetchFromGitHub {
      owner = "yegappan";
      repo = "bufpicker";
      rev = "504af1f37a175ce4356fe2530cab4550f1d96eaa";
      hash = "sha256-8/nkgfxRqgDChUsnO8UVer+2HSdqws+EIuGri1yBklg=";
    };
  };
  # Linux reads day-night.nix's mode file. On Darwin the terminal's answer to
  # t_RB is the only source, and it arrives after startup.
  light =
    if pkgs.stdenv.hostPlatform.isDarwin then
      ''
        function! s:Light() abort
          let l:c = matchlist(v:termrbgresp, 'rgb:\(\x\x\)\x*/\(\x\x\)\x*/\(\x\x\)')
          return !empty(l:c) && str2nr(l:c[1], 16) * 299 + str2nr(l:c[2], 16) * 587 + str2nr(l:c[3], 16) * 114 > 128000
        endfunction
        augroup nord_term
          autocmd!
          autocmd TermResponseAll background if s:Light() | colorscheme nord | endif
        augroup END
      ''
    else
      ''
        function! s:Light() abort
          let l:mode = expand('~/.local/state/day-night/current/mode')
          return filereadable(l:mode) && get(readfile(l:mode), 0, "") ==# 'light'
        endfunction
      '';
in
{
  programs.vim = {
    enable = true;
    defaultEditor = true;

    plugins = with pkgs.vimPlugins; [
      nord-vim
      # vim-syntastic
      ale
      # YouCompleteMe
      vim-easymotion
      indentLine
      # Colored brackets
      rainbow
      vim-airline
      # remove trailing whitespace
      vim-trailing-whitespace
      nerdtree
      fzf-wrapper
      # Buffer explorer
      bufpicker
      # Window swap plugin
      vim-windowswap
      # goyo plugin (reading mode)
      goyo-vim
      vim-tmux-navigator
    ];

    settings = {
      # Enable relative line numbers
      relativenumber = true;
      number = true;
      # Set tabs to 4 spaces
      tabstop = 4;
      shiftwidth = 4;
      expandtab = true;
    };

    extraConfig = lib.mkAfter ''
      " Remap leader to <space>
      let mapleader=" "

      " Set encoding to UTF-8 for YCM
      set encoding=utf-8

      " Remap split navigation shortcut keys
      nnoremap <C-j> <C-W><C-J>
      nnoremap <C-k> <C-W><C-K>
      nnoremap <C-l> <C-W><C-L>
      nnoremap <C-h> <C-W><C-H>

      " Better splitting
      set splitbelow
      set splitright

      " disable viminfo
      let skip_defaults_vim=1
      set viminfo=
      set viminfofile=NONE

      " Copy and paste system clipboard
      " vnoremap <C-c> "*y :let @+=@*<CR>
      " map <C-v> "+P

      " Spell check
      map <Leader>s :setlocal spell! spelllang=en_us<CR>

      " Toggle line numbers with ctrl-N
      highlight LineNr ctermfg=grey
      nmap <C-n> :set invnumber<CR>:set relativenumber!<CR>

      " Map <Leader>S to save as sudo
      noremap <Leader>S :w !sudo tee % > /dev/null <CR>

      " Base64 inline replace
      vnoremap <Leader>atob c<C-r>=system('base64', @")<CR><ESC>
      vnoremap <Leader>btoa c<C-r>=system('base64 --decode', @")<CR><ESC>

      " Reload .vimrc
      noremap <Leader><Leader>r :so $MYVIMRC <CR>

      let g:nord_cursor_line_number_background = 1
      let g:nord_bold_vertical_split_line = 1

      " noremap <Leader>g :YcmCompleter GoTo<CR>

      let g:indentLine_conceallevel = 2
      let g:indentLine_concealcursor = 'nc'
      let g:indentLine_fileTypeExclude = ['json']
      noremap <Leader>i :IndentLinesToggle<CR>

      let g:rainbow_active = 1

      " vim-airline without new split
      set laststatus=2
      " powerline fonts
      let g:airline_powerline_fonts = 1

      " Autoclose
      autocmd bufenter * if (winnr("$") == 1 && exists("b:NERDTree") && b:NERDTree.isTabTree()) | q | endif
      " Open/close NERDTree
      noremap <Leader>f :NERDTreeToggle<Enter>
      " Open/close NERDTree on file
      noremap <Leader>v :NERDTreeFind<CR>
      " Autoopen
      autocmd StdinReadPre * let s:std_in=1
      autocmd VimEnter * if argc() == 0 && !exists("s:std_in") | NERDTree | endif
      autocmd VimEnter * if argc() == 1 && isdirectory(argv()[0]) && !exists("s:std_in") | exe 'NERDTree' argv()[0] | wincmd p | ene | endif
      " Minimalist NERDTree
      let NERDTreeMinimalUI = 1
      let NERDTreeDirArrows = 1

      noremap <Leader>b :BufPicker<CR>

      map <Leader>o :Goyo \| set linebreak<CR>

      " Set colorscheme
      " ANSI colours follow ghostty's light/dark palette
      set notermguicolors

      " nord puts text on ANSI 0/8 and draws it in 7/15, which only works on a
      " dark palette. In light mode, swap those roles.
      let s:fg = {'0': '255', '7': '0', '15': '0'}
      let s:bg = {'0': '252', '8': '255'}
      ${light}
      " Runs again whenever the scheme reloads (:syntax on does that)
      function! s:NordColors() abort
        hi Normal guibg=NONE ctermbg=NONE
        if !s:Light() | return | endif
        for l:h in hlget()
          let l:new = {}
          if has_key(s:fg, get(l:h, 'ctermfg', ""))
            let l:new.ctermfg = s:fg[l:h.ctermfg]
          endif
          if has_key(s:bg, get(l:h, 'ctermbg', ""))
            let l:new.ctermbg = s:bg[l:h.ctermbg]
          endif
          if !empty(l:new)
            call hlset([extend(l:h, l:new)])
          endif
        endfor
      endfunction
      augroup nord_colors
        autocmd!
        autocmd ColorScheme nord call s:NordColors()
      augroup END

      " airline bars also put 8 on accents
      function! NordDayAirline(palette) abort
        if g:airline_theme !=# 'nord' || has_key(a:palette, 'day') || !s:Light()
          return
        endif
        let a:palette.day = {}
        let l:fg = extend({'8': '255'}, s:fg)
        for l:mode in values(a:palette)
          for l:c in values(l:mode)
            if type(l:c) == v:t_list && len(l:c) >= 4
              let l:c[2] = get(l:fg, l:c[2], l:c[2])
              let l:c[3] = get(s:bg, l:c[3], l:c[3])
            endif
          endfor
        endfor
      endfunction
      let g:airline_theme_patch_func = 'NordDayAirline'

      colorscheme nord

      set sts=4

      " yaml settings
      autocmd Filetype yaml setlocal ts=2 sw=2 sts=2 expandtab smartindent
      " json settings
      autocmd Filetype json setlocal ts=2 sw=2 sts=2 expandtab smartindent

      " asm settings
      let asmsyntax="nasm"
      autocmd Filetype asm setlocal ts=8 sw=8 noexpandtab smartindent
      autocmd Filetype nasm setlocal ts=8 sw=8 noexpandtab smartindent

      " make settings
      autocmd Filetype make setlocal noexpandtab
    '';
  };
}

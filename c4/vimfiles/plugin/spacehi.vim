" spacehi.vim -- SpaceHi for C4IX: every tab underlined in red, and spaces
" left at a line's end.
"
"   <F3>, :ToggleSpaceHi   off and on, in every window
"   :SpaceHi, :NoSpaceHi
"   let g:spacehi = 0      (in ~/.vimrc) off until asked for
"
" Written for C4IX after the idea of Adam Lazur's spacehi.vim; none of its
" code is here. The colours are the highlight groups SpaceHiTab and
" SpaceHiEnd, for a colour scheme or a vimrc to set.

if exists('g:loaded_spacehi') || !exists('*matchadd')
  finish
endif
let g:loaded_spacehi = 1
let g:spacehi = get(g:, 'spacehi', 1)

function s:Colours()
  highlight default SpaceHiTab term=underline cterm=underline ctermfg=Red gui=underline guifg=Red
  highlight default SpaceHiEnd term=underline cterm=underline ctermfg=Blue gui=underline guifg=Blue
endfunction

" This window's matches as they should be: on in a file's window, not in
" help, a directory's listing, the quickfix list or a terminal
function s:Window()
  let on = g:spacehi && &buftype ==# '' && &filetype !=# 'netrw'
  if on && !exists('w:spacehi')
    let w:spacehi = [matchadd('SpaceHiTab', '\t', -1), matchadd('SpaceHiEnd', ' \+$', -1)]
  elseif !on && exists('w:spacehi')
    for id in w:spacehi
      silent! call matchdelete(id)
    endfor
    unlet w:spacehi
  endif
endfunction

function s:Set(on)
  let g:spacehi = a:on
  let was = win_getid()
  noautocmd tabdo windo call s:Window()
  noautocmd call win_gotoid(was)
endfunction

command -bar SpaceHi call s:Set(1)
command -bar NoSpaceHi call s:Set(0)
command -bar ToggleSpaceHi call s:Set(!g:spacehi)
if empty(maparg('<F3>', 'n'))
  nnoremap <silent> <F3> :ToggleSpaceHi<CR>
endif

augroup SpaceHi
  autocmd!
  autocmd ColorScheme * call s:Colours()
  autocmd VimEnter,WinEnter,BufWinEnter,FileType * call s:Window()
augroup END
call s:Colours()

" c4run.vim -- build and run the file being edited, by its type, with C4IX's
" own tools. The IDE's keys:
"
"   <F5>, :Build         write the file and build it (:make); errors open at their line
"   <F6>, :Run [args]    the same, then run it if there were none
"   <F8>, <S-F8>         the next error, and the one before
"
" What each type does is set by vimfiles/after/ftplugin/TYPE.vim: the compiler
" (compiler/*.vim, 'makeprg' and 'errorformat') and b:c4run, the command that
" runs it (its %s the file's name, %r that less its extension). A file with
" BUILD.B4K beside it is built by b4ke. :help c4ix

if exists('g:loaded_c4run')
  finish
endif
let g:loaded_c4run = 1

" The file built: 1 when nothing went wrong (or it needs no building)
function s:Build()
  if &buftype !=# '' || expand('%') ==# ''
    echohl WarningMsg | echo 'No file to build' | echohl None
    return 0
  endif
  silent update
  if !get(b:, 'c4build', 0)
    return 1
  endif
  cclose
  silent make!
  redraw!
  let errors = filter(getqflist(), 'v:val.valid')
  if v:shell_error || !empty(errors)
    botright copen 6
    wincmd p
    if !empty(errors)
      cfirst
    endif
    return 0
  endif
  echo 'Built ' . expand('%:t')
  return 1
endfunction

function s:Run(args)
  if !s:Build()
    return
  endif
  if !exists('b:c4run')
    echohl WarningMsg | echo 'Nothing runs a file of type "' . &filetype . '"' | echohl None
    return
  endif
  let name = expand('%:p')
  let cmd = substitute(b:c4run, '%\([sr]\)', '\=shellescape(submatch(1) ==# "s" ? name : fnamemodify(name, ":r"), 1)', 'g')
  execute '!' . cmd . ' ' . a:args
endfunction

command -bar Build call s:Build()
command -nargs=* -complete=file Run call s:Run(<q-args>)
nnoremap <silent> <F5> :Build<CR>
nnoremap <silent> <F6> :Run<CR>
nnoremap <silent> <F8> :cnext<CR>
nnoremap <silent> <S-F8> :cprevious<CR>

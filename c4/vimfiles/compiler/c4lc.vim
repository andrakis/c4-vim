" Vim compiler file: cc, C4IX's C compiler (c4lc), and b4ke, its make
if exists('current_compiler')
  finish
endif
let current_compiler = 'c4lc'

if filereadable(expand('%:p:h') . '/BUILD.B4K')
  CompilerSet makeprg=cd\ %:p:h:S\ &&\ b4ke
else
  CompilerSet makeprg=cc\ -g\ -O\ -o\ %:p:r:S.c4r\ %:p:S
endif
" c4sc: c4lc: FILE:LINE: what is wrong
" c4lc: preprocessor: FILE:LINE: what is wrong
" c4lc gen: what is wrong (in function NAME, FILE:LINE)    -g: the statement's
"                                                          line, not the function's
" c4rlink: undefined symbol 'NAME'
CompilerSet errorformat=
      \%.%#c4lc:\ preprocessor:\ %f:%l:\ %m,
      \%.%#c4lc:\ %f:%l:\ %m,
      \%.%#c4lc\ gen:\ %m\ (in\ function\ %*[^\\,]\\,\ %f:%l),
      \%.%#c4rlink:\ %m,
      \%-G%.%#

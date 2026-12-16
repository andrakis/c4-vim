/* pathdef.c -- what vim's Makefile would write for C4IX: where its files are,
 * and what :version says of the build */
#include "vim.h"
char_u *default_vim_dir = (char_u *)"/usr/share/vim";
char_u *default_vimruntime_dir = (char_u *)"/usr/share/vim/runtime";
char_u *all_cflags = (char_u *)"c4lc -O -conforming -fno-builtin -funsigned-char (ports/vim/c4.mk in c4)";
char_u *all_lflags = (char_u *)"c4rlink -l libncurses.c4s -l libc.c4s";
char_u *compiled_user = (char_u *)"c4";
char_u *compiled_sys = (char_u *)"C4IX";

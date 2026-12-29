# test-vim

`make test-vim`, from c4's root (c4 includes this repository's `c4.mk` from
`ports/vim`), holds C4IX's vim to gcc's build of the same source, with the same
`config.h`, libncurses, terminfo entry, vimrc and runtime files.

| file | what it is |
|---|---|
| `script.mjs` | the keys: vim started with no file makes `vv.c` and edits it, a step a checkpoint; then building and running |
| `hostvim.py` | gcc's vim (`.vim/host/vim`) under a pty with `TERM=c4ix`, the keys typed a step at a time, its output and where each step's ended |
| `test-vim.mjs` | the runner |

gcc's output is drawn by the page's terminal (`src/c4bb/web/panels.js`'s
`Terminal`, in node) at each step, at the size the terminal under test has. Then
C4IX's `/bin/vim` gets the same keys in each of C4IX's terminals, and after each
step its screen's text must be that one (the time in an undo's message aside):

- **page**: the page's console. C4IX on libjs in node; what it writes goes
  through panels.js's `Terminal`, 25 by 80. At the steps marked `styles` every
  cell's colours must be gcc's too: the syntax, and SpaceHi's red underlines.
  Then what gcc's vim has no answer to: F5 and F6 (`c4/vimfiles/plugin/c4run.vim`)
  on C with an error in it, then without, on Lisp, Forth and a shell script.
- **desktop**: the desktop's Terminal (`src/winkit/textgrid.c`). vim is started
  from Go > Accessories > Text Editor (vim), in a Terminal of its own, whose grid
  is read back from the text the desktop draws. Before `:qa!` the window is made
  10 columns narrower and 5 rows shorter.
- **c4pc**: the c4pc console. C4IX on c4pc-host, `-i` for the keys, with
  `--vt-live` writing its `vterm.h` screen as it changes.
- **c4pc64**, only when named: the same on c4pc-host64w, the 64-bit disk's vim
  (c4's `make c4pc-host64w .c4pc/disk64.tar` first). With c4's `PORTS_LP64=1`
  that vim is LP64 (c4lc `-mlp64`, a 4-byte `int`: `auto/config.h`'s sizes
  under `__c4_lp64__`), linked with `/lib/lp64/libncurses.c4s` and
  `/lib/lp64/libc.c4s` (plan-lp64 L8a).

In each, `:qa!` must leave the shell's screen as it was (vim runs on the alternate
screen), and `crc32 vv.c` must give the CRC and size of the file gcc's vim wrote.

A failing step leaves both screens in `.vim/t` (`NAME-STEP.want`,
`NAME-STEP.got`), with gcc's runs (`*.host.json`). `node
ports/vim/c4/tests/test-vim.mjs page` runs one terminal.

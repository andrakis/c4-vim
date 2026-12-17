// script.mjs -- test-vim's keys (README.md here): vim, started with no file,
// makes vv.c, a few lines of C, and edits it with the commands people use most,
// then help, a split and a directory. Each step is a checkpoint, where C4IX's
// screen must be gcc's. styles: there the colours and attributes too, on the
// page's console: the syntax colours, and SpaceHi's red underlines.
// Function keys only in build: the desktop's test types a key's bytes one at a
// time. No Backspace: c4pc-host -i takes that itself.
const ESC = '\x1b';
const ctrl = c => String.fromCharCode(c.charCodeAt(0) & 31);
export const DIR = '/tmp/c4vimtest';
export const FILE = `${DIR}/vv.c`;
export const steps = [
  { what: ':cd, :e: a new file in a directory made for it', keys: `:call mkdir('${DIR}', 'p') | cd ${DIR} | e vv.c\r` },
  { what: 'typed in, cindent indenting it, coloured as C, its tabs underlined', keys: 'i/* vv.c: a file vim made */\r#include <stdio.h>\r\rint main(void)\r{\r' +
      `int fruit = 3;\rprintf("%d apples\\n", fruit);\rreturn fruit; \r}\r${ESC}`, styles: true },
  { what: ':w', keys: ':w\r' },
  { what: '?: a word found', keys: '?fruit\r' },
  { what: 'n, %: the next, and a bracket\'s match', keys: 'nG%', styles: true },
  { what: 'dd, p: a line moved down', keys: 'jddp', styles: true },
  { what: 'u: undone', keys: 'uu' },
  { what: '^R: redone', keys: ctrl('R') + ctrl('R') },
  { what: 'cw and .: a word changed, and again', keys: `/fruit\rcwpear${ESC}n.` },
  { what: 'V, j, >: two lines shifted', keys: 'Vj>', styles: true },
  { what: '^V: a block put in', keys: `gg${ctrl('V')}jI//${ESC}`, styles: true },
  { what: ':s: every one replaced', keys: ':%s/fruit/pear/g\r' },
  { what: 'qa, @a: a macro', keys: `qaA;${ESC}jq2@a` },
  { what: ':set number list', keys: ':set number list\r', styles: true },
  { what: 'SpaceHi off', keys: ':set nonumber nolist | ToggleSpaceHi\r', styles: true },
  { what: 'and on', keys: ':ToggleSpaceHi\r', styles: true },
  { what: ':r !: a command\'s output put in', keys: 'Go\x1b:r !echo piped through sh\r' },
  { what: ':%!: the file through a command', keys: ':w | %!cat; echo the end\r' },
  { what: '^W s, ^W v: windows', keys: `u${ctrl('W')}s${ctrl('W')}v`, styles: true },
  { what: '^W o: one again', keys: `${ctrl('W')}o` },
  { what: 'a long line, past the right edge', keys: `Go${'0123456789'.repeat(10)}${ESC}` },
  { what: ':w: written', keys: ':w\r' },
  { what: 'za, zf: a fold', keys: ':1\rzf3j', styles: true },
  { what: 'zE, and :split on a directory: netrw', keys: `zE:call mkdir('dd/sub', 'p') | call writefile(['x'], 'dd/one.c') | let g:netrw_banner = 0 | e dd\r`, styles: true },
  { what: 'netrw: a file opened with Enter', keys: `/one\r\r` },
  { what: ':help c4ix', keys: ':help c4ix\r', styles: true },
  { what: ':q, and back to vv.c', keys: ':q\r:e vv.c\r' },
];
// ... then the Terminal's window made smaller (test-vim.mjs: RESIZE), and
// :qa. After it the shell's screen is as it was.
export const QUIT = ':qa!\r';

// Building and running, on the page's console only: C4IX's compilers and
// shells (c4/vimfiles). want: lines the screen must have, each a pattern
const F = { 5: `${ESC}[15~`, 6: `${ESC}[17~`, 8: `${ESC}[19~` };
export const build = [
  { what: 'F5: cc finds an error, and the cursor is on its line',
    keys: `:e ${DIR}/b.c\ri#include <stdio.h>\rint main(void)\r{\rprintf("built\\n");\rreturn nosuch;\r}\r${ESC}gg${F[5]}`,
    want: [/b\.c\|5\| undefined identifier: nosuch/, /b\.c +5,2-9 /] },
  { what: 'the error gone, F5 builds it', keys: `:5s/nosuch/0/\r${F[5]}`, want: [/Built b\.c/] },
  { what: 'F6: run', keys: F[6], want: [/^built$/, /Press ENTER/] },
  { what: 'F6 on Lisp: c4sp', keys: `\r:cclose | e ${DIR}/b.lisp\ri(print (+ 40 2))\r${ESC}${F[6]}`, want: [/^42$/, /Press ENTER/] },
  { what: 'F6 on Forth: c4th', keys: `\r:e ${DIR}/b.f\ri6 7 * .\r${ESC}${F[6]}`, want: [/42/, /Press ENTER/] },
  { what: 'F6 on a shell script', keys: `\r:e ${DIR}/b.sh\riecho shell $((6*7))\r${ESC}${F[6]}`, want: [/^shell 42$/, /Press ENTER/] },
];

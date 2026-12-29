# c4.mk -- vim's part of c4's Makefile. c4 includes it from ports/vim/c4.mk,
# its submodule, and runs it from c4's root, with c4's tools and variables
# (ports/README.md in c4). Without it, or without ports/ncurses, whose
# termcap calls it uses, c4 builds everything else, and test-vim says it was
# skipped.

# vim is upstream's units, the normal features with jobs and channels,
# compiled by c4lc against C4IX's libc, with an auto/config.h, osdef.h and
# pathdef.c written by hand (c4/), an allocator for its small blocks
# (c4/c4mem.c), and linked by c4-images.sh: /bin/vim.
VI        := ports/vim
ifneq ($(wildcard ports/ncurses/c4.mk),)
VI_UNITS  := $(shell cat $(VI)/c4/units.txt)
VI_HDRS   := $(wildcard $(VI)/src/*.h $(VI)/src/proto/*.pro $(VI)/src/xdiff/*.h $(VI)/c4/include/auto/*.h) \
             $(wildcard ports/ncurses/c4/include/*.h ports/ncurses/include/*.h) \
             $(wildcard src/c4ix/libc/include/*.h src/c4ix/libc/include/sys/*.h)
VI_INC    := -I $(VI)/c4/include -I $(VI)/c4/include/auto -I $(VI)/src -I $(VI)/src/proto -I ports/ncurses/c4/include -I ports/ncurses/include
VI_CC     := $(call lc32,-c 400000) -O $(IMG_G) -conforming -fno-builtin -funsigned-char -c -D HAVE_CONFIG_H $(VI_INC) -I src/c4ix/libc/include

.vim/%.c4o: $(VI)/src/%.c $(VI_HDRS) $(C4LC_LISP) .img_g | $(LC32_BIN)
	@mkdir -p $(dir $@)
	$(VI_CC) $< $@ > /dev/null
.vim/pathdef.c4o: $(VI)/c4/pathdef.c $(VI_HDRS) $(C4LC_LISP) .img_g | $(LC32_BIN)
	@mkdir -p .vim
	$(VI_CC) $< $@ > /dev/null
.vim/c4mem.c4o: $(VI)/c4/c4mem.c $(VI_HDRS) $(C4LC_LISP) .img_g | $(LC32_BIN)
	@mkdir -p .vim
	$(VI_CC) $< $@ > /dev/null
vim-objs: $(VI_UNITS:%=.vim/%.c4o) .vim/pathdef.c4o .vim/c4mem.c4o
PORT_OBJS += vim-objs
PHONY += vim-objs

# ... and by gcc for the host, the reference: 32-bit, as c4 is, the same
# config.h, ncurses's own host build. _FORTIFY_SOURCE, which some gccs have on, stops
# it at its structs with room past their end (vim's configure turns it down too).
VI_GCC    := gcc -m32 -O1 -w -U_FORTIFY_SOURCE -D _GNU_SOURCE -D HAVE_CONFIG_H $(VI_INC)
.vim/host/%.o: $(VI)/src/%.c $(VI_HDRS)
	@mkdir -p $(dir $@)
	$(VI_GCC) -c $< -o $@
.vim/host/pathdef.o: $(VI)/c4/pathdef.c $(VI_HDRS)
	@mkdir -p .vim/host
	$(VI_GCC) -c $< -o $@
.vim/host/vim: $(VI_UNITS:%=.vim/host/%.o) .vim/host/pathdef.o .ncurses/host/libncurses.a
	gcc -m32 -o $@ $^ -lm
vim-host: .vim/host/vim
PHONY += vim-host

# c4pc's 64-bit disk (src/c4pc/disk64.sh) compiles the units again
.c4pc/disk64.tar: $(VI_UNITS:%=$(VI)/src/%.c) $(VI)/c4/pathdef.c $(VI)/c4/include/auto/config.h $(VI)/c4/vimrc \
                  $(VI)/c4/c4mem.c $(VI)/c4-images.sh

# test-vim: c4/tests/test-vim.mjs (c4/tests/README.md)
test-vim: vim-host ncurses-terminfo c4bb-images c4pc-host
	node $(VI)/c4/tests/test-vim.mjs
PORT_TESTS += test-vim
PHONY += test-vim
endif

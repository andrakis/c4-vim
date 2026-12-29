# c4-images.sh c4ix|c4ix64 -- vim's part of c4's build-images.sh (c4ix) and of
# c4pc's src/c4pc/disk64.sh (c4ix64), which source it from c4's root
# (ports/README.md in c4), after ncurses's (c4/needs.txt). vim linked with the
# shared libncurses and C4IX's libc as c4ix-vim.c4r, which c4ix.vfs.txt names
# /bin/vim, and /etc/vimrc. Only C4IX has it.
case "$1" in
c4ix)
    # make's objects (c4.mk), and the libraries kept from C4IX's build
    rm -f $DISK/c4ix-vim.c4r $DISK/c4ix-vim-*
    if [ -f .vim/main.c4o ] && [ -f $PB/lib/libncurses.c4s ] && [ -f $PB/lib/libc.c4s ]; then
        say "linking vim for C4IX"
        ./c4rlink32 .vim/*.c4o .vim/xdiff/*.c4o -l $PB/lib/libncurses.c4s -l $PB/lib/libc.c4s -o $DISK/c4ix-vim.c4r > /dev/null
        cp ports/vim/c4/vimrc $DISK/c4ix-vim-vimrc
    fi ;;
c4ix64)
    # the 64-bit disk compiles everything again, with lc64 ($LC), JOBS at once
    # (disk64.sh's par), and links with the libncurses made there; LP64
    # with PORTS_LP64=1 (plan-lp64 L8a)
    if [ -f $T/lib/libncurses.c4s ]; then
        say "vim, at 64 bits"
        VI=ports/vim
        VIF="-conforming -fno-builtin -funsigned-char -c -D HAVE_CONFIG_H -I $VI/c4/include -I $VI/c4/include/auto -I $VI/src -I $VI/src/proto -I ports/ncurses/c4/include -I ports/ncurses/include -I src/c4ix/libc/include"
        # PORTS_LP64=1 (plan-lp64 L8a): LP64, c4lc -mlp64, its objects in
        # $T/lp64, linked with the LP64 libncurses and libc (/lib/lp64)
        VIM= VIP=vim_ VIL=$T/lib
        [ "${PORTS_LP64:-}" = 1 ] && { VIM=-mlp64 VIP=lp64/vim_ VIL=$T/lib/lp64; say "vim LP64"; mkdir -p $T/lp64; }
        par "$VIM $VIF" $VIP $VI/src $(grep -v / $VI/c4/units.txt)
        par "$VIM $VIF" ${VIP}x_ $VI/src/xdiff $(sed -n 's|^xdiff/||p' $VI/c4/units.txt)
        par "$VIM $VIF" ${VIP}c_ $VI/c4 pathdef c4mem
        $LINK $T/${VIP}*.c4o -l $VIL/libncurses.c4s -l $VIL/libc.c4s -o "$OUT/c4ix-vim.c4r" > /dev/null
        cp $VI/c4/vimrc "$OUT/c4ix-vim-vimrc"
        # /usr/share/vim (c4ix.vfs.txt): this disk has no sources to be it
        grep '^runtime/\|^c4/vimfiles' $VI/c4/disk-sources.txt | while read -r f; do
            mkdir -p "$OUT/$VI/$(dirname "$f")"
            cp -r "$VI/$f" "$OUT/$VI/$f"
        done
    fi ;;
esac

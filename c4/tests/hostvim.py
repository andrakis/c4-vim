#!/usr/bin/env python3
# hostvim.py VIM DIR ROWS COLS STEPS.json OUT.json [ARG...] -- gcc's vim under a pty,
# the reference test-vim holds C4IX's to (README.md here). VIM runs in DIR with
# TERM=c4ix, TERMINFO from the environment (c4's .ncurses/terminfo, the database
# C4IX has), /bin/sh for its commands, as on C4IX, and DIR-home as HOME, on a ROWS by
# COLS pty. STEPS.json is a list of steps, each {"keys": TEXT} (latin-1) or
# {"size": [ROWS, COLS]} (the pty resized, and vim sent SIGWINCH, as a terminal
# window's resize does). Before the first, and after each, its output is read until
# it has been quiet a while. OUT.json: {"out": everything vim wrote (latin-1),
# "marks": how much of it there was after each step, "start": and before the first,
# "status": its exit status}. ARGs are vim's arguments.
import fcntl, json, os, pty, select, struct, sys, termios, time

vim, d, rows, cols, steps_f, out_f = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), sys.argv[5], sys.argv[6]
args = sys.argv[7:]
steps = json.load(open(steps_f))
size = lambda r, c: struct.pack('HHHH', r, c, 0, 0)

pid, fd = pty.fork()
if pid == 0:
    fcntl.ioctl(0, termios.TIOCSWINSZ, size(rows, cols))
    os.chdir(d)
    home = d + '-home'
    os.makedirs(home, exist_ok=True)
    env = {k: v for k, v in os.environ.items() if k not in ('LINES', 'COLUMNS', 'ESCDELAY', 'NCURSES_NO_PADDING', 'XDG_CONFIG_HOME', 'XDG_DATA_HOME', 'VIMINIT', 'EXINIT', 'DISPLAY')}
    env.update(TERM='c4ix', HOME=home, SHELL='/bin/sh', LC_ALL='C')
    os.execve(vim, [os.path.basename(vim)] + args, env)

out = bytearray()
def read(quiet=0.4, most=20.0):
    # until nothing has come for `quiet` seconds (or `most` have passed)
    end = time.time() + most
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], quiet)
        if not r:
            return True
        try:
            b = os.read(fd, 65536)
        except OSError:
            return False
        if not b:
            return False
        out.extend(b)
    return True

marks = []
read()
start = len(out)
for s in steps:
    if 'size' in s:
        fcntl.ioctl(fd, termios.TIOCSWINSZ, size(*s['size']))
    else:
        b = s['keys'].encode('latin-1')
        # a few bytes at a time, as keys come
        for i in range(0, len(b), 8):
            os.write(fd, b[i:i + 8])
            time.sleep(0.01)
    read()
    marks.append(len(out))
status = None
for _ in range(100):
    p, st = os.waitpid(pid, os.WNOHANG)
    if p:
        status = os.waitstatus_to_exitcode(st)
        break
    read(0.05, 0.2)
if status is None:
    os.kill(pid, 9)
    os.waitpid(pid, 0)
json.dump({'out': out.decode('latin-1'), 'marks': marks, 'start': start, 'status': status}, open(out_f, 'w'))

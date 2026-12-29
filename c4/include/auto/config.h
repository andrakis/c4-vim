/* config.h -- what vim's configure would write for C4IX: the host's (gcc -m32),
 * less what C4IX has not got. No setjmp (vim wants it only for X11 and
 * libcall), no signal stack, no iconv, no gettext, no X11, no GUI, no
 * interpreters. The normal features, and jobs and channels. */

/* nano's reason (c4's libc.h): size_t unsigned, as C has it */
#define __C4IX_UNSIGNED_SIZE_T 1

/* an int and a long are C4IX's word; under c4lc -mlp64 (plan-lp64) an int
 * is 4 bytes and a long the word, as gcc -m64's */
#if defined(__c4_lp64__)
#define VIM_SIZEOF_INT 4
#define VIM_SIZEOF_LONG 8
#define SIZEOF_OFF_T 8
#define SIZEOF_TIME_T 8
#elif defined(__c4_word__) && __c4_word__ == 8
#define VIM_SIZEOF_INT 8
#define VIM_SIZEOF_LONG 8
#define SIZEOF_OFF_T 8
#define SIZEOF_TIME_T 8
#else
#define VIM_SIZEOF_INT 4
#define VIM_SIZEOF_LONG 4
#define SIZEOF_OFF_T 8          /* off_t is a long long at 32 bits (plan-2gb A4) */
#define SIZEOF_TIME_T 4
#endif

#define FEAT_JOB_CHANNEL 1

#define TERMINFO 1
#define OSPEED_EXTERN 1
#define UP_BC_PC_EXTERN 1
#define HAVE_DATE_TIME 1
#define HAVE_ATTRIBUTE_UNUSED 1
#define UNIX 1
#define USEMEMMOVE 1
#define SYS_SELECT_WITH_SYS_TIME 1
#define SELECT_TYPE_ARG234 (fd_set *)
#define ST_MTIM_NSEC st_mtim.tv_nsec
#define HAVE_FCHDIR 1
#define HAVE_FCHOWN 1
#define HAVE_FCHMOD 1
#define HAVE_FSEEKO 1
#define HAVE_FSYNC 1
#define HAVE_FTRUNCATE 1
#define HAVE_GETCWD 1
#define HAVE_GETPGID 1
#define HAVE_GETPWNAM 1
#define HAVE_GETPWUID 1
#define HAVE_GETRLIMIT 1
#define HAVE_GETTIMEOFDAY 1
#define HAVE_LOCALTIME_R 1
#define HAVE_LSTAT 1
#define HAVE_MEMSET 1
#define HAVE_MKDTEMP 1
#define HAVE_NANOSLEEP 1
#define HAVE_NL_LANGINFO_CODESET 1
#define HAVE_OPENDIR 1
#define HAVE_POSIX_OPENPT 1
#define HAVE_PUTENV 1
#define HAVE_QSORT 1
#define HAVE_READLINK 1
#define HAVE_RENAME 1
#define HAVE_SELECT 1
#define HAVE_SETENV 1
#define HAVE_SETPGID 1
#define HAVE_SETSID 1
#define HAVE_SIGACTION 1
#define HAVE_SIGPROCMASK 1
#define HAVE_STRCASECMP 1
#define HAVE_STRCOLL 1
#define HAVE_STRERROR 1
#define HAVE_STRFTIME 1
#define HAVE_STRNCASECMP 1
#define HAVE_STRPBRK 1
#define HAVE_STRTOL 1
#define HAVE_ST_BLKSIZE 1
#define HAVE_SYNC 1
// no HAVE_SYSCONF: vim asks it for _SC_PHYS_PAGES, which this libc has not
#define HAVE_TGETENT 1
#define HAVE_TERMCAP_H 1
#define HAVE_TOWLOWER 1
#define HAVE_TOWUPPER 1
#define HAVE_ISWUPPER 1
#define HAVE_TZSET 1
#define HAVE_UNSETENV 1
#define HAVE_USLEEP 1
#define HAVE_UTIME 1
#define HAVE_CLOCK_GETTIME 1
#define HAVE_DIRENT_H 1
#define HAVE_ERRNO_H 1
#define HAVE_FCNTL_H 1
#define HAVE_INTTYPES_H 1
#define HAVE_LANGINFO_H 1
#define HAVE_LIBGEN_H 1
#define HAVE_LOCALE_H 1
#define HAVE_MATH_H 1
#define HAVE_POLL_H 1
#define HAVE_PWD_H 1
#define HAVE_STDINT_H 1
#define HAVE_STRINGS_H 1
#define HAVE_SYS_IOCTL_H 1
#define HAVE_SYS_PARAM_H 1
#define HAVE_SYS_RESOURCE_H 1
#define HAVE_SYS_SELECT_H 1
#define HAVE_SYS_TIME_H 1
#define HAVE_SYS_TYPES_H 1
#define HAVE_SYS_UTSNAME_H 1
#define HAVE_TERMIOS_H 1
#define HAVE_WCHAR_H 1
#define HAVE_WCTYPE_H 1
#define HAVE_UNISTD_H 1
#define HAVE_UTIME_H 1
#define HAVE_SYS_WAIT_H 1
#define HAVE_STDLIB_H 1
#define HAVE_STRING_H 1
#define FEAT_NORMAL 1
#define HAVE_FD_CLOEXEC 1
#define PROC_EXE_LINK "/proc/self/exe"
#define HAVE_ISINF 1
#define HAVE_ISNAN 1
#define HAVE_DIRFD 1
#define HAVE_FLOCK 1

/* everyone's vimrc */
#define SYS_VIMRC_FILE "/etc/vimrc"

/* ":version" says who compiled it, not when: the same sources make the same bytes */
#define BUILD_DATE "by c4lc"

// fork copies all of vim, 15 MB, for each :!command; vfork nothing
#ifndef __GNUC__
#define USE_VFORK 1
#endif

// malloc's small blocks without the kernel (c4/c4mem.c); not in gcc's build
#ifndef __GNUC__
#define malloc  c4_malloc
#define calloc  c4_calloc
#define realloc c4_realloc
#define free    c4_free
#endif

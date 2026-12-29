// c4mem.c -- vim's small blocks, without asking the kernel for each. C4IX's
// libc has the kernel's allocator, a trap of a thousand instructions a call,
// and vim calls malloc twenty thousand times to start: 40% of that start.
// Blocks of up to SMALL bytes are cut from chunks here and kept in lists by
// size when freed; the rest are libc's. A block says which it is by the word
// before it: libc's has its size there, ours -1 - its list. One that libc
// made (getline's) is given back to libc, and one of ours that libc frees
// stays where it is, since the kernel ignores an address that is not a block's.
//
// auto/config.h has malloc, calloc, realloc and free be these. Not for
// signal handlers, as malloc never is, nor threads, which vim has not here.

#include <stdlib.h>
#include <string.h>

enum { STEP = 16, SMALL = 512, CHUNK = 16384, WORD = sizeof(int *) };

static int **lists[SMALL / STEP + 1];
static char *chunk;
static int left;

char *c4_malloc(int n) {
    int **p;
    int k;
    if (n < 0 || n > SMALL - WORD) return malloc(n);
    k = (n + WORD + STEP - 1) / STEP;
    if ((p = lists[k])) { lists[k] = (int **)p[1]; return (char *)(p + 1); }
    if (left < k * STEP) {
        char *c;
        if (!(c = malloc(CHUNK))) return 0;
        chunk = c;
        left = CHUNK;
    }
    p = (int **)chunk;
    chunk = chunk + k * STEP;
    left = left - k * STEP;
    *(long *)p = -1 - k;
    return (char *)(p + 1);
}

void c4_free(char *q) {
    int **p;
    int k;
    if (!q) return;
    p = (int **)q - 1;
    k = *(long *)p;
    if (k >= 0) { free(q); return; }
    k = -1 - k;
    p[1] = (int *)lists[k];
    lists[k] = p;
}

char *c4_calloc(int n, int size) {
    char *p;
    if ((p = c4_malloc(n * size))) memset(p, 0, n * size);
    return p;
}

char *c4_realloc(char *q, int n) {
    char *p;
    int k, old;
    if (!q) return c4_malloc(n);
    k = *(long *)((int **)q - 1);
    if (k >= 0) return realloc(q, n);
    if (n == 0) { c4_free(q); return 0; }
    old = (-1 - k) * STEP - WORD;
    if (n <= old) return q;
    if (!(p = c4_malloc(n))) return 0;
    memcpy(p, q, old);
    c4_free(q);
    return p;
}

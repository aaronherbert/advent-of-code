#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int H, W, N;
static unsigned char *obs;
static const int SD[6] = {5, 10, 6, 12, 3, 9}; /* | - F 7 L J ; U=1 R=2 D=4 L=8 */
static const int BASE[6] = {2, 3, 5, 7, 11, 13};
static unsigned char hasT[4][64], lacksT[4][64];
static int *stk;
static unsigned char *inq;
static int sp;
static int nb[4] ;
static const int DR[4] = {-1, 0, 1, 0}, DC[4] = {0, 1, 0, -1};
static int total;

static int nbr(int c, int d) {
    int r = c / W + DR[d], q = c % W + DC[d];
    if (r < 0 || r >= H || q < 0 || q >= W) return -1;
    int n = r * W + q;
    return obs[n] ? -1 : n;
}
static void push(int c) {
    if (!inq[c]) { inq[c] = 1; stk[sp++] = c; }
}
static int propagate(unsigned char *dom) {
    while (sp) {
        int c = stk[--sp];
        inq[c] = 0;
        int nn[4];
        for (int d = 0; d < 4; d++) nn[d] = nbr(c, d);
        int nd = 0;
        for (int s = 0; s < 6; s++) {
            if (!(dom[c] >> s & 1)) continue;
            int ok = 1;
            for (int d = 0; d < 4 && ok; d++) {
                int od = (d + 2) & 3;
                int has = SD[s] >> d & 1;
                if (has) {
                    if (nn[d] < 0 || !hasT[od][dom[nn[d]]]) ok = 0;
                } else if (nn[d] >= 0 && !lacksT[od][dom[nn[d]]]) ok = 0;
            }
            if (ok) nd |= 1 << s;
        }
        if (nd != dom[c]) {
            dom[c] = nd;
            if (!nd) {
                while (sp) inq[stk[--sp]] = 0;
                return 0;
            }
            for (int d = 0; d < 4; d++) if (nn[d] >= 0) push(nn[d]);
        }
    }
    return 1;
}
static int *uf, *sz;
static int find(int x) {
    while (uf[x] != x) { uf[x] = uf[uf[x]]; x = uf[x]; }
    return x;
}
static int cycleOK(unsigned char *dom) {
    for (int i = 0; i < N; i++) { uf[i] = i; sz[i] = 1; }
    for (int c = 0; c < N; c++) {
        if (obs[c]) continue;
        for (int k = 0; k < 2; k++) {
            int d = k ? 2 : 1; /* R then D */
            if (!lacksT[d][dom[c]]) {
                int n = nbr(c, d);
                if (n < 0) continue;
                int a = find(c), b = find(n);
                if (a == b) {
                    if (sz[a] != total) return 0;
                } else {
                    uf[a] = b; sz[b] += sz[a];
                }
            }
        }
    }
    return 1;
}
static int solve(unsigned char *dom) {
    if (!cycleOK(dom)) return 0;
    int c = -1;
    for (int i = 0; i < N; i++)
        if (!obs[i] && (dom[i] & (dom[i] - 1))) { c = i; break; }
    if (c < 0) return 1;
    unsigned char *cp = malloc(N);
    for (int s = 0; s < 6; s++) {
        if (!(dom[c] >> s & 1)) continue;
        memcpy(cp, dom, N);
        cp[c] = 1 << s;
        push(c);
        for (int d = 0; d < 4; d++) { int n = nbr(c, d); if (n >= 0) push(n); }
        if (propagate(cp) && solve(cp)) {
            memcpy(dom, cp, N);
            free(cp);
            return 1;
        }
    }
    free(cp);
    return 0;
}
static long long score(unsigned char *dom) {
    long long t = 0;
    for (int i = 0; i < N; i++) {
        if (obs[i] || (dom[i] & (dom[i] - 1)) || !dom[i]) continue;
        int s = __builtin_ctz(dom[i]);
        t += (long long)BASE[s] * (1 + i / W + 1000LL * (i % W));
    }
    return t;
}
int main(void) {
    size_t cap = 1 << 16, len = 0;
    char *buf = malloc(cap);
    size_t r;
    while ((r = fread(buf + len, 1, cap - len, stdin)) > 0) {
        len += r;
        if (len == cap) { cap *= 2; buf = realloc(buf, cap); }
    }
    buf[len] = 0;
    /* parse lines */
    int lines = 0, maxw = 0, cur = 0;
    for (size_t i = 0; i < len; i++) {
        if (buf[i] == '\n') { if (cur) { lines++; if (cur > maxw) maxw = cur; } cur = 0; }
        else if (buf[i] != '\r') cur++;
    }
    if (cur) { lines++; if (cur > maxw) maxw = cur; }
    H = lines; W = maxw; N = H * W;
    obs = malloc(N);
    unsigned char *dom = malloc(N);
    memset(obs, 1, N);
    memset(dom, 0, N);
    int row = 0, col = 0;
    const char *ch = "|-F7LJ";
    for (size_t i = 0; i <= len; i++) {
        char x = i < len ? buf[i] : '\n';
        if (x == '\r') continue;
        if (x == '\n') { if (col) row++; col = 0; continue; }
        int id = row * W + col++;
        if (x == '#') continue;
        obs[id] = 0;
        if (x == '.') dom[id] = 63;
        else { const char *p = strchr(ch, x); dom[id] = 1 << (p - ch); }
    }
    for (int d = 0; d < 4; d++)
        for (int m = 0; m < 64; m++)
            for (int s = 0; s < 6; s++)
                if (m >> s & 1) {
                    if (SD[s] >> d & 1) hasT[d][m] = 1; else lacksT[d][m] = 1;
                }
    total = 0;
    for (int i = 0; i < N; i++) if (!obs[i]) total++;
    stk = malloc(sizeof(int) * (N + 1));
    inq = calloc(N, 1);
    uf = malloc(sizeof(int) * N);
    sz = malloc(sizeof(int) * N);
    sp = 0;
    for (int i = 0; i < N; i++) if (!obs[i]) push(i);
    propagate(dom);
    printf("%lld\n", score(dom));
    solve(dom);
    printf("%lld\n", score(dom));
    return 0;
}

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef long long ll;

static int cmpll(const void *a, const void *b) {
    ll x = *(const ll *)a, y = *(const ll *)b;
    return (x > y) - (x < y);
}

static int M, *st, *adj;

static void bfs(int s, int *d) {
    int *q = malloc(sizeof(int) * M);
    for (int i = 0; i < M; i++) d[i] = -1;
    int h = 0, t = 0;
    q[t++] = s;
    d[s] = 0;
    while (h < t) {
        int u = q[h++];
        for (int i = st[u]; i < st[u + 1]; i++) {
            int v = adj[i];
            if (d[v] < 0) {
                d[v] = d[u] + 1;
                q[t++] = v;
            }
        }
    }
    free(q);
}

int main(void) {
    size_t cap = 1 << 16, len = 0;
    char *buf = malloc(cap);
    size_t r;
    while ((r = fread(buf + len, 1, cap - len, stdin)) > 0) {
        len += r;
        if (len == cap) { cap *= 2; buf = realloc(buf, cap); }
    }
    buf = realloc(buf, len + 2);
    buf[len] = '\n';
    buf[len + 1] = 0;
    len++;
    /* parse */
    size_t ecap = 1 << 16, ne = 0;
    int *ea = malloc(sizeof(int) * ecap), *eb = malloc(sizeof(int) * ecap);
    int maxid = 0;
    size_t i = 0;
    while (i < len) {
        int first = -1;
        while (i < len && buf[i] != '\n') {
            if (buf[i] >= '0' && buf[i] <= '9') {
                int v = 0;
                while (buf[i] >= '0' && buf[i] <= '9') v = v * 10 + (buf[i++] - '0');
                if (v > maxid) maxid = v;
                if (first < 0) first = v;
                else {
                    if (ne == ecap) {
                        ecap *= 2;
                        ea = realloc(ea, sizeof(int) * ecap);
                        eb = realloc(eb, sizeof(int) * ecap);
                    }
                    ea[ne] = first; eb[ne] = v; ne++;
                }
            } else i++;
        }
        i++;
    }
    M = maxid + 1;
    ll *keys = malloc(sizeof(ll) * ne * 2 + 8);
    size_t nk = 0;
    for (size_t k = 0; k < ne; k++) {
        keys[nk++] = (ll)ea[k] * M + eb[k];
        keys[nk++] = (ll)eb[k] * M + ea[k];
    }
    qsort(keys, nk, sizeof(ll), cmpll);
    size_t u = 0;
    for (size_t k = 0; k < nk; k++)
        if (k == 0 || keys[k] != keys[k - 1]) keys[u++] = keys[k];
    nk = u;
    st = calloc(M + 2, sizeof(int));
    adj = malloc(sizeof(int) * (nk + 1));
    for (size_t k = 0; k < nk; k++) {
        st[keys[k] / M + 1]++;
        adj[k] = (int)(keys[k] % M);
    }
    for (int k = 0; k < M; k++) st[k + 1] += st[k];
    int *dA = malloc(sizeof(int) * M), *dB = malloc(sizeof(int) * M);
    int A = -1;
    for (int k = 0; k < M; k++)
        if (st[k + 1] - st[k] == 2) { A = k; break; }
    bfs(A, dA);
    int maxd = 0;
    for (int k = 0; k < M; k++)
        if (st[k + 1] - st[k] == 2 && dA[k] > maxd) maxd = dA[k];
    int B = -1;
    for (int k = 0; k < M; k++)
        if (st[k + 1] - st[k] == 2 && k != A && dA[k] > 0 && dA[k] < maxd) { B = k; break; }
    int W1 = dA[B];
    bfs(B, dB);
    int *X = malloc(sizeof(int) * M), *Y = malloc(sizeof(int) * M);
    int mid = -1;
    for (int k = 0; k < M; k++) {
        if (dA[k] < 0) continue;
        int x = (dA[k] - dB[k] + W1) / 2;
        X[k] = x;
        Y[k] = dA[k] - x;
        if (W1 % 2 == 0 && X[k] == W1 / 2 && Y[k] == W1 / 2) mid = k;
    }
    printf("%d\n", mid);
    int tx[3] = {47, 29, 56}, ty[3] = {30, 59, 35};
    for (int t = 0; t < 8; t++) {
        int sw = t & 1, sx = (t & 2) ? -1 : 1, sy = (t & 4) ? -1 : 1;
        int fx[4], fy[4];
        int ids[4] = {1, 2, 3, 2026};
        for (int j = 0; j < 4; j++) {
            int x = X[ids[j]], y = Y[ids[j]];
            if (sw) { int tmp = x; x = y; y = tmp; }
            fx[j] = sx * x;
            fy[j] = sy * y;
        }
        int ox = tx[0] - fx[0], oy = ty[0] - fy[0];
        int ok = 1;
        for (int j = 1; j < 3; j++)
            if (fx[j] + ox != tx[j] || fy[j] + oy != ty[j]) ok = 0;
        if (ok) {
            printf("%d,%d\n", fx[3] + ox, fy[3] + oy);
            return 0;
        }
    }
    printf("-\n");
    return 0;
}

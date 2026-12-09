#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <ctype.h>

typedef long long ll;
static char seed[1024];
static ll slen;

static char getch(ll p) {
    while (p > slen) {
        ll lo = 1, hi = 400000000LL;
        while (lo < hi) {
            ll m = (lo + hi) / 2;
            if (slen + m * (m + 1) / 2 >= p) hi = m; else lo = m + 1;
        }
        ll N = lo;
        ll prev = slen + (N - 1) * N / 2;
        ll k = p - prev;
        p = 2 * N - k;
    }
    return seed[p - 1];
}

static const char *after_colon(const char *s) {
    const char *c = strchr(s, ':');
    return c ? c + 1 : s;
}

int main(void) {
    char l1[2048], l2[256], l3[256];
    if (!fgets(l1, sizeof l1, stdin)) return 0;
    if (!fgets(l2, sizeof l2, stdin)) return 0;
    if (!fgets(l3, sizeof l3, stdin)) return 0;
    const char *s = after_colon(l1);
    while (*s && !isalpha((unsigned char)*s)) s++;
    slen = 0;
    while (isalpha((unsigned char)*s)) seed[slen++] = *s++;
    seed[slen] = 0;
    ll start = strtoll(after_colon(l2), NULL, 10);
    ll len = strtoll(after_colon(l3), NULL, 10);
    for (int part = 0; part < 2; part++) {
        ll st = start + (part ? 100000000000000LL : 0);
        char *out = malloc(len + 1);
        for (ll i = 0; i < len; i++) out[i] = getch(st + i);
        out[len] = 0;
        puts(out);
        free(out);
    }
    return 0;
}

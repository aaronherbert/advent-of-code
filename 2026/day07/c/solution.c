#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define HS (1<<21)
static char *keys[HS];
static int vals[HS];
static int nn = 0;

static int intern(const char *s) {
    unsigned h = 5381;
    for (const char *p = s; *p; p++) h = h * 33 + (unsigned char)*p;
    h &= HS - 1;
    while (keys[h]) {
        if (!strcmp(keys[h], s)) return vals[h];
        h = (h + 1) & (HS - 1);
    }
    keys[h] = strdup(s);
    vals[h] = nn++;
    return vals[h];
}

typedef struct { int type, t, a, b; double dx, dy; } Rule;

static void pr(double v) {
    double r = llround(v);
    if (fabs(r - v) < 1e-6) printf("%lld", (long long)r);
    else printf("%.1f", v);
}

typedef struct { long long x, y; } Dir;

static int cmpd(const void *a, const void *b) {
    const Dir *p = a, *q = b;
    if (p->x != q->x) return p->x < q->x ? -1 : 1;
    if (p->y != q->y) return p->y < q->y ? -1 : 1;
    return 0;
}

static int cmpl(const void *a, const void *b) {
    long long p = *(const long long *)a, q = *(const long long *)b;
    return p < q ? -1 : p > q;
}

static long long gcdll(long long a, long long b) {
    if (a < 0) a = -a;
    if (b < 0) b = -b;
    while (b) { long long t = a % b; a = b; b = t; }
    return a;
}

static int mode(long long *v, int n, long long *val) {
    qsort(v, n, sizeof(long long), cmpl);
    int best = 0;
    for (int a = 0; a < n;) {
        int b = a;
        while (b < n && v[b] == v[a]) b++;
        if (b - a > best) { best = b - a; *val = v[a]; }
        a = b;
    }
    return best;
}

static int findline(long long *px, long long *py, char *alive, int n,
                    long long *ox, long long *oy, long long *odx, long long *ody) {
    Dir *ds = malloc((n + 1) * sizeof(Dir));
    int best = 0;
    double budget = 3e8 / ((double)(n + 1) * 14.0);
    long long samples = (long long)budget;
    if (samples < 100) samples = 100;
    if (samples > n) samples = n;
    double stepd = (double)n / (double)samples;
    if (stepd < 1) stepd = 1;
    for (double fi = 0; fi < n; fi += stepd) {
        int i = (int)fi;
        if (!alive[i]) continue;
        int m = 0;
        for (int j = 0; j < n; j++) {
            if (!alive[j] || j == i) continue;
            long long dx = px[j] - px[i], dy = py[j] - py[i];
            if (!dx && !dy) continue;
            long long g = gcdll(dx, dy);
            dx /= g; dy /= g;
            if (dx < 0 || (dx == 0 && dy < 0)) { dx = -dx; dy = -dy; }
            ds[m].x = dx; ds[m].y = dy; m++;
        }
        qsort(ds, m, sizeof(Dir), cmpd);
        for (int a = 0; a < m;) {
            int b = a;
            while (b < m && ds[b].x == ds[a].x && ds[b].y == ds[a].y) b++;
            if (b - a > best) {
                best = b - a;
                *ox = px[i]; *oy = py[i]; *odx = ds[a].x; *ody = ds[a].y;
            }
            a = b;
        }
    }
    free(ds);
    if (best == 0) return 0;
    for (int j = 0; j < n; j++) {
        if (!alive[j]) continue;
        long long cx = (px[j] - *ox) * *ody - (py[j] - *oy) * *odx;
        if (cx == 0) alive[j] = 0;
    }
    return best;
}

int main(void) {
    Rule *r = NULL;
    int nr = 0, cap = 0;
    char *line = NULL;
    size_t lc = 0;
    while (getline(&line, &lc, stdin) > 0) {
        char n1[256], n2[256], n3[256];
        long long x, y;
        char w[64];
        if (sscanf(line, "%255s is %63s", n1, w) != 2) continue;
        Rule R;
        memset(&R, 0, sizeof R);
        char *rest = strstr(line, " is ") + 4;
        if (!strncmp(rest, "at ", 3)) {
            if (sscanf(rest, "at %lld,%lld", &x, &y) != 2) continue;
            R.type = 0; R.t = intern(n1); R.dx = x; R.dy = y;
        } else if (!strncmp(rest, "between ", 8)) {
            if (sscanf(rest, "between %255s and %255s", n2, n3) != 2) continue;
            R.type = 2; R.t = intern(n1); R.a = intern(n2); R.b = intern(n3);
        } else {
            if (sscanf(rest, "%lld,%lld from %255s", &x, &y, n2) != 3) continue;
            R.type = 1; R.t = intern(n1); R.a = intern(n2); R.dx = x; R.dy = y;
        }
        if (nr == cap) { cap = cap ? cap * 2 : 1024; r = realloc(r, cap * sizeof(Rule)); }
        r[nr++] = R;
    }
    int s = intern("SHOVEL");
    double *X = calloc(nn + 1, sizeof(double)), *Y = calloc(nn + 1, sizeof(double));
    char *k = calloc(nn + 1, 1);
    int changed = 1;
    while (changed) {
        changed = 0;
        for (int i = 0; i < nr; i++) {
            Rule *q = &r[i];
            int t = q->t, a = q->a, b = q->b;
            if (q->type == 0) {
                if (!k[t]) { X[t] = q->dx; Y[t] = q->dy; k[t] = 1; changed = 1; }
            } else if (q->type == 1) {
                if (k[a] && !k[t]) {
                    X[t] = X[a] + q->dx; Y[t] = Y[a] + q->dy; k[t] = 1; changed = 1;
                } else if (k[t] && !k[a]) {
                    X[a] = X[t] - q->dx; Y[a] = Y[t] - q->dy; k[a] = 1; changed = 1;
                }
            } else {
                if (k[a] && k[b] && !k[t]) {
                    X[t] = (X[a] + X[b]) / 2; Y[t] = (Y[a] + Y[b]) / 2; k[t] = 1; changed = 1;
                } else if (k[t] && k[a] && !k[b]) {
                    X[b] = 2 * X[t] - X[a]; Y[b] = 2 * Y[t] - Y[a]; k[b] = 1; changed = 1;
                } else if (k[t] && k[b] && !k[a]) {
                    X[a] = 2 * X[t] - X[b]; Y[a] = 2 * Y[t] - Y[b]; k[a] = 1; changed = 1;
                }
            }
        }
    }
    pr(X[s]); printf(","); pr(Y[s]); printf("\n");

    long long *px = malloc((nn + 1) * sizeof(long long));
    long long *py = malloc((nn + 1) * sizeof(long long));
    char *alive = malloc(nn + 1);
    int m = 0;
    for (int i = 0; i < nn; i++) {
        if (!k[i]) continue;
        px[m] = llround(2 * X[i]);
        py[m] = llround(2 * Y[i]);
        alive[m] = 1;
        m++;
    }

    long long *sa = malloc((m + 1) * sizeof(long long));
    long long *da = malloc((m + 1) * sizeof(long long));
    for (int i = 0; i < m; i++) { sa[i] = px[i] + py[i]; da[i] = px[i] - py[i]; }
    long long sv = 0, dv = 0;
    int cs = mode(sa, m, &sv), cd = mode(da, m, &dv);
    if (cs >= 10 && cd >= 10) {
        double cx = (double)(sv + dv) / 4.0, cy = (double)(sv - dv) / 4.0;
        pr(cx); printf(","); pr(cy); printf("\n");
        return 0;
    }

    long long ax = 0, ay = 0, adx = 0, ady = 0, bx = 0, by = 0, bdx = 0, bdy = 0;
    int c1 = findline(px, py, alive, m, &ax, &ay, &adx, &ady);
    int c2 = findline(px, py, alive, m, &bx, &by, &bdx, &bdy);
    if (!c1 || !c2) {
        printf("-\n");
        return 0;
    }
    double cross = (double)adx * bdy - (double)ady * bdx;
    double t = ((double)(bx - ax) * bdy - (double)(by - ay) * bdx) / cross;
    double cx = (ax + t * adx) / 2.0, cy = (ay + t * ady) / 2.0;
    pr(cx); printf(","); pr(cy); printf("\n");
    return 0;
}

#include <bits/stdc++.h>
using namespace std;

int H, W, N, T;
vector<string> g;
vector<array<int,4>> eidv;

struct St {
    vector<signed char> e;
    vector<int> par, sz;
    int find(int x) {
        while (par[x] != x) { par[x] = par[par[x]]; x = par[x]; }
        return x;
    }
};

static inline int endA(int id) { return id >> 1; }
static inline int endB(int id) { return (id & 1) ? (id >> 1) + W : (id >> 1) + 1; }

bool setE(St& s, int id, int v, bool cyc, vector<int>& wl) {
    s.e[id] = v;
    int a = endA(id), b = endB(id);
    if (v == 1 && cyc) {
        int ra = s.find(a), rb = s.find(b);
        if (ra == rb) {
            if (s.sz[ra] != T) return false;
        } else {
            if (s.sz[ra] < s.sz[rb]) swap(ra, rb);
            s.par[rb] = ra;
            s.sz[ra] += s.sz[rb];
        }
    }
    wl.push_back(a);
    wl.push_back(b);
    return true;
}

bool propagate(St& s, bool cyc, vector<int> wl) {
    while (true) {
        while (!wl.empty()) {
            int c = wl.back();
            wl.pop_back();
            if (g[c / W][c % W] == '#') continue;
            int yes = 0, unk = 0;
            for (int d = 0; d < 4; d++) {
                int id = eidv[c][d];
                if (id < 0) continue;
                if (s.e[id] == 1) yes++;
                else if (s.e[id] == -1) unk++;
            }
            if (yes > 2 || yes + unk < 2) return false;
            if (unk == 0) continue;
            int val;
            if (yes == 2) val = 0;
            else if (yes + unk == 2) val = 1;
            else continue;
            for (int d = 0; d < 4; d++) {
                int id = eidv[c][d];
                if (id < 0 || s.e[id] != -1) continue;
                if (!setE(s, id, val, cyc, wl)) return false;
            }
        }
        if (!cyc) return true;
        bool ch = false;
        for (int id = 0; id < 2 * N; id++) {
            if (s.e[id] != -1) continue;
            int ra = s.find(endA(id)), rb = s.find(endB(id));
            if (ra == rb && s.sz[ra] < T) {
                if (!setE(s, id, 0, cyc, wl)) return false;
                ch = true;
            }
        }
        if (!ch) return true;
    }
}

long long answer = -1;

long long costOf(const St& s) {
    long long tot = 0;
    for (int c = 0; c < N; c++) {
        int r = c / W, col = c % W;
        if (g[r][col] == '#') continue;
        bool u = eidv[c][0] >= 0 && s.e[eidv[c][0]] == 1;
        bool d = eidv[c][1] >= 0 && s.e[eidv[c][1]] == 1;
        bool l = eidv[c][2] >= 0 && s.e[eidv[c][2]] == 1;
        bool rt = eidv[c][3] >= 0 && s.e[eidv[c][3]] == 1;
        int base = 0;
        if (u && d) base = 2;
        else if (l && rt) base = 3;
        else if (d && rt) base = 5;
        else if (d && l) base = 7;
        else if (u && rt) base = 11;
        else if (u && l) base = 13;
        tot += (long long)base * (1 + r + 1000LL * col);
    }
    return tot;
}

bool search(St& s) {
    int pick = -1;
    for (int c = 0; c < N && pick < 0; c++) {
        if (g[c / W][c % W] == '#') continue;
        int yes = 0, un = -1;
        for (int d = 0; d < 4; d++) {
            int id = eidv[c][d];
            if (id < 0) continue;
            if (s.e[id] == 1) yes++;
            else if (s.e[id] == -1) un = id;
        }
        if (un >= 0 && yes == 1) pick = un;
    }
    if (pick < 0)
        for (int id = 0; id < 2 * N; id++)
            if (s.e[id] == -1) { pick = id; break; }
    if (pick < 0) {
        int r0 = -1;
        for (int c = 0; c < N; c++)
            if (g[c / W][c % W] != '#') { r0 = c; break; }
        if (r0 >= 0 && s.sz[s.find(r0)] != T) return false;
        answer = costOf(s);
        return true;
    }
    for (int v = 1; v >= 0; v--) {
        St t = s;
        vector<int> wl;
        if (!setE(t, pick, v, true, wl)) continue;
        if (!propagate(t, true, wl)) continue;
        if (search(t)) return true;
    }
    return false;
}

int main() {
    string line;
    while (getline(cin, line)) {
        if (!line.empty() && line.back() == '\r') line.pop_back();
        if (!line.empty()) g.push_back(line);
    }
    H = g.size();
    W = g[0].size();
    N = H * W;
    T = 0;
    for (auto& r : g) for (char ch : r) if (ch != '#') T++;
    eidv.assign(N, {-1, -1, -1, -1});
    for (int c = 0; c < N; c++) {
        int r = c / W, col = c % W;
        if (r > 0) eidv[c][0] = 2 * (c - W) + 1;
        if (r < H - 1) eidv[c][1] = 2 * c + 1;
        if (col > 0) eidv[c][2] = 2 * (c - 1);
        if (col < W - 1) eidv[c][3] = 2 * c;
    }
    St s;
    s.e.assign(2 * N, 0);
    for (int id = 0; id < 2 * N; id++) {
        int a = endA(id);
        int ca = a / W, cola = a % W;
        bool ok;
        if (id & 1) ok = ca < H - 1;
        else ok = cola < W - 1;
        if (!ok) continue;
        int b = endB(id);
        if (g[a / W][a % W] != '#' && g[b / W][b % W] != '#') s.e[id] = -1;
    }
    for (int c = 0; c < N; c++) {
        char ch = g[c / W][c % W];
        if (ch == '#' || ch == '.') continue;
        bool u = ch == '|' || ch == 'L' || ch == 'J';
        bool d = ch == '|' || ch == 'F' || ch == '7';
        bool l = ch == '-' || ch == '7' || ch == 'J';
        bool r = ch == '-' || ch == 'F' || ch == 'L';
        bool want[4] = {u, d, l, r};
        for (int k = 0; k < 4; k++) {
            int id = eidv[c][k];
            if (id < 0) continue;
            if (s.e[id] == 0 && want[k]) continue;
            s.e[id] = want[k] ? 1 : 0;
        }
    }
    s.par.resize(N);
    s.sz.assign(N, 1);
    for (int i = 0; i < N; i++) s.par[i] = i;
    vector<int> all(N);
    for (int i = 0; i < N; i++) all[i] = i;
    propagate(s, false, all);
    long long p1 = 0;
    for (int c = 0; c < N; c++) {
        if (g[c / W][c % W] == '#') continue;
        int yes = 0;
        for (int d = 0; d < 4; d++) {
            int id = eidv[c][d];
            if (id >= 0 && s.e[id] == 1) yes++;
        }
        if (yes == 2) {
            St tmp;
            // compute cost for this tile
            int r = c / W, col = c % W;
            bool u = eidv[c][0] >= 0 && s.e[eidv[c][0]] == 1;
            bool d = eidv[c][1] >= 0 && s.e[eidv[c][1]] == 1;
            bool l = eidv[c][2] >= 0 && s.e[eidv[c][2]] == 1;
            bool rt = eidv[c][3] >= 0 && s.e[eidv[c][3]] == 1;
            int base = 0;
            if (u && d) base = 2;
            else if (l && rt) base = 3;
            else if (d && rt) base = 5;
            else if (d && l) base = 7;
            else if (u && rt) base = 11;
            else if (u && l) base = 13;
            p1 += (long long)base * (1 + r + 1000LL * col);
        }
    }
    // part 2
    bool ok = true;
    for (int id = 0; id < 2 * N && ok; id++) {
        if (s.e[id] != 1) continue;
        int ra = s.find(endA(id)), rb = s.find(endB(id));
        if (ra == rb) {
            if (s.sz[ra] != T) ok = false;
        } else {
            if (s.sz[ra] < s.sz[rb]) swap(ra, rb);
            s.par[rb] = ra;
            s.sz[ra] += s.sz[rb];
        }
    }
    if (ok && propagate(s, true, all)) search(s);
    printf("%lld\n%lld\n", p1, answer);
}

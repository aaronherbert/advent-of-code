#include <bits/stdc++.h>
using namespace std;

struct Rule {
    string name;
    int type; // 0 at, 1 offset, 2 between
    long long a, b;
    string r1, r2;
};

int main() {
    string line;
    vector<Rule> rules;
    while (getline(cin, line)) {
        istringstream ss(line);
        string name, is, t;
        if (!(ss >> name >> is >> t)) continue;
        Rule r;
        r.name = name;
        r.a = r.b = 0;
        if (t == "at") {
            string c;
            ss >> c;
            sscanf(c.c_str(), "%lld,%lld", &r.a, &r.b);
            r.type = 0;
        } else if (t == "between") {
            string and_;
            ss >> r.r1 >> and_ >> r.r2;
            r.type = 2;
        } else {
            string from;
            ss >> from >> r.r1;
            sscanf(t.c_str(), "%lld,%lld", &r.a, &r.b);
            r.type = 1;
        }
        rules.push_back(r);
    }
    typedef pair<long long, long long> P;
    map<string, P> pos;
    bool changed = true;
    while (changed) {
        changed = false;
        for (auto &r : rules) {
            auto in = pos.find(r.name);
            bool kn = in != pos.end();
            if (r.type == 0) {
                if (!kn) { pos[r.name] = {r.a, r.b}; changed = true; }
            } else if (r.type == 1) {
                auto it = pos.find(r.r1);
                if (it != pos.end()) {
                    if (!kn) {
                        pos[r.name] = {it->second.first + r.a, it->second.second + r.b};
                        changed = true;
                    }
                } else if (kn) {
                    P v = in->second;
                    pos[r.r1] = {v.first - r.a, v.second - r.b};
                    changed = true;
                }
            } else {
                auto i1 = pos.find(r.r1), i2 = pos.find(r.r2);
                bool k1 = i1 != pos.end(), k2 = i2 != pos.end();
                if (k1 && k2) {
                    if (!kn) {
                        pos[r.name] = {(i1->second.first + i2->second.first) / 2,
                                       (i1->second.second + i2->second.second) / 2};
                        changed = true;
                    }
                } else if (kn && k1) {
                    P z = in->second, x = i1->second;
                    pos[r.r2] = {2 * z.first - x.first, 2 * z.second - x.second};
                    changed = true;
                } else if (kn && k2) {
                    P z = in->second, x = i2->second;
                    pos[r.r1] = {2 * z.first - x.first, 2 * z.second - x.second};
                    changed = true;
                }
            }
        }
    }
    // Linear system for remaining unknowns
    map<string, int> idx;
    vector<string> names;
    auto getIdx = [&](const string &s) {
        auto it = idx.find(s);
        if (it != idx.end()) return it->second;
        int k = names.size();
        idx[s] = k;
        names.push_back(s);
        return k;
    };
    struct Eq { map<int, long double> c; long double rx, ry; };
    vector<Eq> eqs;
    for (auto &r : rules) {
        Eq e;
        e.rx = e.ry = 0;
        // list of (name, coef), constant rhs
        vector<pair<string, long double>> terms;
        long double cx = 0, cy = 0;
        if (r.type == 0) {
            terms = {{r.name, 1}};
            cx = r.a; cy = r.b;
        } else if (r.type == 1) {
            terms = {{r.name, 1}, {r.r1, -1}};
            cx = r.a; cy = r.b;
        } else {
            terms = {{r.name, 2}, {r.r1, -1}, {r.r2, -1}};
        }
        e.rx = cx; e.ry = cy;
        for (auto &t : terms) {
            auto it = pos.find(t.first);
            if (it != pos.end()) {
                e.rx -= t.second * it->second.first;
                e.ry -= t.second * it->second.second;
            } else {
                e.c[getIdx(t.first)] += t.second;
            }
        }
        if (!e.c.empty()) eqs.push_back(e);
    }
    int n = names.size(), m = eqs.size();
    if (n > 0) {
        vector<vector<long double>> M(m, vector<long double>(n + 2, 0));
        for (int i = 0; i < m; i++) {
            for (auto &kv : eqs[i].c) M[i][kv.first] = kv.second;
            M[i][n] = eqs[i].rx;
            M[i][n + 1] = eqs[i].ry;
        }
        const long double eps = 1e-9L;
        vector<int> pivRow(n, -1);
        int row = 0;
        for (int c = 0; c < n && row < m; c++) {
            int best = row;
            for (int i = row; i < m; i++)
                if (fabsl(M[i][c]) > fabsl(M[best][c])) best = i;
            if (fabsl(M[best][c]) < eps) continue;
            swap(M[row], M[best]);
            long double d = M[row][c];
            for (int j = 0; j < n + 2; j++) M[row][j] /= d;
            for (int i = 0; i < m; i++) {
                if (i == row) continue;
                long double f = M[i][c];
                if (fabsl(f) < 1e-15L) continue;
                for (int j = 0; j < n + 2; j++) M[i][j] -= f * M[row][j];
            }
            pivRow[c] = row;
            row++;
        }
        for (int c = 0; c < n; c++) {
            if (pivRow[c] < 0) continue;
            int i = pivRow[c];
            bool ok = true;
            for (int j = 0; j < n; j++)
                if (j != c && fabsl(M[i][j]) > eps) { ok = false; break; }
            if (ok)
                pos[names[c]] = {llroundl(M[i][n]), llroundl(M[i][n + 1])};
        }
    }
    for (string nm : {"SHOVEL", "X"}) {
        auto it = pos.find(nm);
        if (it == pos.end())
            puts("?");
        else
            printf("%lld,%lld\n", it->second.first, it->second.second);
    }
}

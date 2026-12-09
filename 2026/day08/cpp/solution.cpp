#include <bits/stdc++.h>
using namespace std;
typedef long long ll;

static string seedStr;

char at(ll p) {
    ll s = seedStr.size();
    while (p > s) {
        ll N = (ll)sqrtl(2.0L * (long double)(p - s));
        if (N < 1) N = 1;
        while (s + N * (N + 1) / 2 < p) N++;
        while (N > 1 && s + (N - 1) * N / 2 >= p) N--;
        ll prev = s + (N - 1) * N / 2;
        ll k = p - prev;
        p = 2 * N - k;
    }
    return seedStr[p - 1];
}

int main() {
    string line;
    vector<string> vals;
    while (getline(cin, line)) {
        size_t c = line.find(':');
        string v = (c == string::npos) ? line : line.substr(c + 1);
        string t;
        for (char ch : v)
            if (!isspace((unsigned char)ch)) t += ch;
        if (!t.empty()) vals.push_back(t);
    }
    seedStr = vals[0];
    ll start = stoll(vals[1]);
    ll len = stoll(vals[2]);
    for (int part = 0; part < 2; part++) {
        ll st = start + (part ? 100000000000000LL : 0);
        string r;
        for (ll i = 0; i < len; i++) r += at(st + i);
        cout << r << "\n";
    }
}

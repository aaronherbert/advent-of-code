using System.Collections.Generic;

var lines = Console.In.ReadToEnd().Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
var pos = new Dictionary<string, (long, long)>();
var cons = new List<string[]>();
(long, long) P(string s)
{
    var p = s.Split(',');
    return (long.Parse(p[0]), long.Parse(p[1]));
}
foreach (var l in lines)
{
    var t = l.Split(' ', StringSplitOptions.RemoveEmptyEntries);
    if (t.Length < 4 || t[1] != "is") continue;
    if (t[2] == "at") pos[t[0]] = P(t[3]);
    else if (t[2] == "between" && t.Length >= 6) cons.Add(t);
    else if (t.Length >= 5 && t[3] == "from") cons.Add(t);
}
// each constraint as terms: (name, coef) and rhs
List<(string, double)[]> terms = new();
List<(double, double)> rhs = new();
foreach (var t in cons)
{
    if (t[2] == "between")
    {
        terms.Add(new[] { (t[0], 2.0), (t[3], -1.0), (t[5], -1.0) });
        rhs.Add((0, 0));
    }
    else
    {
        var o = P(t[2]);
        terms.Add(new[] { (t[0], 1.0), (t[4], -1.0) });
        rhs.Add((o.Item1, o.Item2));
    }
}
bool changed = true;
while (changed)
{
    changed = false;
    for (int i = 0; i < terms.Count; i++)
    {
        string unk = null; double uc = 0; int cnt = 0;
        double sx = rhs[i].Item1, sy = rhs[i].Item2;
        foreach (var (n, c) in terms[i])
        {
            if (pos.TryGetValue(n, out var p)) { sx -= c * p.Item1; sy -= c * p.Item2; }
            else if (unk == null || unk == n) { unk = n; uc += c; if (cnt == 0) cnt = 1; }
            else cnt = 2;
        }
        if (unk != null && cnt == 1 && uc != 0)
        {
            pos[unk] = ((long)Math.Round(sx / uc), (long)Math.Round(sy / uc));
            changed = true;
        }
    }
}
// Gaussian elimination for remaining unknowns
var idx = new Dictionary<string, int>();
var rows = new List<int>();
for (int i = 0; i < terms.Count; i++)
{
    bool any = false;
    foreach (var (n, c) in terms[i]) if (!pos.ContainsKey(n)) { any = true; if (!idx.ContainsKey(n)) idx[n] = idx.Count; }
    if (any) rows.Add(i);
}
int N = idx.Count, M = rows.Count;
if (N > 0 && N <= 3000)
{
    var a = new double[M, N + 2];
    for (int r = 0; r < M; r++)
    {
        int i = rows[r];
        double sx = rhs[i].Item1, sy = rhs[i].Item2;
        foreach (var (n, c) in terms[i])
        {
            if (pos.TryGetValue(n, out var p)) { sx -= c * p.Item1; sy -= c * p.Item2; }
            else a[r, idx[n]] += c;
        }
        a[r, N] = sx; a[r, N + 1] = sy;
    }
    var pivRow = new int[N];
    Array.Fill(pivRow, -1);
    int row = 0;
    for (int c = 0; c < N && row < M; c++)
    {
        int best = row;
        for (int r = row + 1; r < M; r++) if (Math.Abs(a[r, c]) > Math.Abs(a[best, c])) best = r;
        if (Math.Abs(a[best, c]) < 1e-9) continue;
        if (best != row) for (int k = 0; k < N + 2; k++) (a[row, k], a[best, k]) = (a[best, k], a[row, k]);
        double pv = a[row, c];
        for (int k = 0; k < N + 2; k++) a[row, k] /= pv;
        for (int r = 0; r < M; r++)
        {
            if (r == row) continue;
            double f = a[r, c];
            if (Math.Abs(f) < 1e-12) continue;
            for (int k = 0; k < N + 2; k++) a[r, k] -= f * a[row, k];
        }
        pivRow[c] = row;
        row++;
    }
    foreach (var (name, c) in idx)
    {
        int r = pivRow[c];
        if (r < 0) continue;
        bool ok = true;
        for (int k = 0; k < N; k++) if (k != c && Math.Abs(a[r, k]) > 1e-9) { ok = false; break; }
        if (ok) pos[name] = ((long)Math.Round(a[r, N]), (long)Math.Round(a[r, N + 1]));
    }
}
string F(string n) => pos.TryGetValue(n, out var v) ? $"{v.Item1},{v.Item2}" : "?";
Console.WriteLine(F("SHOVEL"));
Console.WriteLine(F("X"));

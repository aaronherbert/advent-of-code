using System.Collections.Generic;
using System.Globalization;
using System.Linq;

var lines = Console.In.ReadToEnd().Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
var pos = new Dictionary<string, (decimal, decimal)>();
var cons = new List<string[]>();
foreach (var l in lines)
{
    if (l.Length == 0) continue;
    cons.Add(l.Split(' ', StringSplitOptions.RemoveEmptyEntries));
}
var inv = CultureInfo.InvariantCulture;
decimal P(string s) => decimal.Parse(s, NumberStyles.AllowLeadingSign | NumberStyles.AllowDecimalPoint, inv);

bool changed = true;
while (changed)
{
    changed = false;
    foreach (var t in cons)
    {
        string name = t[0];
        if (t.Length > 3 && t[2] == "at")
        {
            if (!pos.ContainsKey(name))
            {
                var p = t[3].Split(',');
                pos[name] = (P(p[0]), P(p[1]));
                changed = true;
            }
        }
        else if (t.Length > 5 && t[2] == "between")
        {
            string an = t[3], bn = t[5];
            bool hn = pos.TryGetValue(name, out var z);
            bool ha = pos.TryGetValue(an, out var a);
            bool hb = pos.TryGetValue(bn, out var b);
            if (ha && hb && !hn) { pos[name] = ((a.Item1 + b.Item1) / 2, (a.Item2 + b.Item2) / 2); changed = true; }
            else if (hn && ha && !hb) { pos[bn] = (2 * z.Item1 - a.Item1, 2 * z.Item2 - a.Item2); changed = true; }
            else if (hn && hb && !ha) { pos[an] = (2 * z.Item1 - b.Item1, 2 * z.Item2 - b.Item2); changed = true; }
        }
        else if (t.Length > 4 && t[3] == "from")
        {
            var p = t[2].Split(',');
            decimal dx = P(p[0]), dy = P(p[1]);
            string rn = t[4];
            bool hn = pos.TryGetValue(name, out var z);
            bool hr = pos.TryGetValue(rn, out var r);
            if (hr && !hn) { pos[name] = (r.Item1 + dx, r.Item2 + dy); changed = true; }
            else if (hn && !hr) { pos[rn] = (z.Item1 - dx, z.Item2 - dy); changed = true; }
        }
    }
}

// Remaining system: linear elimination
var idx = new Dictionary<string, int>();
var names = new List<string>();
var eqs = new List<(List<(string, decimal)> terms, decimal rx, decimal ry)>();
foreach (var t in cons)
{
    var terms = new List<(string, decimal)>();
    decimal rx = 0, ry = 0;
    if (t.Length > 3 && t[2] == "at") continue;
    if (t.Length > 5 && t[2] == "between")
    {
        terms.Add((t[0], 2)); terms.Add((t[3], -1)); terms.Add((t[5], -1));
    }
    else if (t.Length > 4 && t[3] == "from")
    {
        var p = t[2].Split(',');
        rx = P(p[0]); ry = P(p[1]);
        terms.Add((t[0], 1)); terms.Add((t[4], -1));
    }
    else continue;
    var cl = new Dictionary<string, decimal>();
    foreach (var (nm, c) in terms)
    {
        if (pos.TryGetValue(nm, out var kv)) { rx -= c * kv.Item1; ry -= c * kv.Item2; }
        else { cl.TryGetValue(nm, out var o); cl[nm] = o + c; }
    }
    if (cl.Count == 0) continue;
    var tl = new List<(string, decimal)>();
    foreach (var kv in cl)
    {
        if (kv.Value == 0) continue;
        if (!idx.ContainsKey(kv.Key)) { idx[kv.Key] = names.Count; names.Add(kv.Key); }
        tl.Add((kv.Key, kv.Value));
    }
    if (tl.Count == 0) continue;
    eqs.Add((tl, rx, ry));
}
if (names.Count > 0)
{
    int n = names.Count, m = eqs.Count;
    var M = new decimal[m, n + 2];
    for (int i = 0; i < m; i++)
    {
        foreach (var (nm, c) in eqs[i].terms) M[i, idx[nm]] += c;
        M[i, n] = eqs[i].rx; M[i, n + 1] = eqs[i].ry;
    }
    decimal eps = 0.000000001m;
    var pivRow = new int[n];
    Array.Fill(pivRow, -1);
    int row = 0;
    for (int c = 0; c < n && row < m; c++)
    {
        int best = -1; decimal bv = eps;
        for (int i = row; i < m; i++)
            if (Math.Abs(M[i, c]) > bv) { bv = Math.Abs(M[i, c]); best = i; }
        if (best < 0) continue;
        if (best != row)
            for (int j = 0; j < n + 2; j++) (M[row, j], M[best, j]) = (M[best, j], M[row, j]);
        decimal pv = M[row, c];
        for (int j = 0; j < n + 2; j++) M[row, j] /= pv;
        for (int i = 0; i < m; i++)
        {
            if (i == row) continue;
            decimal f = M[i, c];
            if (f == 0) continue;
            for (int j = 0; j < n + 2; j++) M[i, j] -= f * M[row, j];
        }
        pivRow[c] = row;
        row++;
    }
    for (int c = 0; c < n; c++)
    {
        if (pivRow[c] < 0) continue;
        int r = pivRow[c];
        bool ok = true;
        for (int j = 0; j < n; j++)
            if (j != c && Math.Abs(M[r, j]) > eps) { ok = false; break; }
        if (ok) pos[names[c]] = (M[r, n], M[r, n + 1]);
    }
}

string F(decimal d)
{
    d = Math.Round(d, 6);
    if (d == decimal.Truncate(d)) return ((long)d).ToString(inv);
    return d.ToString(inv);
}
string Show((decimal, decimal) v) => F(v.Item1) + "," + F(v.Item2);

Console.WriteLine(pos.TryGetValue("SHOVEL", out var sp) ? Show(sp) : "-");
Console.WriteLine(pos.TryGetValue("X", out var xp) ? Show(xp) : "-");

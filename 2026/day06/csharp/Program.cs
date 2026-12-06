using System;
using System.Collections.Generic;
using System.Linq;

var adj = new Dictionary<int, HashSet<int>>();
void Add(int a, int b)
{
    if (!adj.TryGetValue(a, out var s)) adj[a] = s = new HashSet<int>();
    s.Add(b);
}
foreach (var raw in Console.In.ReadToEnd().Split('\n'))
{
    var line = raw.Trim();
    if (line.Length == 0) continue;
    var p = line.Split('-');
    int a = int.Parse(p[0]);
    foreach (var t in p[1].Split(','))
    {
        int b = int.Parse(t.Trim());
        Add(a, b); Add(b, a);
    }
}
int n = (int)Math.Round(Math.Sqrt(adj.Count));
Dictionary<int, int> Bfs(int s)
{
    var d = new Dictionary<int, int> { [s] = 0 };
    var q = new Queue<int>();
    q.Enqueue(s);
    while (q.Count > 0)
    {
        int u = q.Dequeue();
        foreach (var v in adj[u])
            if (!d.ContainsKey(v)) { d[v] = d[u] + 1; q.Enqueue(v); }
    }
    return d;
}
var corners = adj.Where(kv => kv.Value.Count == 2).Select(kv => kv.Key).OrderBy(x => x).ToList();
int A = corners[0];
var dA = Bfs(A);
int B = corners.First(c => dA[c] == n - 1);
var dB = Bfs(B);
var pos = new Dictionary<int, (int, int)>();
foreach (var id in adj.Keys)
{
    int x = (dA[id] - dB[id] + n - 1) / 2;
    int y = dA[id] - x;
    pos[id] = (x, y);
}
int mid = (n - 1) / 2;
int center = pos.First(kv => kv.Value == (mid, mid)).Key;

var targets = new[] { (1, 47, 30), (2, 29, 59), (3, 56, 35) };
string res = "";
for (int o = 0; o < 8 && res == ""; o++)
{
    bool sw = (o & 1) != 0;
    int sx = (o & 2) != 0 ? -1 : 1, sy = (o & 4) != 0 ? -1 : 1;
    (int, int) T((int, int) c)
    {
        int a = sw ? c.Item2 : c.Item1, b = sw ? c.Item1 : c.Item2;
        return (sx * a, sy * b);
    }
    var f = T(pos[1]);
    int tx = 47 - f.Item1, ty = 30 - f.Item2;
    bool ok = true;
    foreach (var (id, X, Y) in targets)
    {
        var r = T(pos[id]);
        if (r.Item1 + tx != X || r.Item2 + ty != Y) ok = false;
    }
    if (ok)
    {
        var r = T(pos[2026]);
        res = (r.Item1 + tx) + "," + (r.Item2 + ty);
    }
}
Console.WriteLine(center);
Console.WriteLine(res);

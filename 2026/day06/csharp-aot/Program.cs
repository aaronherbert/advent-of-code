using System.Text;

var adj = new Dictionary<int, HashSet<int>>();
void Add(int a, int b)
{
    if (!adj.TryGetValue(a, out var s)) adj[a] = s = new HashSet<int>();
    s.Add(b);
    if (!adj.TryGetValue(b, out var t)) adj[b] = t = new HashSet<int>();
    t.Add(a);
}
foreach (var raw in Console.In.ReadToEnd().Split('\n'))
{
    var line = raw.Trim();
    if (line.Length == 0) continue;
    int d = line.IndexOf('-');
    int a = int.Parse(line.Substring(0, d));
    foreach (var p in line.Substring(d + 1).Split(',', StringSplitOptions.RemoveEmptyEntries))
        Add(a, int.Parse(p.Trim()));
}
int total = adj.Count;
int n = (int)Math.Round(Math.Sqrt(total));
var corners = adj.Where(kv => kv.Value.Count == 2).Select(kv => kv.Key).OrderBy(x => x).ToList();

Dictionary<int, int> Bfs(int s)
{
    var dist = new Dictionary<int, int> { [s] = 0 };
    var q = new Queue<int>();
    q.Enqueue(s);
    while (q.Count > 0)
    {
        int u = q.Dequeue();
        foreach (var v in adj[u])
            if (!dist.ContainsKey(v)) { dist[v] = dist[u] + 1; q.Enqueue(v); }
    }
    return dist;
}
int c0 = corners[0];
var d0 = Bfs(c0);
var adjC = corners.Where(c => d0[c] == n - 1).ToList();
int A = adjC[0], B = adjC[1];
var dA = Bfs(A);
var dB = Bfs(B);
var pos = new Dictionary<int, (int x, int y)>();
foreach (var k in adj.Keys)
    pos[k] = ((d0[k] - dA[k] + n - 1) / 2, (d0[k] - dB[k] + n - 1) / 2);

int mid = (n - 1) / 2;
int p1 = 0;
foreach (var kv in pos) if (kv.Value.x == mid && kv.Value.y == mid) p1 = kv.Key;
Console.WriteLine(p1);

var targets = new[] { (1, 47, 30), (2, 29, 59), (3, 56, 35) };
string res = "-";
for (int sw = 0; sw < 2; sw++)
for (int sx = -1; sx <= 1; sx += 2)
for (int sy = -1; sy <= 1; sy += 2)
{
    (int, int) T((int x, int y) p)
    {
        int a = sw == 1 ? p.y : p.x;
        int b = sw == 1 ? p.x : p.y;
        return (sx * a, sy * b);
    }
    var t1 = T(pos[1]);
    int ox = 47 - t1.Item1, oy = 30 - t1.Item2;
    bool ok = true;
    foreach (var (id, tx, ty) in targets)
    {
        var t = T(pos[id]);
        if (t.Item1 + ox != tx || t.Item2 + oy != ty) ok = false;
    }
    if (ok)
    {
        var t = T(pos[2026]);
        res = (t.Item1 + ox) + "," + (t.Item2 + oy);
    }
}
Console.WriteLine(res);

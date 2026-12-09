using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;

class P
{
    static int R, C, N;
    static bool[] wall;
    static int[] dr = { -1, 0, 1, 0 }, dc = { 0, 1, 0, -1 };
    static Stack<int> stk = new Stack<int>();
    static string[] g;

    static int Nb(int cell, int d)
    {
        int r = cell / C + dr[d], c = cell % C + dc[d];
        if (r < 0 || c < 0 || r >= R || c >= C) return -1;
        return r * C + c;
    }

    static bool Set(byte[] s, int cell, int d, byte v)
    {
        int i = cell * 4 + d;
        if (s[i] == v) return true;
        if (s[i] != 0) return false;
        int nb = Nb(cell, d);
        if (nb < 0 || wall[nb])
        {
            if (v == 1) return false;
            s[i] = v; stk.Push(cell); return true;
        }
        s[i] = v;
        s[nb * 4 + (d + 2) % 4] = v;
        stk.Push(cell); stk.Push(nb);
        return true;
    }

    static bool Prop(byte[] s)
    {
        while (stk.Count > 0)
        {
            int c = stk.Pop();
            if (wall[c]) continue;
            int on = 0, unk = 0;
            for (int d = 0; d < 4; d++) { if (s[c * 4 + d] == 1) on++; else if (s[c * 4 + d] == 0) unk++; }
            if (on > 2 || on + unk < 2) { stk.Clear(); return false; }
            if (unk == 0) continue;
            byte v;
            if (on == 2) v = 2; else if (on + unk == 2) v = 1; else continue;
            for (int d = 0; d < 4; d++)
                if (s[c * 4 + d] == 0 && !Set(s, c, d, v)) { stk.Clear(); return false; }
        }
        return true;
    }

    static int OnCount(byte[] s, int c)
    {
        int n = 0;
        for (int d = 0; d < 4; d++) if (s[c * 4 + d] == 1) n++;
        return n;
    }

    static byte[] Init()
    {
        var s = new byte[R * C * 4];
        stk.Clear();
        for (int r = 0; r < R; r++)
            for (int c = 0; c < C; c++)
            {
                char ch = g[r][c];
                if (ch == '#' || ch == '.') continue;
                string conn = ch switch { '|' => "UD", '-' => "LR", 'F' => "DR", '7' => "DL", 'L' => "UR", _ => "UL" };
                for (int d = 0; d < 4; d++)
                {
                    char dn = "URDL"[d];
                    Set(s, r * C + c, d, (byte)(conn.IndexOf(dn) >= 0 ? 1 : 2));
                }
            }
        for (int i = 0; i < R * C; i++) if (!wall[i]) stk.Push(i);
        return s;
    }

    static long Score(byte[] s)
    {
        long tot = 0;
        for (int r = 0; r < R; r++)
            for (int c = 0; c < C; c++)
            {
                int i = r * C + c;
                if (wall[i] || OnCount(s, i) != 2) continue;
                bool u = s[i * 4] == 1, ri = s[i * 4 + 1] == 1, dn = s[i * 4 + 2] == 1, l = s[i * 4 + 3] == 1;
                int b;
                if (u && dn) b = 2;
                else if (l && ri) b = 3;
                else if (dn && ri) b = 5;
                else if (dn && l) b = 7;
                else if (u && ri) b = 11;
                else b = 13;
                tot += (long)b * (1 + r + 1000L * c);
            }
        return tot;
    }

    // Flow
    static int[] head, nxt, to, cap, level, it;
    static int ec;
    static void AddE(int u, int v, int c)
    {
        to[ec] = v; cap[ec] = c; nxt[ec] = head[u]; head[u] = ec++;
        to[ec] = u; cap[ec] = 0; nxt[ec] = head[v]; head[v] = ec++;
    }
    static bool Bfs(int S, int T)
    {
        Array.Fill(level, -1);
        var q = new Queue<int>();
        level[S] = 0; q.Enqueue(S);
        while (q.Count > 0)
        {
            int u = q.Dequeue();
            for (int e = head[u]; e >= 0; e = nxt[e])
                if (cap[e] > 0 && level[to[e]] < 0) { level[to[e]] = level[u] + 1; q.Enqueue(to[e]); }
        }
        return level[T] >= 0;
    }
    static int Dfs(int u, int T, int f)
    {
        if (u == T) return f;
        for (; it[u] >= 0; it[u] = nxt[it[u]])
        {
            int e = it[u];
            if (cap[e] > 0 && level[to[e]] == level[u] + 1)
            {
                int r = Dfs(to[e], T, Math.Min(f, cap[e]));
                if (r > 0) { cap[e] -= r; cap[e ^ 1] += r; return r; }
            }
        }
        return 0;
    }

    // Tarjan
    static int[] idx, low, comp;
    static bool[] onst;
    static int cnt, ncomp;
    static Stack<int> tst = new Stack<int>();
    static void Tarjan(int u)
    {
        idx[u] = low[u] = ++cnt;
        tst.Push(u); onst[u] = true;
        for (int e = head[u]; e >= 0; e = nxt[e])
        {
            if (cap[e] <= 0) continue;
            int v = to[e];
            if (v >= R * C) continue;
            if (idx[v] == 0) { Tarjan(v); low[u] = Math.Min(low[u], low[v]); }
            else if (onst[v]) low[u] = Math.Min(low[u], idx[v]);
        }
        if (low[u] == idx[u])
        {
            while (true)
            {
                int w = tst.Pop(); onst[w] = false; comp[w] = ncomp;
                if (w == u) break;
            }
            ncomp++;
        }
    }

    static List<(int cell, int d, int e)> edgeIdx = new List<(int, int, int)>();

    static bool Force(byte[] s)
    {
        int V = R * C + 2, S = R * C, T = R * C + 1;
        Array.Fill(head, -1);
        ec = 0;
        edgeIdx.Clear();
        int need = 0, needW = 0;
        for (int i = 0; i < R * C; i++)
        {
            if (wall[i]) continue;
            int dem = 2 - OnCount(s, i);
            if (dem < 0) return false;
            bool black = ((i / C) + (i % C)) % 2 == 0;
            if (black)
            {
                need += dem;
                if (dem > 0) AddE(S, i, dem);
                for (int d = 0; d < 4; d++)
                {
                    int nb = Nb(i, d);
                    if (nb < 0 || wall[nb] || s[i * 4 + d] != 0) continue;
                    edgeIdx.Add((i, d, ec));
                    AddE(i, nb, 1);
                }
            }
            else
            {
                needW += dem;
                if (dem > 0) AddE(i, T, dem);
            }
        }
        if (need != needW) return false;
        int flow = 0;
        while (Bfs(S, T))
        {
            Array.Copy(head, it, V);
            int f;
            while ((f = Dfs(S, T, int.MaxValue)) > 0) flow += f;
        }
        if (flow != need) return false;
        Array.Clear(idx, 0, idx.Length);
        Array.Clear(onst, 0, onst.Length);
        cnt = 0; ncomp = 0; tst.Clear();
        for (int i = 0; i < R * C; i++)
            if (!wall[i] && idx[i] == 0) Tarjan(i);
        foreach (var (cell, d, e) in edgeIdx)
        {
            int v = to[e];
            if (comp[cell] != comp[v])
            {
                byte val = (byte)(cap[e] == 0 ? 1 : 2);
                if (!Set(s, cell, d, val)) { stk.Clear(); return false; }
            }
        }
        return true;
    }

    static int[] par, sz;
    static int Find(int x) { while (par[x] != x) { par[x] = par[par[x]]; x = par[x]; } return x; }

    static bool CycleOk(byte[] s)
    {
        for (int i = 0; i < par.Length; i++) { par[i] = i; sz[i] = 1; }
        var closed = new List<int>();
        for (int i = 0; i < R * C; i++)
        {
            if (wall[i]) continue;
            for (int d = 1; d <= 2; d++)
                if (s[i * 4 + d] == 1)
                {
                    int nb = Nb(i, d);
                    int a = Find(i), b = Find(nb);
                    if (a == b) closed.Add(a);
                    else { par[a] = b; sz[b] += sz[a]; }
                }
        }
        foreach (var x in closed) if (sz[Find(x)] != N) return false;
        return true;
    }

    static byte[] best;

    static bool Solve(byte[] s)
    {
        while (true)
        {
            if (!Prop(s)) return false;
            if (!Force(s)) { stk.Clear(); return false; }
            if (stk.Count == 0) break;
        }
        if (!CycleOk(s)) return false;
        int bc = -1, bd = -1, bk = int.MaxValue;
        for (int i = 0; i < R * C; i++)
        {
            if (wall[i]) continue;
            int on = OnCount(s, i);
            if (on >= 2) continue;
            int unk = 0, fd = -1;
            for (int d = 0; d < 4; d++) if (s[i * 4 + d] == 0) { unk++; if (fd < 0) fd = d; }
            int key = unk * 3 - on;
            if (key < bk) { bk = key; bc = i; bd = fd; }
        }
        if (bc < 0) { best = s; return true; }
        for (byte v = 1; v <= 2; v++)
        {
            var t = (byte[])s.Clone();
            stk.Clear();
            if (!Set(t, bc, bd, v)) { stk.Clear(); continue; }
            if (Solve(t)) return true;
        }
        stk.Clear();
        return false;
    }

    static void Run()
    {
        g = Console.In.ReadToEnd().Split('\n').Select(x => x.TrimEnd('\r')).Where(x => x.Length > 0).ToArray();
        R = g.Length; C = g[0].Length;
        wall = new bool[R * C];
        N = 0;
        for (int r = 0; r < R; r++)
            for (int c = 0; c < C; c++)
            {
                wall[r * C + c] = g[r][c] == '#';
                if (g[r][c] != '#') N++;
            }
        int V = R * C + 2;
        int maxE = 8 * R * C + 16;
        head = new int[V]; nxt = new int[maxE]; to = new int[maxE]; cap = new int[maxE];
        level = new int[V]; it = new int[V];
        idx = new int[V]; low = new int[V]; comp = new int[V]; onst = new bool[V];
        par = new int[R * C]; sz = new int[R * C];

        // Part 1: propagation plus degree-matching forcing (no connectivity requirement)
        var s1 = Init();
        while (true)
        {
            if (!Prop(s1)) break;
            if (!Force(s1)) { stk.Clear(); break; }
            if (stk.Count == 0) break;
        }
        stk.Clear();
        long p1 = Score(s1);

        var s2 = Init();
        long p2 = -1;
        if (Solve(s2)) p2 = Score(best);
        Console.WriteLine(p1);
        Console.WriteLine(p2);
    }

    static void Main()
    {
        var th = new Thread(Run, 768 * 1024 * 1024);
        th.Start();
        th.Join();
    }
}

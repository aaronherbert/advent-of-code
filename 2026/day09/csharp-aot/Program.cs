using System.Text;

class P
{
    static int H, W, V, N;
    static bool[] wall;
    static Stack<int> stk = new Stack<int>();
    static List<int> trail = new List<int>();
    static int[] dr = { -1, 1, 0, 0 };
    static int[] dc = { 0, 0, -1, 1 };
    static int total;

    static int Edge(int r, int c, int d)
    {
        switch (d)
        {
            case 0: return r > 0 ? V + (r - 1) * W + c : -1;
            case 1: return r < H - 1 ? V + r * W + c : -1;
            case 2: return c > 0 ? r * W + c - 1 : -1;
            default: return c < W - 1 ? r * W + c : -1;
        }
    }

    static bool Set(byte[] s, int e, byte v)
    {
        if (s[e] == v) return true;
        if (s[e] != 0) return false;
        s[e] = v;
        trail.Add(e);
        if (e < V) { stk.Push(e); stk.Push(e + 1); }
        else { int k = e - V; stk.Push(k); stk.Push(k + W); }
        return true;
    }

    static void Undo(byte[] s, int mark)
    {
        for (int i = trail.Count - 1; i >= mark; i--) s[trail[i]] = 0;
        trail.RemoveRange(mark, trail.Count - mark);
    }

    static bool Drain(byte[] s)
    {
        while (stk.Count > 0)
        {
            int cell = stk.Pop();
            if (wall[cell]) continue;
            int r = cell / W, c = cell % W;
            int ins = 0, unk = 0;
            for (int d = 0; d < 4; d++)
            {
                int e = Edge(r, c, d);
                if (e < 0) continue;
                if (s[e] == 1) ins++; else if (s[e] == 0) unk++;
            }
            if (ins > 2 || ins + unk < 2) return false;
            if (unk > 0 && (ins == 2 || ins + unk == 2))
            {
                byte v = (byte)(ins == 2 ? 2 : 1);
                for (int d = 0; d < 4; d++)
                {
                    int e = Edge(r, c, d);
                    if (e >= 0 && s[e] == 0) if (!Set(s, e, v)) return false;
                }
            }
        }
        return true;
    }

    static int Next(byte[] s, int cell, int prev)
    {
        int r = cell / W, c = cell % W;
        for (int d = 0; d < 4; d++)
        {
            int e = Edge(r, c, d);
            if (e >= 0 && s[e] == 1)
            {
                int n = (r + dr[d]) * W + c + dc[d];
                if (n != prev) return n;
            }
        }
        return -1;
    }

    static int InDeg(byte[] s, int cell)
    {
        int r = cell / W, c = cell % W, k = 0;
        for (int d = 0; d < 4; d++)
        {
            int e = Edge(r, c, d);
            if (e >= 0 && s[e] == 1) k++;
        }
        return k;
    }

    static bool Pass(byte[] s)
    {
        var vis = new bool[N];
        var deg = new int[N];
        for (int i = 0; i < N; i++) if (!wall[i]) deg[i] = InDeg(s, i);
        for (int i = 0; i < N; i++)
        {
            if (wall[i] || vis[i] || deg[i] != 1) continue;
            int prev = -1, cur = i, len = 1;
            vis[i] = true;
            while (true)
            {
                int n = Next(s, cur, prev);
                if (n < 0) break;
                prev = cur; cur = n; len++;
                vis[cur] = true;
                if (deg[cur] != 2) break;
            }
            if (len < total && cur != i)
            {
                int r1 = i / W, c1 = i % W;
                for (int d = 0; d < 4; d++)
                {
                    if (r1 + dr[d] < 0 || r1 + dr[d] >= H || c1 + dc[d] < 0 || c1 + dc[d] >= W) continue;
                    if ((r1 + dr[d]) * W + c1 + dc[d] != cur) continue;
                    int e = Edge(r1, c1, d);
                    if (e >= 0 && s[e] == 0) if (!Set(s, e, 2)) return false;
                }
            }
        }
        for (int i = 0; i < N; i++)
        {
            if (wall[i] || vis[i] || deg[i] != 2) continue;
            int prev = -1, cur = i, len = 0;
            while (true)
            {
                vis[cur] = true; len++;
                int n = Next(s, cur, prev);
                prev = cur; cur = n;
                if (cur == i || cur < 0 || vis[cur]) break;
            }
            if (len < total) return false;
        }
        return true;
    }

    static bool Prop(byte[] s)
    {
        while (true)
        {
            if (!Drain(s)) { stk.Clear(); return false; }
            if (!Pass(s)) { stk.Clear(); return false; }
            if (stk.Count == 0) return true;
        }
    }

    class Frame
    {
        public int Mark, From, U, M2, Phase;
    }

    static bool Solve(byte[] s)
    {
        var frames = new List<Frame>();
        frames.Add(new Frame { Mark = trail.Count, From = 0, Phase = 0 });
        bool failing = false;
        while (frames.Count > 0)
        {
            var f = frames[frames.Count - 1];
            if (failing)
            {
                stk.Clear();
                if (f.Phase == 1)
                {
                    Undo(s, f.M2);
                    f.Phase = 2;
                    if (Set(s, f.U, 2))
                    {
                        failing = false;
                        frames.Add(new Frame { Mark = trail.Count, From = f.U, Phase = 0 });
                    }
                }
                else
                {
                    Undo(s, f.Mark);
                    frames.RemoveAt(frames.Count - 1);
                }
                continue;
            }
            if (!Prop(s))
            {
                Undo(s, f.Mark);
                frames.RemoveAt(frames.Count - 1);
                failing = true;
                continue;
            }
            int u = -1;
            for (int e = f.From; e < s.Length; e++) if (s[e] == 0) { u = e; break; }
            if (u < 0) return true;
            f.U = u;
            f.M2 = trail.Count;
            f.Phase = 1;
            if (Set(s, u, 1))
                frames.Add(new Frame { Mark = trail.Count, From = u, Phase = 0 });
            else
                failing = true;
        }
        return false;
    }

    static long Cost(byte[] s)
    {
        long sum = 0;
        for (int i = 0; i < N; i++)
        {
            if (wall[i]) continue;
            int r = i / W, c = i % W;
            bool[] f = new bool[4];
            int k = 0;
            for (int d = 0; d < 4; d++)
            {
                int e = Edge(r, c, d);
                if (e >= 0 && s[e] == 1) { f[d] = true; k++; }
            }
            if (k != 2) continue;
            int b;
            if (f[0] && f[1]) b = 2;
            else if (f[2] && f[3]) b = 3;
            else if (f[1] && f[3]) b = 5;
            else if (f[1] && f[2]) b = 7;
            else if (f[0] && f[3]) b = 11;
            else b = 13;
            sum += (long)b * (1 + r + 1000L * c);
        }
        return sum;
    }

    static void Run()
    {
        var lines = Console.In.ReadToEnd().Split('\n').Select(x => x.TrimEnd('\r')).Where(x => x.Length > 0).ToArray();
        H = lines.Length; W = lines[0].Length; N = H * W; V = N;
        wall = new bool[N];
        var s = new byte[2 * V];
        // mark nonexistent edge slots as unusable
        for (int r = 0; r < H; r++) s[r * W + W - 1] = 2;
        for (int c = 0; c < W; c++) s[V + (H - 1) * W + c] = 2;
        total = 0;
        for (int i = 0; i < N; i++) { wall[i] = lines[i / W][i % W] == '#'; if (!wall[i]) total++; }
        for (int i = 0; i < N; i++)
        {
            int r = i / W, c = i % W;
            if (wall[i])
            {
                for (int d = 0; d < 4; d++)
                {
                    int e = Edge(r, c, d);
                    if (e >= 0 && s[e] == 0) s[e] = 2;
                }
                continue;
            }
            char ch = lines[r][c];
            if (ch == '.') continue;
            bool u = ch == '|' || ch == 'L' || ch == 'J';
            bool dn = ch == '|' || ch == 'F' || ch == '7';
            bool l = ch == '-' || ch == '7' || ch == 'J';
            bool rt = ch == '-' || ch == 'F' || ch == 'L';
            bool[] want = { u, dn, l, rt };
            for (int d = 0; d < 4; d++)
            {
                int e = Edge(r, c, d);
                if (e >= 0 && s[e] == 0) s[e] = (byte)(want[d] ? 1 : 2);
            }
        }
        for (int i = 0; i < N; i++) stk.Push(i);
        Drain(s);
        stk.Clear();
        trail.Clear();
        long p1 = Cost(s);
        var start = (byte[])s.Clone();
        for (int i = 0; i < N; i++) stk.Push(i);
        long p2 = Solve(start) ? Cost(start) : -1;
        Console.WriteLine(p1);
        Console.WriteLine(p2);
    }

    static void Main()
    {
        Run();
    }
}

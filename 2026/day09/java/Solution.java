import java.util.*;
import java.io.*;

public class Solution {
    static int R, C, N;
    static boolean[] wall;
    static final int[] SD = {5, 10, 6, 12, 3, 9};
    static final int[] COST = {2, 3, 5, 7, 11, 13};
    static final int[] DR = {-1, 0, 1, 0}, DC = {0, 1, 0, -1};
    static int total;

    static int pos(int dom) {
        int m = 0;
        for (int s = 0; s < 6; s++) if ((dom >> s & 1) != 0) m |= SD[s];
        return m;
    }

    static int must(int dom) {
        int m = 15;
        for (int s = 0; s < 6; s++) if ((dom >> s & 1) != 0) m &= SD[s];
        return m;
    }

    static boolean propagate(int[] dom, boolean all, int start) {
        int[] q = new int[N * 8 + 16];
        boolean[] inq = new boolean[N];
        int head = 0, tail = 0, cap = q.length;
        int cnt = 0;
        if (all) {
            for (int i = 0; i < N; i++) if (!wall[i]) { q[tail++] = i; inq[i] = true; cnt++; }
        } else {
            q[tail++] = start; inq[start] = true; cnt++;
        }
        while (cnt > 0) {
            int i = q[head]; head = (head + 1) % cap; cnt--;
            inq[i] = false;
            int r = i / C, c = i % C;
            int nd = dom[i];
            for (int d = 0; d < 4; d++) {
                int nr = r + DR[d], nc = c + DC[d];
                boolean nPos, nMust;
                int opp = 1 << ((d + 2) % 4);
                if (nr < 0 || nc < 0 || nr >= R || nc >= C || wall[nr * C + nc]) {
                    nPos = false; nMust = false;
                } else {
                    int dm = dom[nr * C + nc];
                    nPos = (pos(dm) & opp) != 0;
                    nMust = (must(dm) & opp) != 0;
                }
                int bit = 1 << d;
                for (int s = 0; s < 6; s++) {
                    if ((nd >> s & 1) == 0) continue;
                    boolean has = (SD[s] & bit) != 0;
                    if ((!nPos && has) || (nMust && !has)) nd &= ~(1 << s);
                }
            }
            if (nd == 0) return false;
            if (nd != dom[i]) {
                dom[i] = nd;
                int[] cells = new int[5];
                cells[0] = i;
                for (int d = 0; d < 4; d++) {
                    int nr = r + DR[d], nc = c + DC[d];
                    cells[d + 1] = (nr < 0 || nc < 0 || nr >= R || nc >= C || wall[nr * C + nc]) ? -1 : nr * C + nc;
                }
                for (int x : cells) {
                    if (x >= 0 && !inq[x]) {
                        inq[x] = true;
                        q[tail] = x; tail = (tail + 1) % cap; cnt++;
                    }
                }
            }
        }
        return true;
    }

    static int[] uf, sz;

    static int find(int x) {
        while (uf[x] != x) { uf[x] = uf[uf[x]]; x = uf[x]; }
        return x;
    }

    static boolean cycleOk(int[] dom) {
        for (int i = 0; i < N; i++) { uf[i] = i; sz[i] = 1; }
        for (int i = 0; i < N; i++) {
            if (wall[i] || Integer.bitCount(dom[i]) != 1) continue;
            int sd = pos(dom[i]);
            int r = i / C, c = i % C;
            for (int d = 1; d <= 2; d++) {
                if ((sd & (1 << d)) == 0) continue;
                int j = (r + DR[d]) * C + c + DC[d];
                if (Integer.bitCount(dom[j]) != 1) continue;
                int a = find(i), b = find(j);
                if (a == b) {
                    if (sz[a] < total) return false;
                } else {
                    uf[a] = b; sz[b] += sz[a];
                }
            }
        }
        return true;
    }

    static int[] solve(int[] dom, int from) {
        int pick = -1;
        for (int i = from; i < N; i++) {
            if (!wall[i] && Integer.bitCount(dom[i]) > 1) { pick = i; break; }
        }
        if (pick < 0) return dom;
        for (int s = 0; s < 6; s++) {
            if ((dom[pick] >> s & 1) == 0) continue;
            int[] nd = dom.clone();
            nd[pick] = 1 << s;
            if (!propagate(nd, false, pick)) continue;
            if (!cycleOk(nd)) continue;
            int[] res = solve(nd, pick);
            if (res != null) return res;
        }
        return null;
    }

    static long score(int[] dom) {
        long sum = 0;
        for (int i = 0; i < N; i++) {
            if (wall[i] || Integer.bitCount(dom[i]) != 1) continue;
            int s = Integer.numberOfTrailingZeros(dom[i]);
            int r = i / C, c = i % C;
            sum += (long) COST[s] * (1 + r + 1000L * c);
        }
        return sum;
    }

    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        List<String> lines = new ArrayList<>();
        String l;
        while ((l = br.readLine()) != null) {
            l = l.trim();
            if (!l.isEmpty()) lines.add(l);
        }
        R = lines.size();
        C = lines.get(0).length();
        N = R * C;
        wall = new boolean[N];
        int[] dom = new int[N];
        String shapes = "|-F7LJ";
        total = 0;
        for (int r = 0; r < R; r++)
            for (int c = 0; c < C; c++) {
                char ch = lines.get(r).charAt(c);
                int i = r * C + c;
                if (ch == '#') { wall[i] = true; dom[i] = 0; }
                else {
                    total++;
                    int k = shapes.indexOf(ch);
                    dom[i] = k >= 0 ? 1 << k : 63;
                }
            }
        uf = new int[N];
        sz = new int[N];
        propagate(dom, true, 0);
        long p1 = score(dom);
        int[] res = solve(dom, 0);
        long p2 = res != null ? score(res) : -1;
        System.out.println(p1);
        System.out.println(p2);
    }
}

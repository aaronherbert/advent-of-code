import java.util.*;
import java.io.*;

public class Solution {
    static Map<Integer, Set<Integer>> adj = new HashMap<>();

    static Map<Integer, Integer> bfs(int s) {
        Map<Integer, Integer> d = new HashMap<>();
        ArrayDeque<Integer> q = new ArrayDeque<>();
        d.put(s, 0);
        q.add(s);
        while (!q.isEmpty()) {
            int u = q.poll();
            for (int v : adj.get(u)) {
                if (!d.containsKey(v)) {
                    d.put(v, d.get(u) + 1);
                    q.add(v);
                }
            }
        }
        return d;
    }

    static long[] tf(int k, long r, long c) {
        long a = r, b = c;
        if ((k & 1) != 0) { long t = a; a = b; b = t; }
        if ((k & 2) != 0) a = -a;
        if ((k & 4) != 0) b = -b;
        return new long[]{a, b};
    }

    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        String line;
        while ((line = br.readLine()) != null) {
            line = line.trim();
            if (line.isEmpty()) continue;
            int i = line.indexOf('-');
            int a = Integer.parseInt(line.substring(0, i).trim());
            adj.computeIfAbsent(a, x -> new HashSet<>());
            for (String p : line.substring(i + 1).split(",")) {
                p = p.trim();
                if (p.isEmpty()) continue;
                int b = Integer.parseInt(p);
                adj.computeIfAbsent(b, x -> new HashSet<>());
                adj.get(a).add(b);
                adj.get(b).add(a);
            }
        }
        int M = adj.size();
        int N = (int) Math.round(Math.sqrt(M));
        int A = -1;
        for (int id : adj.keySet()) {
            if (adj.get(id).size() == 2 && (A == -1 || id < A)) A = id;
        }
        Map<Integer, Integer> dA = bfs(A);
        int B = -1;
        for (int id : adj.keySet()) {
            if (adj.get(id).size() == 2 && dA.get(id) == N - 1 && (B == -1 || id < B)) B = id;
        }
        Map<Integer, Integer> dB = bfs(B);
        Map<Integer, long[]> pos = new HashMap<>();
        for (int id : adj.keySet()) {
            int da = dA.get(id), db = dB.get(id);
            long r = (da + db - (N - 1)) / 2;
            long c = (da - db + N - 1) / 2;
            pos.put(id, new long[]{r, c});
        }
        // part 1
        int mid = (N - 1) / 2;
        int ans1 = -1;
        for (var e : pos.entrySet()) {
            if (e.getValue()[0] == mid && e.getValue()[1] == mid) ans1 = e.getKey();
        }
        System.out.println(ans1);

        long[][] T = {{47, 30}, {29, 59}, {56, 35}};
        String res = "-";
        for (int k = 0; k < 8; k++) {
            long[] p1 = tf(k, pos.get(1)[0], pos.get(1)[1]);
            long[] p2 = tf(k, pos.get(2)[0], pos.get(2)[1]);
            long[] p3 = tf(k, pos.get(3)[0], pos.get(3)[1]);
            long[] d12 = {p2[0] - p1[0], p2[1] - p1[1]};
            long[] d13 = {p3[0] - p1[0], p3[1] - p1[1]};
            long[] T12 = {T[1][0] - T[0][0], T[1][1] - T[0][1]};
            long[] T13 = {T[2][0] - T[0][0], T[2][1] - T[0][1]};
            long s = 0;
            for (int j = 0; j < 2; j++) {
                if (d12[j] != 0) {
                    if (T12[j] % d12[j] != 0) { s = 0; break; }
                    s = T12[j] / d12[j];
                    break;
                }
            }
            if (s <= 0) continue;
            if (T12[0] != s * d12[0] || T12[1] != s * d12[1]) continue;
            if (T13[0] != s * d13[0] || T13[1] != s * d13[1]) continue;
            long tx = T[0][0] - s * p1[0], ty = T[0][1] - s * p1[1];
            long[] q = tf(k, pos.get(2026)[0], pos.get(2026)[1]);
            res = (s * q[0] + tx) + "," + (s * q[1] + ty);
            break;
        }
        System.out.println(res);
    }
}

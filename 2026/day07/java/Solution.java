import java.io.*;
import java.util.*;

public class Solution {
    static final long S = 1L << 32;
    static int[] comp;
    static long[][] pos;
    static Map<String, Integer> ids = new HashMap<>();

    static int id(String n) {
        Integer i = ids.get(n);
        if (i == null) {
            i = ids.size() + 1;
            ids.put(n, i);
        }
        return i;
    }

    // val(b) = val(a) + d
    static boolean merge(int a, int b, long dx, long dy) {
        int ca = comp[a], cb = comp[b];
        if (ca == cb) return false;
        long sx = pos[a][0] + dx - pos[b][0];
        long sy = pos[a][1] + dy - pos[b][1];
        for (int i = 0; i < comp.length; i++) {
            if (comp[i] == cb) {
                comp[i] = ca;
                pos[i][0] += sx;
                pos[i][1] += sy;
            }
        }
        return true;
    }

    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        List<String[]> rules = new ArrayList<>();
        String line;
        while ((line = br.readLine()) != null) {
            line = line.trim();
            if (line.isEmpty()) continue;
            rules.add(line.split("\\s+"));
        }
        for (String[] t : rules) {
            id(t[0]);
            if (t[2].equals("between")) {
                id(t[3]);
                id(t[5]);
            } else if (!t[2].equals("at")) {
                id(t[4]);
            }
        }
        int n = ids.size() + 1;
        comp = new int[n];
        pos = new long[n][2];
        for (int i = 0; i < n; i++) comp[i] = i;
        List<int[]> betw = new ArrayList<>();
        for (String[] t : rules) {
            if (t[2].equals("at")) {
                String[] c = t[3].split(",");
                merge(0, id(t[0]), Long.parseLong(c[0]) * S, Long.parseLong(c[1]) * S);
            } else if (t[2].equals("between")) {
                betw.add(new int[]{id(t[0]), id(t[3]), id(t[5])});
            } else {
                String[] c = t[2].split(",");
                merge(id(t[4]), id(t[0]), Long.parseLong(c[0].replace("+", "")) * S,
                        Long.parseLong(c[1].replace("+", "")) * S);
            }
        }
        boolean changed = true;
        while (changed) {
            changed = false;
            for (int[] b : betw) {
                int z = b[0], x = b[1], y = b[2];
                boolean zx = comp[z] == comp[x], zy = comp[z] == comp[y], xy = comp[x] == comp[y];
                if (zx && zy) continue;
                if (xy) {
                    changed |= merge(x, z, (pos[y][0] - pos[x][0]) / 2, (pos[y][1] - pos[x][1]) / 2);
                } else if (zx) {
                    changed |= merge(x, y, 2 * (pos[z][0] - pos[x][0]), 2 * (pos[z][1] - pos[x][1]));
                } else if (zy) {
                    changed |= merge(y, x, 2 * (pos[z][0] - pos[y][0]), 2 * (pos[z][1] - pos[y][1]));
                }
            }
        }
        System.out.println(res("SHOVEL"));
        String x = res("X");
        if (x.equals("?")) {
            List<Long> xs = new ArrayList<>(), ys = new ArrayList<>();
            for (int i = 1; i < n; i++) {
                if (comp[i] != comp[0]) continue;
                xs.add(Math.floorDiv(pos[i][0] - pos[0][0] + S / 2, S));
                ys.add(Math.floorDiv(pos[i][1] - pos[0][1] + S / 2, S));
            }
            Collections.sort(xs);
            Collections.sort(ys);
            int m = xs.size();
            if (m == 0) x = "?";
            else x = xs.get(m / 2) + "," + ys.get(m / 2);
        }
        System.out.println(x);
    }

    static String res(String name) {
        Integer v = ids.get(name);
        if (v == null || comp[v] != comp[0]) return "?";
        long x = pos[v][0] - pos[0][0];
        long y = pos[v][1] - pos[0][1];
        return Math.floorDiv(x + S / 2, S) + "," + Math.floorDiv(y + S / 2, S);
    }
}

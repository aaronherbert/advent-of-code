import java.io.*;
import java.util.*;

public class Solution {
    static String seed;
    static long n;

    static char get(long p) {
        while (p > n) {
            long m = p - n;
            long k = (long) Math.ceil((Math.sqrt(8.0 * m + 1) - 1) / 2);
            if (k < 1) k = 1;
            while (k > 1 && (k - 1) * k / 2 >= m) k--;
            while (k * (k + 1) / 2 < m) k++;
            long prev = n + (k - 1) * k / 2;
            long j = p - prev;
            p = 2 * k - j;
        }
        return seed.charAt((int) (p - 1));
    }

    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        List<String> vals = new ArrayList<>();
        String line;
        while ((line = br.readLine()) != null) {
            line = line.trim();
            if (line.isEmpty()) continue;
            int c = line.indexOf(':');
            vals.add(c >= 0 ? line.substring(c + 1).trim() : line);
        }
        seed = vals.get(0);
        n = seed.length();
        long start = Long.parseLong(vals.get(1));
        int len = Integer.parseInt(vals.get(2));
        StringBuilder a = new StringBuilder();
        StringBuilder b = new StringBuilder();
        for (int i = 0; i < len; i++) {
            a.append(get(start + i));
            b.append(get(start + 100000000000000L + i));
        }
        System.out.println(a);
        System.out.println(b);
    }
}

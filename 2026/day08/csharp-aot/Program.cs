using System.Text;

var lines = Console.In.ReadToEnd().Split('\n', StringSplitOptions.RemoveEmptyEntries);
var vals = new List<string>();
foreach (var l in lines)
{
    var t = l.Trim();
    if (t.Length == 0) continue;
    int c = t.IndexOf(':');
    vals.Add(c >= 0 ? t.Substring(c + 1).Trim() : t);
}
string seed = vals[0];
long start = long.Parse(vals[1]);
int len = int.Parse(vals[2]);
long n = seed.Length;

char Get(long p)
{
    while (p >= n)
    {
        long lo = 1, hi = 400000000;
        while (lo < hi)
        {
            long m = (lo + hi) / 2;
            if (n + m * (m + 1) / 2 > p) hi = m; else lo = m + 1;
        }
        long k = lo;
        long prev = n + k * (k - 1) / 2;
        long j = p - prev;
        p = 2 * k - 2 - j;
    }
    return seed[(int)p];
}

string Solve(long s)
{
    var sb = new StringBuilder();
    for (int i = 0; i < len; i++) sb.Append(Get(s - 1 + i));
    return sb.ToString();
}

Console.WriteLine(Solve(start));
Console.WriteLine(Solve(start + 100000000000000L));

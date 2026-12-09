using System.Text;

var lines = Console.In.ReadToEnd().Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
var vals = new List<string>();
foreach (var l in lines)
{
    int c = l.IndexOf(':');
    vals.Add(c >= 0 ? l.Substring(c + 1).Trim() : l.Trim());
}
string seed = vals[0];
long start = long.Parse(vals[1]);
long len = long.Parse(vals[2]);
long s = seed.Length;

char CharAt(long p)
{
    while (p > s)
    {
        long lo = 1, hi = 400000000L;
        while (lo < hi)
        {
            long mid = (lo + hi) / 2;
            if (s + mid * (mid + 1) / 2 >= p) hi = mid; else lo = mid + 1;
        }
        long k = lo;
        long prev = s + (k - 1) * k / 2;
        long j = p - prev;
        p = 2 * k - j;
    }
    return seed[(int)(p - 1)];
}

string Solve(long st)
{
    var sb = new StringBuilder();
    for (long i = 0; i < len; i++) sb.Append(CharAt(st + i));
    return sb.ToString();
}

Console.WriteLine(Solve(start));
Console.WriteLine(Solve(start + 100000000000000L));

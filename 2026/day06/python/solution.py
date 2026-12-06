import sys
from collections import deque


def main():
    adj = {}
    for line in sys.stdin.read().split():
        a, rest = line.split('-', 1)
        a = int(a)
        for b in rest.split(','):
            b = int(b)
            adj.setdefault(a, set()).add(b)
            adj.setdefault(b, set()).add(a)

    def bfs(s):
        d = {s: 0}
        q = deque([s])
        while q:
            u = q.popleft()
            for v in adj[u]:
                if v not in d:
                    d[v] = d[u] + 1
                    q.append(v)
        return d

    corners = sorted(n for n in adj if len(adj[n]) == 2)
    A = corners[0]
    dA = bfs(A)
    m = max(dA.values())
    L = m // 2  # N-1
    B = next(c for c in corners if dA[c] == L)
    dB = bfs(B)
    pos = {}
    for n in adj:
        x = (dA[n] - dB[n] + L) // 2
        y = (dA[n] + dB[n] - L) // 2
        pos[n] = (x, y)
    mid = L // 2
    center = next(n for n, p in pos.items() if p == (mid, mid))

    targets = {1: (47, 30), 2: (29, 59), 3: (56, 35)}
    result = None
    for swap in (0, 1):
        for sx in (1, -1):
            for sy in (1, -1):
                def tr(p):
                    x, y = p
                    if swap:
                        x, y = y, x
                    return (sx * x, sy * y)
                t1 = tr(pos[1])
                off = (targets[1][0] - t1[0], targets[1][1] - t1[1])

                def full(n):
                    t = tr(pos[n])
                    return (t[0] + off[0], t[1] + off[1])
                if full(2) == targets[2] and full(3) == targets[3]:
                    result = full(2026)
                    break
            if result:
                break
        if result:
            break
    print(center)
    print("%d,%d" % result)


main()

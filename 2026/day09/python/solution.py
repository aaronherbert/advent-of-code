import sys

def main():
    lines = sys.stdin.read().split()
    H = len(lines)
    W0 = len(lines[0])
    W = W0 + 2
    R = H + 2
    T = W * R
    g = ['#'] * T
    for r in range(H):
        for c in range(W0):
            g[(r + 1) * W + c + 1] = lines[r][c]
    # dirs: 0 up,1 down,2 left,3 right
    def edges(i):
        return (2 * (i - W) + 1, 2 * i + 1, 2 * (i - 1), 2 * i)
    shp = {'|': (0, 1), '-': (2, 3), 'F': (1, 3), '7': (1, 2), 'L': (0, 3), 'J': (0, 2)}
    cost = {'|': 2, '-': 3, 'F': 5, '7': 7, 'L': 11, 'J': 13}
    state = [-1] * (2 * T)
    ok = True
    def setv(st, e, v, q):
        if e < 0 or e >= 2 * T:
            return True
        if st[e] == -1:
            st[e] = v
            a = e >> 1
            b = a + 1 if e & 1 == 0 else a + W
            q.append(a)
            if b < T:
                q.append(b)
            return True
        return st[e] == v
    q = []
    N = 0
    for i in range(T):
        ch = g[i]
        if ch == '#':
            for e in edges(i):
                setv(state, e, 0, q)
        else:
            N += 1
            if ch in shp:
                es = edges(i)
                for d in range(4):
                    setv(state, es[d], 1 if d in shp[ch] else 0, q)
    nb = [None] * T
    for i in range(T):
        if g[i] != '#':
            nb[i] = edges(i)

    def propagate(st, q):
        while q:
            i = q.pop()
            es = nb[i]
            if es is None:
                continue
            on = 0
            unk = []
            for e in es:
                s = st[e]
                if s == 1:
                    on += 1
                elif s == -1:
                    unk.append(e)
            if on > 2 or on + len(unk) < 2:
                return False
            if unk:
                if on == 2:
                    for e in unk:
                        setv(st, e, 0, q)
                elif on + len(unk) == 2:
                    for e in unk:
                        setv(st, e, 1, q)
        return True

    def score(st):
        tot = 0
        for r in range(H):
            for c in range(W0):
                i = (r + 1) * W + c + 1
                if g[i] == '#':
                    continue
                es = nb[i]
                on = tuple(d for d in range(4) if st[es[d]] == 1)
                if len(on) == 2:
                    for ch, p in shp.items():
                        if p == on:
                            tot += cost[ch] * (1 + r + 1000 * c)
                            break
        return tot

    propagate(state, q)
    p1 = score(state)

    cand = [e for e in range(2 * T)
            if g[e >> 1] != '#' and g[(e >> 1) + (1 if e & 1 == 0 else W) if (e >> 1) + (1 if e & 1 == 0 else W) < T else 0] != '#'
            and (e >> 1) + (1 if e & 1 == 0 else W) < T]

    def cyc(st):
        # returns False on contradiction; loops to fixpoint
        while True:
            par = list(range(T))
            sz = [1] * T
            def find(x):
                while par[x] != x:
                    par[x] = par[par[x]]
                    x = par[x]
                return x
            for e in cand:
                if st[e] == 1:
                    a = e >> 1
                    b = a + 1 if e & 1 == 0 else a + W
                    ra, rb = find(a), find(b)
                    if ra == rb:
                        if sz[ra] != N:
                            return False
                    else:
                        if sz[ra] < sz[rb]:
                            ra, rb = rb, ra
                        par[rb] = ra
                        sz[ra] += sz[rb]
            q = []
            for e in cand:
                if st[e] == -1:
                    a = e >> 1
                    b = a + 1 if e & 1 == 0 else a + W
                    ra, rb = find(a), find(b)
                    if ra == rb and sz[ra] < N:
                        setv(st, e, 0, q)
            if not q:
                return True
            if not propagate(st, q):
                return False

    def dfs(st):
        if not cyc(st):
            return None
        pick = -1
        for e in cand:
            if st[e] == -1:
                pick = e
                break
        if pick < 0:
            return st
        for v in (1, 0):
            s2 = st[:]
            q = []
            setv(s2, pick, v, q)
            if propagate(s2, q):
                r = dfs(s2)
                if r is not None:
                    return r
        return None

    sys.setrecursionlimit(1000000)
    res = dfs(state[:])
    p2 = score(res) if res is not None else 0
    print(p1)
    print(p2)

main()

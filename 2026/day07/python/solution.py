import sys, re
from fractions import Fraction

NUM = r'([+-]?\d+)'


def main():
    text = sys.stdin.read()
    eqs = []
    for ln in text.split('\n'):
        ln = ln.strip()
        m = re.search(r'([A-Z]+) is at ' + NUM + r'\s*,\s*' + NUM + r'\s*$', ln)
        if m:
            eqs.append(({m[1]: Fraction(1)}, Fraction(int(m[2])), Fraction(int(m[3]))))
            continue
        m = re.search(r'([A-Z]+) is ' + NUM + r'\s*,\s*' + NUM + r' from ([A-Z]+)\s*$', ln)
        if m:
            d = {}
            d[m[1]] = d.get(m[1], 0) + Fraction(1)
            d[m[4]] = d.get(m[4], 0) - Fraction(1)
            eqs.append((d, Fraction(int(m[2])), Fraction(int(m[3]))))
            continue
        m = re.search(r'([A-Z]+) is between ([A-Z]+) and ([A-Z]+)\s*$', ln)
        if m:
            d = {}
            d[m[1]] = d.get(m[1], 0) + Fraction(2)
            d[m[2]] = d.get(m[2], 0) - Fraction(1)
            d[m[3]] = d.get(m[3], 0) - Fraction(1)
            eqs.append((d, Fraction(0), Fraction(0)))

    pivots = {}  # var -> [row dict, rx, ry]; fully reduced (RREF)

    def sub(d, rx, ry, pd, px, py, c):
        for k, v in pd.items():
            nv = d.get(k, 0) - c * v
            if nv == 0:
                d.pop(k, None)
            else:
                d[k] = nv
        return rx - c * px, ry - c * py

    for d, rx, ry in eqs:
        d = {k: v for k, v in d.items() if v != 0}
        for k in list(d.keys()):
            if k in d and k in pivots:
                pd, px, py = pivots[k]
                rx, ry = sub(d, rx, ry, pd, px, py, d[k])
        if not d:
            continue
        p = next(iter(d))
        c = d[p]
        d = {k: v / c for k, v in d.items()}
        rx /= c
        ry /= c
        for q, row in pivots.items():
            rd = row[0]
            if p in rd:
                row[1], row[2] = sub(rd, row[1], row[2], d, rx, ry, rd[p])
        pivots[p] = [d, rx, ry]

    pos = {}
    for p, (d, rx, ry) in pivots.items():
        if len(d) == 1 and p in d:
            pos[p] = (rx, ry)

    def fmt(v):
        return str(v.numerator) if v.denominator == 1 else str(float(v))

    for name in ("SHOVEL", "X"):
        if name in pos:
            print(fmt(pos[name][0]) + "," + fmt(pos[name][1]))
        else:
            print("-")


main()

import { readFileSync } from 'node:fs';

const lines = readFileSync(0, 'utf8').split('\n').map((l) => l.trim()).filter((l) => l.length > 0);

type Row = { c: Map<string, number>; k: number };

// one solver per dimension, sparse reduced row echelon form
class Solver {
  piv = new Map<string, Row>();
  sub(e: Row, p: Row, pv: string): void {
    const a = e.c.get(pv);
    if (a === undefined) return;
    for (const [v, x] of p.c) {
      const nv = (e.c.get(v) ?? 0) - a * x;
      if (Math.abs(nv) < 1e-12) e.c.delete(v);
      else e.c.set(v, nv);
    }
    e.k -= a * p.k;
  }
  add(coefs: [string, number][], k: number): void {
    const e: Row = { c: new Map(), k };
    for (const [v, x] of coefs) {
      const nv = (e.c.get(v) ?? 0) + x;
      if (nv === 0) e.c.delete(v);
      else e.c.set(v, nv);
    }
    for (const v of [...e.c.keys()]) {
      const p = this.piv.get(v);
      if (p) this.sub(e, p, v);
    }
    if (e.c.size === 0) return;
    // choose pivot var
    const pv = e.c.keys().next().value as string;
    const d = e.c.get(pv)!;
    for (const [v, x] of e.c) e.c.set(v, x / d);
    e.k /= d;
    for (const [, row] of this.piv) {
      if (row.c.has(pv)) this.sub(row, e, pv);
    }
    this.piv.set(pv, e);
  }
  get(v: string): number | undefined {
    const r = this.piv.get(v);
    if (r && r.c.size === 1) return r.k;
    return undefined;
  }
}

const sx = new Solver();
const sy = new Solver();
const N = '([A-Z]+)';
const S = '([+-]?\\d+)';
for (const l of lines) {
  let m = l.match(new RegExp(`^${N} is at ${S},\\s*${S}$`));
  if (m) {
    sx.add([[m[1], 1]], Number(m[2]));
    sy.add([[m[1], 1]], Number(m[3]));
    continue;
  }
  m = l.match(new RegExp(`^${N} is ${S},\\s*${S} from ${N}$`));
  if (m) {
    sx.add([[m[1], 1], [m[4], -1]], Number(m[2]));
    sy.add([[m[1], 1], [m[4], -1]], Number(m[3]));
    continue;
  }
  m = l.match(new RegExp(`^${N} is between ${N} and ${N}$`));
  if (m) {
    for (const s of [sx, sy]) s.add([[m[1], 2], [m[2], -1], [m[3], -1]], 0);
  }
}

const fmt = (n: string): string => {
  const x = sx.get(n);
  const y = sy.get(n);
  return x !== undefined && y !== undefined ? `${x},${y}` : '-';
};
console.log(fmt('SHOVEL'));
console.log(fmt('X'));

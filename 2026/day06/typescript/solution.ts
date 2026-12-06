import { readFileSync } from 'node:fs';

const lines = readFileSync(0, 'utf8').split('\n').map(s => s.trim()).filter(s => s.length);
const adj = new Map<number, Set<number>>();
function add(a: number, b: number) {
  if (!adj.has(a)) adj.set(a, new Set());
  if (!adj.has(b)) adj.set(b, new Set());
  adj.get(a)!.add(b);
  adj.get(b)!.add(a);
}
for (const l of lines) {
  const [h, r] = l.split('-');
  const a = parseInt(h);
  for (const t of r.split(',')) add(a, parseInt(t));
}
const N = adj.size;
const n = Math.round(Math.sqrt(N));
function bfs(s: number): Map<number, number> {
  const d = new Map<number, number>();
  d.set(s, 0);
  const q = [s];
  for (let i = 0; i < q.length; i++) {
    const u = q[i];
    for (const v of adj.get(u)!) {
      if (!d.has(v)) {
        d.set(v, d.get(u)! + 1);
        q.push(v);
      }
    }
  }
  return d;
}
const corners: number[] = [];
for (const [k, s] of adj) if (s.size === 2) corners.push(k);
const c0 = corners[0];
const d0 = bfs(c0);
const adjC = corners.filter(c => c !== c0 && d0.get(c) === n - 1);
const c1 = adjC[0], c2 = adjC[1];
const d1 = bfs(c1), d2 = bfs(c2);
const loc = new Map<number, [number, number]>();
for (const k of adj.keys()) {
  const x = (d0.get(k)! - d1.get(k)! + n - 1) / 2;
  const y = (d0.get(k)! - d2.get(k)! + n - 1) / 2;
  loc.set(k, [x, y]);
}
const m = (n - 1) / 2;
let p1 = -1;
for (const [k, [x, y]] of loc) if (x === m && y === m) p1 = k;

const targets: [number, [number, number]][] = [[1, [47, 30]], [2, [29, 59]], [3, [56, 35]]];
function tf(p: [number, number], sw: boolean, sx: number, sy: number): [number, number] {
  let [x, y] = p;
  if (sw) [x, y] = [y, x];
  return [x * sx, y * sy];
}
let p2 = "";
outer:
for (const sw of [false, true]) for (const sx of [1, -1]) for (const sy of [1, -1]) {
  const a = tf(loc.get(1)!, sw, sx, sy);
  const tx = targets[0][1][0] - a[0], ty = targets[0][1][1] - a[1];
  let ok = true;
  for (const [id, t] of targets) {
    const b = tf(loc.get(id)!, sw, sx, sy);
    if (b[0] + tx !== t[0] || b[1] + ty !== t[1]) { ok = false; break; }
  }
  if (ok) {
    const r = tf(loc.get(2026)!, sw, sx, sy);
    p2 = `${r[0] + tx},${r[1] + ty}`;
    break outer;
  }
}
console.log(String(p1));
console.log(p2);

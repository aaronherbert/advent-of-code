const lines = require('fs').readFileSync(0, 'utf8').split('\n').map(s => s.trim()).filter(s => s);
const adj = new Map();
function add(a, b) {
  if (!adj.has(a)) adj.set(a, new Set());
  if (!adj.has(b)) adj.set(b, new Set());
  adj.get(a).add(b);
  adj.get(b).add(a);
}
for (const l of lines) {
  const [l1, r] = l.split('-');
  const a = parseInt(l1);
  for (const t of r.split(',')) add(a, parseInt(t));
}
const n = adj.size;
const N = Math.round(Math.sqrt(n));
function bfs(s) {
  const d = new Map();
  d.set(s, 0);
  let q = [s];
  for (let i = 0; i < q.length; i++) {
    const u = q[i];
    for (const v of adj.get(u)) {
      if (!d.has(v)) {
        d.set(v, d.get(u) + 1);
        q.push(v);
      }
    }
  }
  return d;
}
const corners = [];
for (const [k, v] of adj) if (v.size === 2) corners.push(k);
const A = corners[0];
const dA = bfs(A);
const B = corners.find(c => dA.get(c) === N - 1);
const dB = bfs(B);
const pos = new Map();
for (const k of adj.keys()) {
  const a = dA.get(k), b = dB.get(k);
  pos.set(k, [(a - b + N - 1) / 2, (a + b - (N - 1)) / 2]);
}
const mid = (N - 1) / 2;
let p1 = null;
for (const [k, p] of pos) if (p[0] === mid && p[1] === mid) p1 = k;

const targets = { 1: [47, 30], 2: [29, 59], 3: [56, 35] };
const mats = [[1,0,0,1],[-1,0,0,1],[1,0,0,-1],[-1,0,0,-1],[0,1,1,0],[0,-1,1,0],[0,1,-1,0],[0,-1,-1,0]];
let p2 = '?';
for (const [a, b, c, d] of mats) {
  const ap = (id) => { const p = pos.get(id); return [a * p[0] + b * p[1], c * p[0] + d * p[1]]; };
  const q1 = ap(1);
  const t = [targets[1][0] - q1[0], targets[1][1] - q1[1]];
  let ok = true;
  for (const id of [2, 3]) {
    const q = ap(id);
    if (q[0] + t[0] !== targets[id][0] || q[1] + t[1] !== targets[id][1]) ok = false;
  }
  if (ok) {
    const q = ap(2026);
    p2 = (q[0] + t[0]) + ',' + (q[1] + t[1]);
    break;
  }
}
console.log(String(p1));
console.log(p2);

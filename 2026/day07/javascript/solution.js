const lines = require('fs').readFileSync(0, 'utf8').split('\n').map(s => s.trim()).filter(s => s.length);
const pos = new Map();
const eqs = []; // {c: [[name, coef]...], r: [rx, ry]}  sum coef*var = r
for (const l of lines) {
  let m;
  if ((m = l.match(/^(\w+) is at ([+-]?\d+),([+-]?\d+)$/))) {
    pos.set(m[1], [Number(m[2]), Number(m[3])]);
  } else if ((m = l.match(/^(\w+) is ([+-]?\d+),([+-]?\d+) from (\w+)$/))) {
    eqs.push({ c: [[m[1], 1], [m[4], -1]], r: [Number(m[2]), Number(m[3])] });
  } else if ((m = l.match(/^(\w+) is between (\w+) and (\w+)$/))) {
    eqs.push({ c: [[m[1], 2], [m[2], -1], [m[3], -1]], r: [0, 0] });
  }
}
// merge duplicate vars within an equation
for (const e of eqs) {
  const mp = new Map();
  for (const [n, k] of e.c) mp.set(n, (mp.get(n) || 0) + k);
  e.c = [...mp].filter(([, k]) => k !== 0);
}
// propagate
let changed = true;
while (changed) {
  changed = false;
  for (const e of eqs) {
    const unk = e.c.filter(([n]) => !pos.has(n));
    if (unk.length === 1) {
      const [n, k] = unk[0];
      let rx = e.r[0], ry = e.r[1];
      for (const [q, kk] of e.c) if (q !== n) { const p = pos.get(q); rx -= kk * p[0]; ry -= kk * p[1]; }
      pos.set(n, [rx / k, ry / k]);
      changed = true;
    }
  }
}
// linear solve for the remaining
const idx = new Map();
const rows = [];
for (const e of eqs) {
  const unk = e.c.filter(([n]) => !pos.has(n));
  if (unk.length < 2) continue;
  let rx = e.r[0], ry = e.r[1];
  for (const [q, kk] of e.c) if (pos.has(q)) { const p = pos.get(q); rx -= kk * p[0]; ry -= kk * p[1]; }
  for (const [n] of unk) if (!idx.has(n)) idx.set(n, idx.size);
  rows.push({ c: unk.map(([n, k]) => [idx.get(n), k]), r: [rx, ry] });
}
if (rows.length) {
  const nv = idx.size;
  const names = [...idx.keys()];
  const M = rows.map(r => {
    const a = new Array(nv + 2).fill(0);
    for (const [i, k] of r.c) a[i] += k;
    a[nv] = r.r[0]; a[nv + 1] = r.r[1];
    return a;
  });
  const pivCol = [];
  let pr = 0;
  for (let c = 0; c < nv && pr < M.length; c++) {
    let best = pr;
    for (let i = pr + 1; i < M.length; i++) if (Math.abs(M[i][c]) > Math.abs(M[best][c])) best = i;
    if (Math.abs(M[best][c]) < 1e-9) continue;
    [M[pr], M[best]] = [M[best], M[pr]];
    const pv = M[pr][c];
    for (let j = 0; j < nv + 2; j++) M[pr][j] /= pv;
    for (let i = 0; i < M.length; i++) {
      if (i === pr) continue;
      const f = M[i][c];
      if (Math.abs(f) < 1e-12) continue;
      for (let j = 0; j < nv + 2; j++) M[i][j] -= f * M[pr][j];
    }
    pivCol.push(c);
    pr++;
  }
  for (let i = 0; i < pivCol.length; i++) {
    const c = pivCol[i];
    let ok = true;
    for (let j = 0; j < nv; j++) if (j !== c && Math.abs(M[i][j]) > 1e-9) { ok = false; break; }
    if (ok) pos.set(names[c], [M[i][nv], M[i][nv + 1]]);
  }
}
const fmt = v => String(Math.abs(v - Math.round(v)) < 1e-6 ? Math.round(v) : v);
const f = n => pos.has(n) ? pos.get(n).map(fmt).join(',') : '-';
console.log(f('SHOVEL'));
console.log(f('X'));

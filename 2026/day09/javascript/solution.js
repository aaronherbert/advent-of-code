const fs = require('fs');
const lines = fs.readFileSync(0, 'utf8').split('\n').map(s => s.replace(/\r$/, '')).filter(s => s.length);
const H = lines.length, W = lines[0].length, N = H * W;
const g = lines.join('');
let M = 0;
for (let i = 0; i < N; i++) if (g[i] !== '#') M++;
const st = new Int8Array(2 * N).fill(-1);
const other = new Int32Array(N), size = new Int32Array(N);
for (let i = 0; i < N; i++) { other[i] = i; size[i] = 1; }
const trail = [];
const rec = [];
let queue = [];
function ends(e) { const i = e >> 1; return [i, (e & 1) ? i + W : i + 1]; }
function set(e, v) {
  if (st[e] === v) return true;
  if (st[e] !== -1) return false;
  const [a, b] = ends(e);
  let r = null;
  if (v === 1) {
    const oa = other[a], ob = other[b];
    if (oa === b) {
      // closing a cycle
      if (size[a] !== M) return false;
    } else {
      r = [oa, ob, other[oa], other[ob], size[oa], size[ob]];
      const s = size[oa] + size[ob];
      other[oa] = ob; other[ob] = oa;
      size[oa] = s; size[ob] = s;
    }
  }
  st[e] = v; trail.push(e); rec.push(r);
  queue.push(a, b);
  return true;
}
function cellEdges(i) {
  const r = (i / W) | 0, c = i % W;
  return [2 * i, 2 * i + 1, c > 0 ? 2 * (i - 1) : -1, r > 0 ? 2 * (i - W) + 1 : -1];
}
function propagate() {
  while (queue.length) {
    const i = queue.pop();
    if (g[i] === '#') continue;
    const es = cellEdges(i);
    let on = 0, unk = 0;
    for (const e of es) { if (e < 0) continue; if (st[e] === 1) on++; else if (st[e] === -1) unk++; }
    if (on > 2 || on + unk < 2) { queue = []; return false; }
    if (unk > 0 && (on === 2 || on + unk === 2)) {
      const v = on === 2 ? 0 : 1;
      for (const e of es) if (e >= 0 && st[e] === -1) { if (!set(e, v)) { queue = []; return false; } }
    }
  }
  return true;
}
function undo(mark) {
  while (trail.length > mark) {
    const e = trail.pop();
    const r = rec.pop();
    if (r) {
      const [oa, ob, xa, xb, sa, sb] = r;
      other[oa] = xa; other[ob] = xb; size[oa] = sa; size[ob] = sb;
    }
    st[e] = -1;
  }
}
for (let i = 0; i < N; i++) {
  const r = (i / W) | 0, c = i % W;
  const rr = c + 1 < W && g[i] !== '#' && g[i + 1] !== '#';
  const dd = r + 1 < H && g[i] !== '#' && g[i + W] !== '#';
  if (!rr) set(2 * i, 0);
  if (!dd) set(2 * i + 1, 0);
}
const dirs = { '|': [1, 1, 0, 0], '-': [0, 0, 1, 1], 'F': [0, 1, 0, 1], '7': [0, 1, 1, 0], 'L': [1, 0, 0, 1], 'J': [1, 0, 1, 0] };
for (let i = 0; i < N; i++) {
  const d = dirs[g[i]];
  if (!d) continue;
  const r = (i / W) | 0, c = i % W;
  const [u, dn, l, rt] = d;
  if (r > 0) set(2 * (i - W) + 1, u);
  if (c > 0) set(2 * (i - 1), l);
  set(2 * i + 1, dn);
  set(2 * i, rt);
}
for (let i = 0; i < N; i++) queue.push(i);
propagate();
const base = { '|': 2, '-': 3, 'F': 5, '7': 7, 'L': 11, 'J': 13 };
function shape(i) {
  const es = cellEdges(i);
  const on = es.map(e => e >= 0 && st[e] === 1);
  const R = on[0], D = on[1], L = on[2], U = on[3];
  if (U && D) return '|'; if (L && R) return '-';
  if (D && R) return 'F'; if (D && L) return '7';
  if (U && R) return 'L'; if (U && L) return 'J';
  return null;
}
function total() {
  let s = 0;
  for (let i = 0; i < N; i++) {
    if (g[i] === '#') continue;
    const es = cellEdges(i);
    let on = 0;
    for (const e of es) if (e >= 0 && st[e] === 1) on++;
    if (on !== 2) continue;
    const sh = shape(i);
    if (!sh) continue;
    s += base[sh] * (1 + ((i / W) | 0) + 1000 * (i % W));
  }
  return s;
}
const p1 = total();
const stack = [];
let p = 0;
function nextUnknown() {
  while (p < 2 * N && st[p] !== -1) p++;
  return p < 2 * N ? p : -1;
}
function solve() {
  while (true) {
    const e = nextUnknown();
    if (e < 0) return;
    const ent = [e, trail.length, 1];
    stack.push(ent);
    let ok = set(e, 1) && propagate();
    while (!ok) {
      if (!stack.length) return;
      const t = stack[stack.length - 1];
      undo(t[1]);
      queue = [];
      p = t[0];
      if (t[2] === 1) {
        t[2] = 0;
        ok = set(t[0], 0) && propagate();
      } else {
        stack.pop();
      }
    }
  }
}
solve();
const p2 = total();
console.log(String(p1));
console.log(String(p2));

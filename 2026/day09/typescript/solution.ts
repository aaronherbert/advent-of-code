import { readFileSync } from 'node:fs';

const lines = readFileSync(0, 'utf8').split('\n').filter((l) => l.length > 0);
const H = lines.length;
const W = lines[0].length;
const N = H * W;
const SH = '|-F7LJ';
const BASE = [2, 3, 5, 7, 11, 13];
const DB = [1, 2, 4, 8];
const OPP = [1, 0, 3, 2];
const DR = [-1, 1, 0, 0];
const DC = [0, 0, -1, 1];
const CONN = [3, 12, 10, 6, 9, 5];

const canT = new Uint8Array(64);
const mustT = new Uint8Array(64);
for (let m = 0; m < 64; m++) {
  let a = 0;
  let b = 15;
  for (let s = 0; s < 6; s++) {
    if (m & (1 << s)) {
      a |= CONN[s];
      b &= CONN[s];
    }
  }
  canT[m] = a;
  mustT[m] = b;
}
const pc = (m: number) => {
  let c = 0;
  while (m) {
    c += m & 1;
    m >>= 1;
  }
  return c;
};

const nbr = new Int32Array(N * 4).fill(-1);
const init = new Uint8Array(N);
const obs = new Uint8Array(N);
for (let r = 0; r < H; r++) {
  for (let c = 0; c < W; c++) {
    const i = r * W + c;
    const ch = lines[r][c];
    if (ch === '#') obs[i] = 1;
    else if (ch === '.') init[i] = 63;
    else init[i] = 1 << SH.indexOf(ch);
  }
}
let total = 0;
for (let r = 0; r < H; r++) {
  for (let c = 0; c < W; c++) {
    const i = r * W + c;
    if (!obs[i]) total++;
    for (let d = 0; d < 4; d++) {
      const rr = r + DR[d];
      const cc = c + DC[d];
      if (rr < 0 || cc < 0 || rr >= H || cc >= W) continue;
      const j = rr * W + cc;
      if (!obs[j]) nbr[i * 4 + d] = j;
    }
  }
}

function propagate(m: Uint8Array, stack: number[]): boolean {
  while (stack.length) {
    const c = stack.pop()!;
    const cur = m[c];
    let nm = cur;
    for (let s = 0; s < 6; s++) {
      if (!(cur & (1 << s))) continue;
      let ok = true;
      for (let d = 0; d < 4 && ok; d++) {
        const n = nbr[c * 4 + d];
        const nCan = n < 0 ? 0 : canT[m[n]];
        const nMust = n < 0 ? 0 : mustT[m[n]];
        const od = DB[OPP[d]];
        if (CONN[s] & DB[d]) {
          if (!(nCan & od)) ok = false;
        } else if (nMust & od) ok = false;
      }
      if (!ok) nm &= ~(1 << s);
    }
    if (nm !== cur) {
      if (nm === 0) return false;
      m[c] = nm;
      for (let d = 0; d < 4; d++) {
        const n = nbr[c * 4 + d];
        if (n >= 0) stack.push(n);
      }
      stack.push(c);
    }
  }
  return true;
}

function score(m: Uint8Array): number {
  let sum = 0;
  for (let r = 0; r < H; r++) {
    for (let c = 0; c < W; c++) {
      const i = r * W + c;
      if (obs[i]) continue;
      const v = m[i];
      if (pc(v) === 1) {
        sum += BASE[31 - Math.clz32(v)] * (1 + r + 1000 * c);
      }
    }
  }
  return sum;
}

function allStack(): number[] {
  const st: number[] = [];
  for (let i = 0; i < N; i++) if (!obs[i]) st.push(i);
  return st;
}

const m1 = init.slice();
propagate(m1, allStack());
console.log(String(score(m1)));

// Part 2
function prune(m: Uint8Array): boolean {
  // returns true if a closed loop smaller than total exists
  const par = new Int32Array(N);
  for (let i = 0; i < N; i++) par[i] = i;
  const find = (x: number) => {
    while (par[x] !== x) {
      par[x] = par[par[x]];
      x = par[x];
    }
    return x;
  };
  const sz = new Int32Array(N).fill(1);
  const ed = new Int32Array(N);
  const single = (i: number) => !obs[i] && (m[i] & (m[i] - 1)) === 0;
  const links: number[] = [];
  for (let i = 0; i < N; i++) {
    if (!single(i)) continue;
    const cn = CONN[31 - Math.clz32(m[i])];
    for (const d of [1, 3]) {
      if (!(cn & DB[d])) continue;
      const n = nbr[i * 4 + d];
      if (n >= 0 && single(n)) {
        links.push(i, n);
        const a = find(i);
        const b = find(n);
        if (a !== b) {
          par[a] = b;
          sz[b] += sz[a];
        }
      }
    }
  }
  for (let k = 0; k < links.length; k += 2) ed[find(links[k])]++;
  for (let i = 0; i < N; i++) {
    if (par[i] === i && single(i) && ed[i] === sz[i] && sz[i] < total) return true;
  }
  return false;
}

function singleCycle(m: Uint8Array): boolean {
  let start = -1;
  for (let i = 0; i < N; i++) if (!obs[i]) { start = i; break; }
  if (start < 0) return false;
  let prevD = -1;
  let cur = start;
  let len = 0;
  do {
    const cn = CONN[31 - Math.clz32(m[cur])];
    let nd = -1;
    for (let d = 0; d < 4; d++) {
      if ((cn & DB[d]) && d !== prevD) { nd = d; break; }
    }
    cur = nbr[cur * 4 + nd];
    if (cur < 0) return false;
    prevD = OPP[nd];
    len++;
  } while (cur !== start && len <= total);
  return len === total;
}

function search(m: Uint8Array, stack: number[]): Uint8Array | null {
  if (!propagate(m, stack)) return null;
  if (prune(m)) return null;
  let best = -1;
  let bc = 99;
  for (let i = 0; i < N; i++) {
    if (obs[i]) continue;
    const c = pc(m[i]);
    if (c > 1 && c < bc) {
      bc = c;
      best = i;
    }
  }
  if (best < 0) return singleCycle(m) ? m : null;
  for (let s = 0; s < 6; s++) {
    if (!(m[best] & (1 << s))) continue;
    const m2 = m.slice();
    m2[best] = 1 << s;
    const st: number[] = [best];
    for (let d = 0; d < 4; d++) {
      const n = nbr[best * 4 + d];
      if (n >= 0) st.push(n);
    }
    const r = search(m2, st);
    if (r) return r;
  }
  return null;
}

const res = search(init.slice(), allStack());
console.log(res ? String(score(res)) : '-');

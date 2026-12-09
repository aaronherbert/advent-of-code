const input = require('fs').readFileSync(0, 'utf8');
const seed = /Seed:\s*([A-Za-z]+)/i.exec(input)[1];
const start = Number(/start:\s*(\d+)/i.exec(input)[1]);
const len = Number(/length:\s*(\d+)/i.exec(input)[1]);
const s = seed.length;

function charAt(p) {
  while (p >= s) {
    const need = p - s + 1; // smallest N with N(N+1)/2 >= need
    let N = Math.max(1, Math.floor((-1 + Math.sqrt(1 + 8 * need)) / 2));
    while (N * (N + 1) / 2 < need) N++;
    while (N > 1 && (N - 1) * N / 2 >= need) N--;
    const k = p - (s + (N - 1) * N / 2);
    p = 2 * N - 2 - k;
  }
  return seed[p];
}

function solve(st) {
  let out = "";
  for (let i = 0; i < len; i++) out += charAt(st - 1 + i);
  return out;
}

console.log(solve(start));
console.log(solve(start + 100000000000000));

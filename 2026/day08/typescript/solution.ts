import { readFileSync } from 'node:fs';

const lines: string[] = readFileSync(0, 'utf8').split('\n').map((l) => l.trim()).filter((l) => l.length > 0);
const val = (l: string): string => (l.includes(':') ? l.split(':')[1].trim() : l);
const seed: string = val(lines[0]);
const start: number = parseInt(val(lines[1]), 10);
const len: number = parseInt(val(lines[2]), 10);
const s = seed.length;

function charAt(p: number): string {
  while (p > s) {
    let n = Math.ceil((-1 + Math.sqrt(1 + 8 * (p - s))) / 2);
    if (n < 1) n = 1;
    while (n > 1 && s + ((n - 1) * n) / 2 >= p) n--;
    while (s + (n * (n + 1)) / 2 < p) n++;
    const j = p - (s + ((n - 1) * n) / 2);
    p = 2 * n - j;
  }
  return seed[p - 1];
}

function password(st: number): string {
  let r = '';
  for (let i = 0; i < len; i++) r += charAt(st + i);
  return r;
}

console.log(password(start));
console.log(password(start + 100000000000000));

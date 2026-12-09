import 'dart:io';
import 'dart:typed_data';

late int h, w, total;
late List<bool> wall;
const shapeDirs = [3, 12, 10, 6, 9, 5];
const costs = [2, 3, 5, 7, 11, 13];
final withM = List<int>.filled(4, 0);
final withoutM = List<int>.filled(4, 0);
const dr = [-1, 1, 0, 0];
const dc = [0, 0, -1, 1];

int nb(int i, int d) {
  int r = i ~/ w + dr[d], c = i % w + dc[d];
  if (r < 0 || c < 0 || r >= h || c >= w) return -1;
  int n = r * w + c;
  return wall[n] ? -1 : n;
}

bool propagate(Uint8List cand) {
  bool changed = true;
  while (changed) {
    changed = false;
    for (int i = 0; i < h * w; i++) {
      if (wall[i]) continue;
      int m = cand[i];
      int nm = m;
      for (int s = 0; s < 6; s++) {
        if (m & (1 << s) == 0) continue;
        bool ok = true;
        for (int d = 0; d < 4 && ok; d++) {
          bool has = (shapeDirs[s] >> d) & 1 == 1;
          int n = nb(i, d);
          if (n < 0) {
            if (has) ok = false;
          } else {
            int opp = d ^ 1;
            if (has) {
              if (cand[n] & withM[opp] == 0) ok = false;
            } else {
              if (cand[n] & withoutM[opp] == 0) ok = false;
            }
          }
        }
        if (!ok) nm &= ~(1 << s);
      }
      if (nm == 0) return false;
      if (nm != m) {
        cand[i] = nm;
        changed = true;
      }
    }
  }
  return true;
}

bool single(int m) => m & (m - 1) == 0;
int idx(int m) {
  int s = 0;
  while (m & 1 == 0) {
    m >>= 1;
    s++;
  }
  return s;
}

// returns 0 = ok(no premature cycle), 1 = bad, 2 = full single cycle
int cycleCheck(Uint8List cand) {
  final vis = Uint8List(h * w);
  for (int st = 0; st < h * w; st++) {
    if (wall[st] || vis[st] == 1 || !single(cand[st])) continue;
    int cur = st;
    int from = -1; // direction we arrived from-side (dir pointing back)
    int len = 0;
    int out = -1;
    {
      int sd = shapeDirs[idx(cand[st])];
      for (int d = 0; d < 4; d++) {
        if ((sd >> d) & 1 == 1) {
          out = d;
          break;
        }
      }
    }
    bool cyc = false;
    while (true) {
      vis[cur] = 1;
      len++;
      int n = nb(cur, out);
      if (n < 0) break;
      if (n == st) {
        cyc = true;
        break;
      }
      if (!single(cand[n])) break;
      int back = out ^ 1;
      int sd = shapeDirs[idx(cand[n])];
      int rest = sd & ~(1 << back);
      if (sd & (1 << back) == 0) break;
      int nd = 0;
      while ((rest >> nd) & 1 == 0) nd++;
      cur = n;
      out = nd;
      from = back;
    }
    if (cyc) {
      return len == total ? 2 : 1;
    }
  }
  return 0;
}

Uint8List? solve(Uint8List cand) {
  if (!propagate(cand)) return null;
  int cc = cycleCheck(cand);
  if (cc == 1) return null;
  int best = -1, bc = 99;
  for (int i = 0; i < h * w; i++) {
    if (wall[i] || single(cand[i])) continue;
    int c = 0;
    for (int s = 0; s < 6; s++) {
      if (cand[i] >> s & 1 == 1) c++;
    }
    if (c < bc) {
      bc = c;
      best = i;
    }
  }
  if (best < 0) return cc == 2 ? cand : null;
  for (int s = 0; s < 6; s++) {
    if (cand[best] >> s & 1 == 0) continue;
    final c2 = Uint8List.fromList(cand);
    c2[best] = 1 << s;
    final r = solve(c2);
    if (r != null) return r;
  }
  return null;
}

int score(Uint8List cand, bool onlySingle) {
  int sum = 0;
  for (int i = 0; i < h * w; i++) {
    if (wall[i] || !single(cand[i])) continue;
    int r = i ~/ w, c = i % w;
    sum += costs[idx(cand[i])] * (1 + r + 1000 * c);
  }
  return sum;
}

void main() {
  final lines = <String>[];
  String? l;
  while ((l = stdin.readLineSync()) != null) {
    if (l!.trim().isNotEmpty) lines.add(l.trim());
  }
  h = lines.length;
  w = lines[0].length;
  for (int d = 0; d < 4; d++) {
    for (int s = 0; s < 6; s++) {
      if ((shapeDirs[s] >> d) & 1 == 1) {
        withM[d] |= 1 << s;
      } else {
        withoutM[d] |= 1 << s;
      }
    }
  }
  wall = List<bool>.filled(h * w, false);
  final cand = Uint8List(h * w);
  const chars = '|-F7LJ';
  total = 0;
  for (int r = 0; r < h; r++) {
    for (int c = 0; c < w; c++) {
      String ch = lines[r][c];
      int i = r * w + c;
      if (ch == '#') {
        wall[i] = true;
      } else {
        total++;
        if (ch == '.') {
          cand[i] = 63;
        } else {
          cand[i] = 1 << chars.indexOf(ch);
        }
      }
    }
  }
  final c1 = Uint8List.fromList(cand);
  propagate(c1);
  print(score(c1, true));
  final res = solve(Uint8List.fromList(c1));
  if (res == null) {
    print('-');
  } else {
    print(score(res, false));
  }
}

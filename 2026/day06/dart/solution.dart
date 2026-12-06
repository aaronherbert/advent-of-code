import 'dart:io';

Map<int, int> bfs(Map<int, Set<int>> g, int s) {
  final d = <int, int>{s: 0};
  final q = <int>[s];
  for (var i = 0; i < q.length; i++) {
    final u = q[i];
    for (final v in g[u]!) {
      if (!d.containsKey(v)) {
        d[v] = d[u]! + 1;
        q.add(v);
      }
    }
  }
  return d;
}

void main() {
  final g = <int, Set<int>>{};
  while (true) {
    final raw = stdin.readLineSync();
    if (raw == null) break;
    final line = raw.trim();
    if (line.isEmpty) continue;
    final p = line.split('-');
    final a = int.parse(p[0]);
    g.putIfAbsent(a, () => <int>{});
    for (final s in p[1].split(',')) {
      final b = int.parse(s.trim());
      g.putIfAbsent(b, () => <int>{});
      g[a]!.add(b);
      g[b]!.add(a);
    }
  }
  var n = 0;
  while (n * n < g.length) n++;
  final corners = g.keys.where((k) => g[k]!.length == 2).toList();
  final a = corners.first;
  final dA = bfs(g, a);
  final b = corners.firstWhere((c) => dA[c] == n - 1);
  final dB = bfs(g, b);
  final pos = <int, List<int>>{};
  for (final k in g.keys) {
    final y = (dA[k]! + dB[k]! - (n - 1)) ~/ 2;
    final x = dA[k]! - y;
    pos[k] = [x, y];
  }
  final mid = (n - 1) ~/ 2;
  var ans1 = -1;
  pos.forEach((k, v) {
    if (v[0] == mid && v[1] == mid) ans1 = k;
  });
  final targets = {
    1: [47, 30],
    2: [29, 59],
    3: [56, 35],
  };
  final ms = <List<int>>[];
  for (final s in [1, -1]) {
    for (final t in [1, -1]) {
      ms.add([s, 0, 0, t]);
      ms.add([0, s, t, 0]);
    }
  }
  String ans2 = '-';
  for (final m in ms) {
    List<int> ap(List<int> p) =>
        [m[0] * p[0] + m[1] * p[1], m[2] * p[0] + m[3] * p[1]];
    final p1 = ap(pos[1]!);
    final tx = targets[1]![0] - p1[0];
    final ty = targets[1]![1] - p1[1];
    var ok = true;
    for (final id in [2, 3]) {
      final r = ap(pos[id]!);
      if (r[0] + tx != targets[id]![0] || r[1] + ty != targets[id]![1]) {
        ok = false;
        break;
      }
    }
    if (ok) {
      final r = ap(pos[2026]!);
      ans2 = '${r[0] + tx},${r[1] + ty}';
      break;
    }
  }
  print(ans1);
  print(ans2);
}

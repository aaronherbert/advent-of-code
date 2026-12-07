import 'dart:io';

class Ex {
  Map<String, double> m = {};
  double cx = 0, cy = 0;
}

final sol = <String, Ex>{};

void addTo(Ex e, String v, double c) {
  e.m[v] = (e.m[v] ?? 0) + c;
}

Ex expand(Ex e) {
  while (true) {
    String? s;
    for (final k in e.m.keys) {
      if ((e.m[k]!).abs() > 1e-9 && sol.containsKey(k)) {
        s = k;
        break;
      }
    }
    if (s == null) break;
    final c = e.m.remove(s)!;
    final r = sol[s]!;
    r.m.forEach((k, v) => addTo(e, k, c * v));
    e.cx += c * r.cx;
    e.cy += c * r.cy;
  }
  e.m.removeWhere((k, v) => v.abs() < 1e-9);
  return e;
}

void addEq(Ex e) {
  expand(e);
  if (e.m.isEmpty) return;
  final p = e.m.keys.first;
  final k = e.m.remove(p)!;
  final r = Ex();
  e.m.forEach((v, c) => r.m[v] = -c / k);
  r.cx = -e.cx / k;
  r.cy = -e.cy / k;
  sol[p] = r;
}

String query(String n) {
  final e = Ex();
  e.m[n] = 1;
  expand(e);
  if (e.m.length == 1 && e.m.containsKey(n) && !sol.containsKey(n)) {
    return '-';
  }
  // e currently equals n expressed; if any free var remains, undetermined
  if (e.m.isNotEmpty) return '-';
  return '${e.cx.round()},${e.cy.round()}';
}

void main() {
  String? l;
  while ((l = stdin.readLineSync()) != null) {
    final t = l!.trim().split(RegExp(r'\s+'));
    if (t.length < 4) continue;
    final n = t[0];
    final e = Ex();
    if (t[2] == 'at') {
      final p = t[3].split(',').map(int.parse).toList();
      addTo(e, n, 1);
      e.cx = -p[0].toDouble();
      e.cy = -p[1].toDouble();
    } else if (t[2] == 'between') {
      if (t.length < 6) continue;
      addTo(e, n, 2);
      addTo(e, t[3], -1);
      addTo(e, t[5], -1);
    } else if (t.length >= 5) {
      final o = t[2].split(',').map(int.parse).toList();
      addTo(e, n, 1);
      addTo(e, t[4], -1);
      e.cx = -o[0].toDouble();
      e.cy = -o[1].toDouble();
    } else {
      continue;
    }
    addEq(e);
  }
  print(query('SHOVEL'));
  print(query('X'));
}

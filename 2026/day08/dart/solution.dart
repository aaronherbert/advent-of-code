import 'dart:io';

late String seed;

String charAt(int p) {
  int l0 = seed.length;
  while (p > l0) {
    int lo = 1, hi = 400000000;
    while (lo < hi) {
      int mid = (lo + hi) ~/ 2;
      if (l0 + mid * (mid + 1) ~/ 2 >= p) {
        hi = mid;
      } else {
        lo = mid + 1;
      }
    }
    int n = lo;
    int prev = l0 + (n - 1) * n ~/ 2;
    int k = p - prev;
    p = 2 * n - k;
  }
  return seed[p - 1];
}

void main() {
  final vals = <String>[];
  String? line;
  while ((line = stdin.readLineSync()) != null) {
    if (line!.trim().isEmpty) continue;
    vals.add(line.split(':').last.trim());
  }
  seed = vals[0];
  int start = int.parse(vals[1]);
  int len = int.parse(vals[2]);
  for (final off in [0, 100000000000000]) {
    final sb = StringBuffer();
    for (int i = 0; i < len; i++) {
      sb.write(charAt(start + off + i));
    }
    print(sb.toString());
  }
}

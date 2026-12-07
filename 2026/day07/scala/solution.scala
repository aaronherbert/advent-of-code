import scala.collection.mutable

object Solution {
  def main(args: Array[String]): Unit = {
    val toks = scala.io.Source.stdin.mkString.split("\n").map(_.trim).filter(_.nonEmpty).map(_.split("\\s+")).toList
    val parent = mutable.HashMap[String, String]()
    val offx = mutable.HashMap[String, Double]()
    val offy = mutable.HashMap[String, Double]()
    def ensure(n: String): Unit =
      if (!parent.contains(n)) { parent(n) = n; offx(n) = 0; offy(n) = 0 }
    def find(n: String): (String, Double, Double) = {
      ensure(n)
      var path = List[String]()
      var c = n
      while (parent(c) != c) { path ::= c; c = parent(c) }
      // path: nearest-root first
      var ax = 0.0; var ay = 0.0
      for (p <- path) {
        ax += offx(p); ay += offy(p)
        offx(p) = ax; offy(p) = ay
        parent(p) = c
      }
      (c, if (n == c) 0.0 else offx(n), if (n == c) 0.0 else offy(n))
    }
    def xy(s: String): (Double, Double) = {
      val p = s.split(",")
      (p(0).toLong.toDouble, p(1).toLong.toDouble)
    }
    for (t <- toks) {
      if (t.length >= 5 && t(3) == "from") {
        val d = xy(t(2))
        val (rn, ox, oy) = find(t(0))
        val (rs, sx, sy) = find(t(4))
        if (rn != rs) {
          parent(rn) = rs
          offx(rn) = sx + d._1 - ox
          offy(rn) = sy + d._2 - oy
        }
      } else {
        ensure(t(0))
        if (t.length >= 6 && t(2) == "between") { ensure(t(3)); ensure(t(5)) }
      }
    }
    val roots = parent.keys.toList.filter(k => find(k)._1 == k).toArray
    val idx = roots.zipWithIndex.toMap
    val n = roots.length
    val rows = mutable.ArrayBuffer[Array[Double]]()
    for (t <- toks) {
      if (t.length >= 4 && t(2) == "at") {
        val p = xy(t(3))
        val (r, ox, oy) = find(t(0))
        val row = new Array[Double](n + 2)
        row(idx(r)) = 1; row(n) = p._1 - ox; row(n + 1) = p._2 - oy
        rows += row
      } else if (t.length >= 6 && t(2) == "between") {
        val (zr, zx, zy) = find(t(0))
        val (xr, xx, xyy) = find(t(3))
        val (yr, yx, yy) = find(t(5))
        val row = new Array[Double](n + 2)
        row(idx(zr)) += 2; row(idx(xr)) -= 1; row(idx(yr)) -= 1
        row(n) = xx + yx - 2 * zx
        row(n + 1) = xyy + yy - 2 * zy
        rows += row
      }
    }
    val m = rows.length
    val a = rows.toArray
    val eps = 1e-9
    var r = 0
    val pivRow = Array.fill(n)(-1)
    var c = 0
    while (c < n && r < m) {
      var best = r
      for (i <- r until m) if (math.abs(a(i)(c)) > math.abs(a(best)(c))) best = i
      if (math.abs(a(best)(c)) > eps) {
        val tmp = a(r); a(r) = a(best); a(best) = tmp
        val pv = a(r)(c)
        for (j <- 0 until n + 2) a(r)(j) /= pv
        for (i <- 0 until m if i != r) {
          val f = a(i)(c)
          if (math.abs(f) > 0) for (j <- 0 until n + 2) a(i)(j) -= f * a(r)(j)
        }
        pivRow(c) = r
        r += 1
      }
      c += 1
    }
    def fmt(d: Double): String = {
      val rd = math.rint(d)
      if (math.abs(d - rd) < 1e-6) rd.toLong.toString else d.toString
    }
    def locate(name: String): String = {
      if (!parent.contains(name)) return "?"
      val (rt, ox, oy) = find(name)
      val ci = idx(rt)
      val pr = pivRow(ci)
      if (pr < 0) return "?"
      for (j <- 0 until n) if (j != ci && math.abs(a(pr)(j)) > 1e-7) return "?"
      fmt(a(pr)(n) + ox) + "," + fmt(a(pr)(n + 1) + oy)
    }
    println(locate("SHOVEL"))
    println(locate("X"))
  }
}

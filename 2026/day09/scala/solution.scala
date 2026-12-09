import scala.collection.mutable

object Solution {
  val conn = Array(3, 12, 10, 6, 9, 5)
  val cost = Array(2, 3, 5, 7, 11, 13)
  val dr = Array(-1, 1, 0, 0)
  val dc = Array(0, 0, -1, 1)
  var h = 0
  var w = 0
  var obs: Array[Boolean] = null
  var total = 0
  val canT = Array.ofDim[Boolean](64, 4)
  val mustT = Array.ofDim[Boolean](64, 4)

  def propagate(m: Array[Int], init: Iterable[Int]): Boolean = {
    val q = mutable.ArrayDeque[Int]()
    q ++= init
    while (q.nonEmpty) {
      val p = q.removeHead()
      if (!obs(p)) {
        val r = p / w; val c = p % w
        val old = m(p)
        var nm = old
        for (i <- 0 until 4) {
          val nr = r + dr(i); val nc = c + dc(i)
          var can = false; var must = false
          if (nr >= 0 && nr < h && nc >= 0 && nc < w && !obs(nr * w + nc)) {
            val nmask = m(nr * w + nc)
            can = canT(nmask)(i ^ 1); must = mustT(nmask)(i ^ 1)
          }
          for (s <- 0 until 6) if ((nm >> s & 1) == 1) {
            val has = (conn(s) >> i & 1) == 1
            if ((has && !can) || (!has && must)) nm &= ~(1 << s)
          }
        }
        if (nm == 0) return false
        if (nm != old) {
          m(p) = nm
          q += p
          for (i <- 0 until 4) {
            val nr = r + dr(i); val nc = c + dc(i)
            if (nr >= 0 && nr < h && nc >= 0 && nc < w) q += nr * w + nc
          }
        }
      }
    }
    true
  }

  def single(x: Int) = x != 0 && (x & (x - 1)) == 0

  def cycleOk(m: Array[Int]): Boolean = {
    val n = h * w
    val par = Array.tabulate(n)(identity)
    def find(x: Int): Int = { var a = x; while (par(a) != a) { par(a) = par(par(a)); a = par(a) }; a }
    val sing = (p: Int) => !obs(p) && single(m(p))
    def shape(p: Int) = Integer.numberOfTrailingZeros(m(p))
    val edgesList = mutable.ArrayBuffer[Int]()
    for (p <- 0 until n if sing(p)) {
      val r = p / w; val c = p % w
      val cm = conn(shape(p))
      if ((cm & 8) != 0 && c + 1 < w && sing(p + 1)) { par(find(p)) = find(p + 1); edgesList += p }
      if ((cm & 2) != 0 && r + 1 < h && sing(p + w)) { par(find(p)) = find(p + w); edgesList += p }
    }
    val nodes = new Array[Int](n); val edges = new Array[Int](n)
    for (p <- 0 until n if sing(p)) nodes(find(p)) += 1
    for (p <- edgesList) edges(find(p)) += 1
    for (p <- 0 until n if sing(p) && find(p) == p)
      if (edges(p) == nodes(p) && nodes(p) < total) return false
    true
  }

  def solve(m: Array[Int]): Array[Int] = {
    if (!cycleOk(m)) return null
    var best = -1; var bc = 99
    for (p <- 0 until h * w if !obs(p) && !single(m(p))) {
      val pc = Integer.bitCount(m(p))
      if (pc < bc) { bc = pc; best = p }
    }
    if (best < 0) return m
    val r = best / w; val c = best % w
    for (s <- 0 until 6 if (m(best) >> s & 1) == 1) {
      val m2 = m.clone()
      m2(best) = 1 << s
      val init = mutable.ArrayBuffer(best)
      for (i <- 0 until 4) {
        val nr = r + dr(i); val nc = c + dc(i)
        if (nr >= 0 && nr < h && nc >= 0 && nc < w) init += nr * w + nc
      }
      if (propagate(m2, init)) {
        val res = solve(m2)
        if (res != null) return res
      }
    }
    null
  }

  def score(m: Array[Int]): Long = {
    var t = 0L
    for (p <- 0 until h * w if !obs(p) && single(m(p))) {
      val s = Integer.numberOfTrailingZeros(m(p))
      t += cost(s).toLong * (1 + p / w + 1000L * (p % w))
    }
    t
  }

  def main(args: Array[String]): Unit = {
    val lines = scala.io.Source.stdin.mkString.split("\n").map(_.trim).filter(_.nonEmpty)
    h = lines.length; w = lines(0).length
    for (mk <- 0 until 64; i <- 0 until 4) {
      var any = false; var all = mk != 0
      for (s <- 0 until 6) {
        if ((mk >> s & 1) == 1) { if ((conn(s) >> i & 1) == 1) any = true else all = false }
      }
      canT(mk)(i) = any; mustT(mk)(i) = all
    }
    obs = Array.fill(h * w)(false)
    val m = new Array[Int](h * w)
    val order = "|-F7LJ"
    for (r <- 0 until h; c <- 0 until w) {
      val ch = lines(r)(c)
      val p = r * w + c
      if (ch == '#') obs(p) = true
      else if (ch == '.') m(p) = 63
      else m(p) = 1 << order.indexOf(ch)
    }
    total = obs.count(!_)
    propagate(m, 0 until h * w)
    println(score(m))
    val res = solve(m)
    println(if (res == null) "-" else score(res).toString)
  }
}

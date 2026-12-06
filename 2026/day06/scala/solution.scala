import scala.collection.mutable

object Solution {
  def main(args: Array[String]): Unit = {
    val text = scala.io.Source.stdin.mkString
    val edges = mutable.ArrayBuffer[(Int, Int)]()
    var maxId = 0
    for (line <- text.linesIterator if line.trim.nonEmpty) {
      val Array(a, rest) = line.trim.split("-", 2)
      val ai = a.trim.toInt
      for (s <- rest.split(",")) {
        val b = s.trim.toInt
        edges += ((ai, b))
        maxId = math.max(maxId, math.max(ai, b))
      }
    }
    val adjSets = Array.fill(maxId + 1)(mutable.LinkedHashSet[Int]())
    for ((a, b) <- edges) { adjSets(a) += b; adjSets(b) += a }
    val ids = (0 to maxId).filter(i => adjSets(i).nonEmpty)
    val n = math.round(math.sqrt(ids.size.toDouble)).toInt
    def bfs(s: Int): Array[Int] = {
      val d = Array.fill(maxId + 1)(-1)
      val q = mutable.Queue[Int](s)
      d(s) = 0
      while (q.nonEmpty) {
        val u = q.dequeue()
        for (v <- adjSets(u)) if (d(v) < 0) { d(v) = d(u) + 1; q += v }
      }
      d
    }
    val corners = ids.filter(i => adjSets(i).size == 2)
    val a = corners.head
    val dA = bfs(a)
    val others = corners.filter(c => c != a && dA(c) == n - 1)
    val b = others(0)
    val c = others(1)
    val dB = bfs(b)
    val dC = bfs(c)
    val xs = Array.fill(maxId + 1)(0)
    val ys = Array.fill(maxId + 1)(0)
    for (i <- ids) {
      xs(i) = (dA(i) - dB(i) + n - 1) / 2
      ys(i) = (dA(i) - dC(i) + n - 1) / 2
    }
    val mid = (n - 1) / 2
    val p1 = ids.find(i => xs(i) == mid && ys(i) == mid).get

    val targets = Seq((1, (47, 30)), (2, (29, 59)), (3, (56, 35)))
    var ans2 = "?"
    for (sw <- Seq(false, true); sx <- Seq(1, -1); sy <- Seq(1, -1)) {
      def tr(i: Int): (Int, Int) = {
        val u = if (sw) ys(i) else xs(i)
        val v = if (sw) xs(i) else ys(i)
        (sx * u, sy * v)
      }
      val (i1, (tx, ty)) = targets.head
      val (px, py) = tr(i1)
      val ox = tx - px
      val oy = ty - py
      val ok = targets.forall { case (i, (qx, qy)) =>
        val (x, y) = tr(i)
        x + ox == qx && y + oy == qy
      }
      if (ok) {
        val (x, y) = tr(2026)
        ans2 = s"${x + ox},${y + oy}"
      }
    }
    println(p1)
    println(ans2)
  }
}

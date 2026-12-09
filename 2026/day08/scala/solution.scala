object Solution {
  def main(args: Array[String]): Unit = {
    val lines = scala.io.Source.stdin.mkString.split("\n").map(_.trim).filter(_.nonEmpty)
    val seed = "[A-Za-z]+".r.findAllIn(lines(0).dropWhile(_ != ':')).toList.last
    val start = "\\d+".r.findFirstIn(lines(1)).get.toLong
    val len = "\\d+".r.findFirstIn(lines(2)).get.toInt
    val s = seed.length.toLong

    def charAt(p0: Long): Char = {
      var p = p0
      while (p > s) {
        var n = math.max(1L, math.sqrt(2.0 * (p - s)).toLong - 2)
        while (s + n * (n + 1) / 2 < p) n += 1
        val k = p - (s + (n - 1) * n / 2)
        p = 2 * n - k
      }
      seed((p - 1).toInt)
    }

    def solve(st: Long): String = {
      val sb = new StringBuilder
      for (i <- 0 until len) sb.append(charAt(st + i))
      sb.toString
    }

    println(solve(start))
    println(solve(start + 100000000000000L))
  }
}

fun main() {
    val lines = System.`in`.bufferedReader().readText().lines().filter { it.isNotBlank() }
    val vals = lines.map { it.substringAfter(':').trim() }
    val seed = vals[0]
    val start = vals[1].toLong()
    val len = vals[2].toInt()
    val s = seed.length.toLong()

    fun lenAfter(n: Long): Long = s + n * (n + 1) / 2

    fun charAt(p0: Long): Char {
        var p = p0
        while (p >= s) {
            var n = Math.sqrt(2.0 * (p - s).toDouble()).toLong()
            if (n < 1) n = 1
            while (n > 1 && lenAfter(n - 1) > p) n--
            while (lenAfter(n) <= p) n++
            val k = p - lenAfter(n - 1)
            p = 2 * n - 2 - k
        }
        return seed[p.toInt()]
    }

    fun solve(st: Long): String {
        val sb = StringBuilder()
        for (i in 0 until len) sb.append(charAt(st - 1 + i))
        return sb.toString()
    }

    println(solve(start))
    println(solve(start + 100000000000000L))
}

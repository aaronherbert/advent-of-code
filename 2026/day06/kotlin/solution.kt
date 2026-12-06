import java.util.ArrayDeque

fun main() {
    val adj = HashMap<Int, MutableList<Int>>()
    for (line in System.`in`.bufferedReader().readText().lines()) {
        val l = line.trim()
        if (l.isEmpty()) continue
        val p = l.split("-")
        val a = p[0].trim().toInt()
        for (s in p[1].split(",")) {
            val b = s.trim().toInt()
            adj.getOrPut(a) { mutableListOf() }.add(b)
            adj.getOrPut(b) { mutableListOf() }.add(a)
        }
    }
    val ids = adj.keys.toList()
    var n = Math.round(Math.sqrt(ids.size.toDouble())).toInt()
    while (n * n < ids.size) n++
    val m = n - 1

    fun bfs(s: Int): HashMap<Int, Int> {
        val d = HashMap<Int, Int>()
        d[s] = 0
        val q = ArrayDeque<Int>()
        q.add(s)
        while (q.isNotEmpty()) {
            val u = q.poll()
            for (v in adj[u]!!.distinct()) {
                if (!d.containsKey(v)) {
                    d[v] = d[u]!! + 1
                    q.add(v)
                }
            }
        }
        return d
    }

    val corners = ids.filter { adj[it]!!.distinct().size == 2 }
    val a = corners.min()
    val da = bfs(a)
    val b = corners.first { da[it] == m }
    val db = bfs(b)
    val pos = HashMap<Int, Pair<Int, Int>>()
    for (id in ids) {
        val x = (da[id]!! - db[id]!! + m) / 2
        val y = (da[id]!! + db[id]!! - m) / 2
        pos[id] = Pair(x, y)
    }
    val mid = ids.first { pos[it]!!.first == m / 2 && pos[it]!!.second == m / 2 }

    val targets = mapOf(1 to Pair(47, 30), 2 to Pair(29, 59), 3 to Pair(56, 35))
    var ans = "-"
    for (sw in 0..1) for (sx in intArrayOf(1, -1)) for (sy in intArrayOf(1, -1)) {
        fun t(id: Int): Pair<Int, Int> {
            val (x, y) = pos[id]!!
            val u = if (sw == 1) y else x
            val v = if (sw == 1) x else y
            return Pair(sx * u, sy * v)
        }
        val t1 = t(1)
        val dx = targets[1]!!.first - t1.first
        val dy = targets[1]!!.second - t1.second
        var ok = true
        for (k in 2..3) {
            val tk = t(k)
            if (tk.first + dx != targets[k]!!.first || tk.second + dy != targets[k]!!.second) ok = false
        }
        if (ok && pos.containsKey(2026)) {
            val r = t(2026)
            ans = "${r.first + dx},${r.second + dy}"
        }
    }
    println(mid)
    println(ans)
}

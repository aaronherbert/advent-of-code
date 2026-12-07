val parent = ArrayList<Int>()
val offX = ArrayList<Long>()
val offY = ArrayList<Long>()
const val S = 1L shl 30

fun find(x: Int): Int {
    val p = parent[x]
    if (p == x) return x
    val r = find(p)
    offX[x] = offX[x] + offX[p]
    offY[x] = offY[x] + offY[p]
    parent[x] = r
    return r
}

fun union(a: Int, b: Int, dx: Long, dy: Long): Boolean {
    val ra = find(a)
    val rb = find(b)
    if (ra == rb) return false
    val nx = dx + offX[b] - offX[a]
    val ny = dy + offY[b] - offY[a]
    parent[ra] = rb
    offX[ra] = nx
    offY[ra] = ny
    return true
}

fun main() {
    val lines = System.`in`.bufferedReader().readLines().map { it.trim() }.filter { it.isNotEmpty() }
    val ids = HashMap<String, Int>()
    fun id(n: String): Int = ids.getOrPut(n) {
        parent.add(parent.size); offX.add(0L); offY.add(0L); parent.size - 1
    }
    id("#ORIGIN")
    val btw = ArrayList<IntArray>()
    for (l in lines) {
        val p = l.split(" ")
        if (p.size < 4) continue
        when {
            p[1] == "is" && p[2] == "at" -> {
                val c = p[3].split(",")
                union(id(p[0]), 0, S * c[0].toLong(), S * c[1].toLong())
            }
            p[2] == "between" && p.size >= 6 -> btw.add(intArrayOf(id(p[0]), id(p[3]), id(p[5])))
            p.size >= 5 && p[3] == "from" -> {
                val c = p[2].split(",")
                union(id(p[0]), id(p[4]), S * c[0].toLong(), S * c[1].toLong())
            }
        }
    }
    var changed = true
    while (changed) {
        changed = false
        for (t in btw) {
            val z = t[0]; val a = t[1]; val b = t[2]
            if (find(a) == find(b)) {
                val dx = offX[a] - offX[b]
                val dy = offY[a] - offY[b]
                if (dx % 2 == 0L && dy % 2 == 0L) {
                    if (union(z, b, dx / 2, dy / 2)) changed = true
                }
            }
            if (find(z) == find(a)) {
                val dx = offX[z] - offX[a]
                val dy = offY[z] - offY[a]
                if (union(b, z, dx, dy)) changed = true
            }
            if (find(z) == find(b)) {
                val dx = offX[z] - offX[b]
                val dy = offY[z] - offY[b]
                if (union(a, z, dx, dy)) changed = true
            }
        }
    }
    fun get(n: String): String {
        val i = ids[n] ?: return "-"
        if (find(i) != find(0)) return "-"
        return "${Math.floorDiv(offX[i] - offX[0], S)},${Math.floorDiv(offY[i] - offY[0], S)}"
    }
    println(get("SHOVEL"))
    val direct = get("X")
    if (direct != "-") {
        println(direct)
        return
    }
    // The locations form a giant X when plotted: find the intersection of its diagonals.
    val diff = HashMap<Long, Int>()
    val sum = HashMap<Long, Int>()
    for (i in 1 until parent.size) {
        if (find(i) != find(0)) continue
        val dx = offX[i] - offX[0]
        val dy = offY[i] - offY[0]
        if (dx % S != 0L || dy % S != 0L) continue
        val x = dx / S
        val y = dy / S
        diff.merge(x - y, 1, Int::plus)
        sum.merge(x + y, 1, Int::plus)
    }
    val c1 = diff.entries.sortedWith(compareBy({ -it.value }, { it.key })).firstOrNull()?.key
    val c2 = sum.entries.sortedWith(compareBy({ -it.value }, { it.key })).firstOrNull()?.key
    if (c1 == null || c2 == null) {
        println("-")
    } else {
        println("${(c1 + c2) / 2},${(c2 - c1) / 2}")
    }
}

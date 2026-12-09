import java.util.ArrayDeque

lateinit var wall: BooleanArray
var H = 0
var W = 0
var total = 0
val conn = intArrayOf(
    (1 shl 0) or (1 shl 2), (1 shl 1) or (1 shl 3), (1 shl 2) or (1 shl 1),
    (1 shl 2) or (1 shl 3), (1 shl 0) or (1 shl 1), (1 shl 0) or (1 shl 3)
)
val base = intArrayOf(2, 3, 5, 7, 11, 13)
val dr = intArrayOf(-1, 0, 1, 0)
val dc = intArrayOf(0, 1, 0, -1)

fun nb(c: Int, d: Int): Int {
    val r = c / W + dr[d]
    val cc = c % W + dc[d]
    if (r < 0 || r >= H || cc < 0 || cc >= W) return -1
    val n = r * W + cc
    return if (wall[n]) -1 else n
}

fun canConn(m: ByteArray, c: Int, d: Int): Boolean {
    val mk = m[c].toInt()
    for (s in 0..5) if ((mk shr s) and 1 == 1 && (conn[s] shr d) and 1 == 1) return true
    return false
}

fun canNot(m: ByteArray, c: Int, d: Int): Boolean {
    val mk = m[c].toInt()
    for (s in 0..5) if ((mk shr s) and 1 == 1 && (conn[s] shr d) and 1 == 0) return true
    return false
}

fun prop(m: ByteArray, init: Collection<Int>): Boolean {
    val q = ArrayDeque<Int>()
    val inq = BooleanArray(H * W)
    for (c in init) if (!wall[c] && !inq[c]) { inq[c] = true; q.add(c) }
    while (q.isNotEmpty()) {
        val c = q.poll()
        inq[c] = false
        val old = m[c].toInt()
        var nw = old
        for (s in 0..5) {
            if ((old shr s) and 1 == 0) continue
            var ok = true
            for (d in 0..3) {
                val n = nb(c, d)
                val o = (d + 2) % 4
                if ((conn[s] shr d) and 1 == 1) {
                    if (n < 0 || !canConn(m, n, o)) { ok = false; break }
                } else {
                    if (n >= 0 && !canNot(m, n, o)) { ok = false; break }
                }
            }
            if (!ok) nw = nw and (1 shl s).inv()
        }
        if (nw != old) {
            if (nw == 0) return false
            m[c] = nw.toByte()
            for (d in 0..3) {
                val n = nb(c, d)
                if (n >= 0 && !inq[n]) { inq[n] = true; q.add(n) }
            }
            if (!inq[c]) { inq[c] = true; q.add(c) }
        }
    }
    return true
}

fun definite(m: ByteArray, c: Int): Int {
    val k = m[c].toInt()
    return if (k != 0 && (k and (k - 1)) == 0) Integer.numberOfTrailingZeros(k) else -1
}

fun cycleOk(m: ByteArray): Boolean {
    val p = IntArray(H * W) { it }
    val sz = IntArray(H * W) { 1 }
    fun find(x: Int): Int {
        var a = x
        while (p[a] != a) { p[a] = p[p[a]]; a = p[a] }
        return a
    }
    var cyc = false
    var cycSize = 0
    for (c in 0 until H * W) {
        if (wall[c]) continue
        val s = definite(m, c)
        if (s < 0) continue
        for (d in 1..2) {
            val n = nb(c, d)
            if (n < 0) continue
            val s2 = definite(m, n)
            if (s2 < 0) continue
            if ((conn[s] shr d) and 1 == 1 && (conn[s2] shr (d + 2) % 4) and 1 == 1) {
                val a = find(c); val b = find(n)
                if (a == b) cyc = true
                else { p[a] = b; sz[b] += sz[a] }
            }
        }
    }
    if (cyc) {
        // any cycle component must be the whole board
        for (c in 0 until H * W) {
            if (wall[c]) continue
            if (find(c) == c && sz[c] >= 1) { /* checked below */ }
        }
        // find components that are cycles: all-definite components with size<total
        var roots = 0
        for (c in 0 until H * W) if (!wall[c] && find(c) == c) roots++
        // if a cycle exists, it must cover everything
        if (roots != 1) {
            // a cycle exists in some component; it is closed, so board can't be single loop
            return false
        }
    }
    return true
}

fun solve(m: ByteArray): ByteArray? {
    if (!cycleOk(m)) return null
    var pick = -1
    for (c in 0 until H * W) {
        if (wall[c]) continue
        if (definite(m, c) < 0) { pick = c; break }
    }
    if (pick < 0) return m
    for (s in 0..5) {
        if ((m[pick].toInt() shr s) and 1 == 0) continue
        val m2 = m.copyOf()
        m2[pick] = (1 shl s).toByte()
        val init = ArrayList<Int>()
        init.add(pick)
        for (d in 0..3) { val n = nb(pick, d); if (n >= 0) init.add(n) }
        if (!prop(m2, init)) continue
        val r = solve(m2)
        if (r != null) return r
    }
    return null
}

fun score(m: ByteArray): Long {
    var t = 0L
    for (c in 0 until H * W) {
        if (wall[c]) continue
        val s = definite(m, c)
        if (s < 0) continue
        val r = c / W
        val col = c % W
        t += base[s].toLong() * (1L + r + 1000L * col)
    }
    return t
}

fun main() {
    val lines = System.`in`.bufferedReader().readText().lines().map { it.trim() }.filter { it.isNotEmpty() }
    H = lines.size
    W = lines[0].length
    wall = BooleanArray(H * W)
    val m = ByteArray(H * W)
    val chars = "|-F7LJ"
    for (r in 0 until H) for (c in 0 until W) {
        val ch = lines[r][c]
        val i = r * W + c
        when (ch) {
            '#' -> wall[i] = true
            '.' -> m[i] = 63
            else -> m[i] = (1 shl chars.indexOf(ch)).toByte()
        }
    }
    total = wall.count { !it }
    val all = ArrayList<Int>()
    for (i in 0 until H * W) all.add(i)
    prop(m, all)
    println(score(m))
    val res = solve(m)
    if (res == null) println(-1) else println(score(res))
}

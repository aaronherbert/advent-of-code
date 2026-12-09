import Foundation

var grid: [[UInt8]] = []
while let line = readLine(strippingNewline: true) {
    if line.isEmpty { continue }
    grid.append(Array(line.utf8))
}
let H = grid.count
let W = grid[0].count
let N = H * W
let U = 1, D = 2, Lf = 4, Rt = 8
let dr = [-1, 1, 0, 0]
let dc = [0, 0, -1, 1]
let bits = [U, D, Lf, Rt]
let opp = [D, U, Rt, Lf]
let shapes = [U | D, Lf | Rt, D | Rt, D | Lf, U | Rt, U | Lf]
func base(_ m: Int) -> Int {
    switch m {
    case U | D: return 2
    case Lf | Rt: return 3
    case D | Rt: return 5
    case D | Lf: return 7
    case U | Rt: return 11
    case U | Lf: return 13
    default: return 0
    }
}
var fixedMask = [Int](repeating: 0, count: N)
var isWall = [Bool](repeating: false, count: N)
var isFree = [Bool](repeating: false, count: N)
for r in 0..<H {
    for c in 0..<W {
        let ch = grid[r][c]
        let i = r * W + c
        switch ch {
        case UInt8(ascii: "#"): isWall[i] = true
        case UInt8(ascii: "."): isFree[i] = true
        case UInt8(ascii: "|"): fixedMask[i] = U | D
        case UInt8(ascii: "-"): fixedMask[i] = Lf | Rt
        case UInt8(ascii: "F"): fixedMask[i] = D | Rt
        case UInt8(ascii: "7"): fixedMask[i] = D | Lf
        case UInt8(ascii: "L"): fixedMask[i] = U | Rt
        default: fixedMask[i] = U | Lf
        }
    }
}
func score(_ m: [Int]) -> Int {
    var t = 0
    for r in 0..<H { for c in 0..<W {
        t += base(m[r * W + c]) * (1 + r + 1000 * c)
    } }
    return t
}

// Part 1
var known = fixedMask
var changed = true
while changed {
    changed = false
    for r in 0..<H { for c in 0..<W {
        let i = r * W + c
        if !isFree[i] || known[i] != 0 { continue }
        var cnt = 0
        var pick = 0
        for s in shapes {
            var ok = true
            for d in 0..<4 {
                let nr = r + dr[d], nc = c + dc[d]
                let valid = nr >= 0 && nr < H && nc >= 0 && nc < W && !isWall[nr * W + nc]
                if s & bits[d] != 0 {
                    if !valid { ok = false; break }
                    let k = known[nr * W + nc]
                    if k != 0 && k & opp[d] == 0 { ok = false; break }
                } else if valid {
                    if known[nr * W + nc] & opp[d] != 0 { ok = false; break }
                }
            }
            if ok { cnt += 1; pick = s }
        }
        if cnt == 1 { known[i] = pick; changed = true }
    } }
}
print(score(known))

// Part 2: edge-based backtracking with propagation
var nbr = [Int32](repeating: -1, count: N * 4)
for r in 0..<H { for c in 0..<W {
    for d in 0..<4 {
        let nr = r + dr[d], nc = c + dc[d]
        if nr >= 0 && nr < H && nc >= 0 && nc < W { nbr[(r * W + c) * 4 + d] = Int32(nr * W + nc) }
    }
} }
var totalCells = 0
for i in 0..<N where !isWall[i] { totalCells += 1 }
let total = Int32(totalCells)

struct Solver {
    var st: [UInt8]
    var other: [Int32]
    var size: [Int32]
    var queue: [Int32] = []

    func onCount(_ i: Int) -> Int {
        var n = 0
        for d in 0..<4 where st[i * 4 + d] == 1 { n += 1 }
        return n
    }

    mutating func setEdge(_ i: Int, _ d: Int, _ val: UInt8) -> Bool {
        let cur = st[i * 4 + d]
        if cur == val { return true }
        if cur != 0 { return false }
        let j = Int(nbr[i * 4 + d])
        if val == 2 {
            st[i * 4 + d] = 2
            st[j * 4 + (d ^ 1)] = 2
            queue.append(Int32(i)); queue.append(Int32(j))
            return true
        }
        if onCount(i) >= 2 || onCount(j) >= 2 { return false }
        let a = Int(other[i]), b = Int(other[j])
        if a == j {
            if size[i] != total { return false }
            st[i * 4 + d] = 1
            st[j * 4 + (d ^ 1)] = 1
            queue.append(Int32(i)); queue.append(Int32(j))
            return true
        }
        let sz = size[i] + size[j]
        other[a] = Int32(b); other[b] = Int32(a)
        size[a] = sz; size[b] = sz
        st[i * 4 + d] = 1
        st[j * 4 + (d ^ 1)] = 1
        queue.append(Int32(i)); queue.append(Int32(j))
        if sz < total {
            for d2 in 0..<4 where Int(nbr[a * 4 + d2]) == b {
                if st[a * 4 + d2] == 0 {
                    st[a * 4 + d2] = 2
                    st[b * 4 + (d2 ^ 1)] = 2
                    queue.append(Int32(a)); queue.append(Int32(b))
                } else if st[a * 4 + d2] == 1 && !(a == i && b == j) && !(a == j && b == i) {
                    // edge already on between ends would be a closed cycle
                    return false
                }
            }
        }
        return true
    }

    mutating func propagate() -> Bool {
        while let q = queue.popLast() {
            let i = Int(q)
            var on = 0, unk = 0
            for d in 0..<4 {
                let s = st[i * 4 + d]
                if s == 1 { on += 1 } else if s == 0 { unk += 1 }
            }
            if on > 2 { queue.removeAll(); return false }
            if on == 2 {
                if unk > 0 {
                    for d in 0..<4 where st[i * 4 + d] == 0 {
                        if !setEdge(i, d, 2) { queue.removeAll(); return false }
                    }
                }
            } else if on + unk < 2 {
                queue.removeAll(); return false
            } else if on + unk == 2 && unk > 0 {
                for d in 0..<4 where st[i * 4 + d] == 0 {
                    if !setEdge(i, d, 1) { queue.removeAll(); return false }
                }
            }
        }
        return true
    }
}

func solve(_ s0: Solver) -> Solver? {
    var s = s0
    if !s.propagate() { return nil }
    var bi = -1, bd = -1
    var fi = -1, fd = -1
    for i in 0..<N {
        if isWall[i] { continue }
        var on = 0
        var ud = -1
        for d in 0..<4 {
            let v = s.st[i * 4 + d]
            if v == 1 { on += 1 } else if v == 0 && ud < 0 { ud = d }
        }
        if ud >= 0 {
            if fi < 0 { fi = i; fd = ud }
            if on == 1 { bi = i; bd = ud; break }
        }
    }
    if bi < 0 { bi = fi; bd = fd }
    if bi < 0 { return s }
    var a = s
    if a.setEdge(bi, bd, 1) && a.propagate() {
        if let r = solve(a) { return r }
    }
    var b = s
    if b.setEdge(bi, bd, 2) && b.propagate() {
        return solve(b)
    }
    return nil
}

var st0 = [UInt8](repeating: 0, count: N * 4)
for i in 0..<N {
    for d in 0..<4 {
        let j = Int(nbr[i * 4 + d])
        if j < 0 { st0[i * 4 + d] = 2 }
        else if isWall[i] || isWall[j] { st0[i * 4 + d] = 2 }
    }
}
var init0 = Solver(st: st0, other: (0..<N).map { Int32($0) }, size: [Int32](repeating: 1, count: N))
var initOK = true
for i in 0..<N {
    if isWall[i] { continue }
    init0.queue.append(Int32(i))
    if isFree[i] { continue }
    for d in 0..<4 {
        let want: UInt8 = (fixedMask[i] & bits[d]) != 0 ? 1 : 2
        if !init0.setEdge(i, d, want) { initOK = false }
    }
}
var result = [Int](repeating: 0, count: N)
if initOK, let sol = solve(init0) {
    for i in 0..<N {
        var m = 0
        for d in 0..<4 where sol.st[i * 4 + d] == 1 { m |= bits[d] }
        result[i] = m
    }
} else {
    result = known
}
print(score(result))

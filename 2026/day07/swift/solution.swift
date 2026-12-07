import Foundation

var names: [String: Int] = [:]
func id(_ s: Substring) -> Int {
    let k = String(s)
    if let i = names[k] { return i }
    let i = names.count
    names[k] = i
    return i
}
func pair(_ s: Substring) -> (Double, Double)? {
    let p = s.split(separator: ",")
    guard p.count == 2, let a = Int(p[0]), let b = Int(p[1]) else { return nil }
    return (Double(a), Double(b))
}
struct Eq { var c: [Int: Double]; var rx: Double; var ry: Double }
var eqs: [Eq] = []
while let l = readLine(strippingNewline: true) {
    let t = l.split(separator: " ")
    if t.count < 4 { continue }
    let z = id(t[0])
    if t[2] == "at", let p = pair(t[3]) {
        eqs.append(Eq(c: [z: 1], rx: p.0, ry: p.1))
    } else if t[3] == "from" && t.count >= 5, let d = pair(t[2]) {
        let x = id(t[4])
        var c: [Int: Double] = [:]
        c[z, default: 0] += 1
        c[x, default: 0] -= 1
        eqs.append(Eq(c: c, rx: d.0, ry: d.1))
    } else if t[2] == "between" && t.count >= 6 {
        let a = id(t[3]), b = id(t[5])
        var c: [Int: Double] = [:]
        c[z, default: 0] += 2
        c[a, default: 0] -= 1
        c[b, default: 0] -= 1
        eqs.append(Eq(c: c, rx: 0, ry: 0))
    }
}
var known: [Int: (Double, Double)] = [:]
var changed = true
while changed {
    changed = false
    for e in eqs {
        var unk: [Int] = []
        var rx = e.rx, ry = e.ry
        for (v, co) in e.c where co != 0 {
            if let k = known[v] { rx -= co * k.0; ry -= co * k.1 } else { unk.append(v) }
        }
        if unk.count == 1 {
            let co = e.c[unk[0]]!
            known[unk[0]] = (rx / co, ry / co)
            changed = true
        }
    }
}
// Gaussian elimination on the remaining
var vars: [Int] = []
var vidx: [Int: Int] = [:]
var rows: [[Double]] = []
for e in eqs {
    var unk: [(Int, Double)] = []
    var rx = e.rx, ry = e.ry
    for (v, co) in e.c where co != 0 {
        if let k = known[v] { rx -= co * k.0; ry -= co * k.1 } else { unk.append((v, co)) }
    }
    if unk.count >= 2 {
        for (v, _) in unk where vidx[v] == nil { vidx[v] = vars.count; vars.append(v) }
        rows.append([]); 
        var r = [Double](repeating: 0, count: 0)
        r.append(rx); r.append(ry)
        // temporarily store sparse as pairs after
        rows[rows.count - 1] = r + unk.flatMap { [Double($0.0), $0.1] }
    }
}
let n = vars.count
if n > 0 && !rows.isEmpty {
    var m = rows.map { r -> [Double] in
        var d = [Double](repeating: 0, count: n + 2)
        d[n] = r[0]; d[n + 1] = r[1]
        var i = 2
        while i < r.count { d[vidx[Int(r[i])]!] += r[i + 1]; i += 2 }
        return d
    }
    var prow = 0
    var pivCols: [Int] = []
    for col in 0..<n {
        if prow >= m.count { break }
        var best = prow
        for r in prow..<m.count where abs(m[r][col]) > abs(m[best][col]) { best = r }
        if abs(m[best][col]) < 1e-9 { continue }
        m.swapAt(prow, best)
        let pv = m[prow][col]
        for j in 0..<(n + 2) { m[prow][j] /= pv }
        for r in 0..<m.count where r != prow {
            let f = m[r][col]
            if abs(f) > 1e-12 {
                for j in 0..<(n + 2) { m[r][j] -= f * m[prow][j] }
            }
        }
        pivCols.append(col)
        prow += 1
    }
    for (r, col) in pivCols.enumerated() {
        var only = true
        for j in 0..<n where j != col && abs(m[r][j]) > 1e-9 { only = false; break }
        if only { known[vars[col]] = (m[r][n], m[r][n + 1]) }
    }
}
func fmt(_ d: Double) -> String {
    if d == d.rounded() { return String(Int(d)) }
    return String(d)
}
func out(_ n: String) -> String {
    if let i = names[n], let p = known[i] { return "\(fmt(p.0)),\(fmt(p.1))" }
    return "-"
}
print(out("SHOVEL"))
print(out("X"))

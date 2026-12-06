import Foundation

var adj: [Int: Set<Int>] = [:]
while let line = readLine(strippingNewline: true) {
    let t = line.trimmingCharacters(in: .whitespaces)
    if t.isEmpty { continue }
    let parts = t.split(separator: "-", maxSplits: 1)
    guard parts.count == 2, let a = Int(parts[0]) else { continue }
    for s in parts[1].split(separator: ",") {
        if let b = Int(s.trimmingCharacters(in: .whitespaces)) {
            adj[a, default: []].insert(b)
            adj[b, default: []].insert(a)
        }
    }
}

func bfs(_ s: Int) -> [Int: Int] {
    var d: [Int: Int] = [s: 0]
    var q = [s]
    var i = 0
    while i < q.count {
        let u = q[i]; i += 1
        for v in adj[u]! where d[v] == nil {
            d[v] = d[u]! + 1
            q.append(v)
        }
    }
    return d
}

let corners = adj.keys.filter { adj[$0]!.count == 2 }.sorted()
let A = corners[0]
let dA = bfs(A)
var B = -1
var best = Int.max
for c in corners where c != A {
    if dA[c]! < best { best = dA[c]!; B = c }
}
let dB = bfs(B)
let m = best
var coord: [Int: (Int, Int)] = [:]
var centerID = -1
for (id, da) in dA {
    let x = (da - dB[id]! + m) / 2
    let y = da - x
    coord[id] = (x, y)
    if x == m / 2 && y == m / 2 { centerID = id }
}
print(centerID)

let q1 = (47.0, 30.0), q2 = (29.0, 59.0), q3 = (56.0, 35.0)
let Rs: [(Int, Int, Int, Int)] = [(1,0,0,1),(-1,0,0,1),(1,0,0,-1),(-1,0,0,-1),(0,1,1,0),(0,-1,1,0),(0,1,-1,0),(0,-1,-1,0)]
let p1 = coord[1]!, p2 = coord[2]!, p3 = coord[3]!
let pt = coord[2026]!
var answered = false
for r in Rs {
    func ap(_ p: (Int, Int)) -> (Double, Double) {
        (Double(r.0 * p.0 + r.1 * p.1), Double(r.2 * p.0 + r.3 * p.1))
    }
    let a1 = ap(p1), a2 = ap(p2), a3 = ap(p3)
    let d = (a2.0 - a1.0, a2.1 - a1.1)
    let e = (q2.0 - q1.0, q2.1 - q1.1)
    var s = 0.0
    if d.0 != 0 { s = e.0 / d.0 } else if d.1 != 0 { s = e.1 / d.1 } else { continue }
    if s <= 0 { continue }
    if abs(s * d.0 - e.0) > 1e-6 || abs(s * d.1 - e.1) > 1e-6 { continue }
    let t = (q1.0 - s * a1.0, q1.1 - s * a1.1)
    let c3 = (s * a3.0 + t.0, s * a3.1 + t.1)
    if abs(c3.0 - q3.0) > 1e-6 || abs(c3.1 - q3.1) > 1e-6 { continue }
    let a = ap(pt)
    let rx = Int((s * a.0 + t.0).rounded()), ry = Int((s * a.1 + t.1).rounded())
    print("\(rx),\(ry)")
    answered = true
    break
}
if !answered { print("-") }

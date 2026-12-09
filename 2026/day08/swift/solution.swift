import Foundation

var lines: [String] = []
while let l = readLine(strippingNewline: true) {
    let t = l.trimmingCharacters(in: .whitespaces)
    if !t.isEmpty { lines.append(t) }
}

func lastToken(_ s: String) -> String {
    return String(s.split(whereSeparator: { $0 == " " || $0 == ":" }).last ?? "")
}

let seed = Array(lastToken(lines[0]).utf8)
let start = Int(lastToken(lines[1]))!
let len = Int(lastToken(lines[2]))!
let s = seed.count

func charAt(_ pos: Int) -> UInt8 {
    var p = pos
    while p >= s {
        // smallest N with s + N(N+1)/2 > p
        var lo = 1, hi = 400_000_000
        while lo < hi {
            let mid = (lo + hi) / 2
            if s + mid * (mid + 1) / 2 > p { hi = mid } else { lo = mid + 1 }
        }
        let n = lo
        let prevLen = s + n * (n - 1) / 2
        let k = p - prevLen
        p = 2 * n - 2 - k
    }
    return seed[p]
}

func password(_ st: Int) -> String {
    var out: [UInt8] = []
    for i in 0..<len {
        out.append(charAt(st - 1 + i))
    }
    return String(decoding: out, as: UTF8.self)
}

print(password(start))
print(password(start + 100_000_000_000_000))

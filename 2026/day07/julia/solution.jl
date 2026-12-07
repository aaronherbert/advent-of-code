fmtr(v) = denominator(v) == 1 ? string(numerator(v)) : string(numerator(v), "/", denominator(v))

function bestdiag(vals::Vector{Int})
    d = Dict{Int,Int}()
    for v in vals
        d[v] = get(d, v, 0) + 1
    end
    bk = 0
    bs = -1
    bo = -1
    for (k, c) in d
        s = c + get(d, k - 1, 0) + get(d, k + 1, 0)
        if s > bs || (s == bs && (c > bo || (c == bo && k < bk)))
            bs = s
            bo = c
            bk = k
        end
    end
    return bk
end

function solve()
    lines = filter(!isempty, strip.(split(read(stdin, String), '\n')))
    R = Rational{Int128}
    known = Dict{String,Tuple{R,R}}()
    offs = Tuple{String,Int,Int,String}[]
    betw = Tuple{String,String,String}[]
    for l in lines
        t = split(l)
        length(t) < 4 && continue
        if t[3] == "at"
            c = split(t[4], ',')
            known[String(t[1])] = (R(parse(Int, c[1])), R(parse(Int, c[2])))
        elseif t[3] == "between"
            push!(betw, (String(t[1]), String(t[4]), String(t[6])))
        elseif length(t) >= 5 && t[4] == "from"
            c = split(t[3], ',')
            push!(offs, (String(t[1]), parse(Int, c[1]), parse(Int, c[2]), String(t[5])))
        end
    end
    changed = true
    while changed
        changed = false
        for (y, dx, dy, x) in offs
            if haskey(known, x) && !haskey(known, y)
                p = known[x]
                known[y] = (p[1] + dx, p[2] + dy)
                changed = true
            elseif haskey(known, y) && !haskey(known, x)
                p = known[y]
                known[x] = (p[1] - dx, p[2] - dy)
                changed = true
            end
        end
        for (z, x, y) in betw
            kz, kx, ky = haskey(known, z), haskey(known, x), haskey(known, y)
            if kx && ky && !kz
                known[z] = ((known[x][1] + known[y][1]) / 2, (known[x][2] + known[y][2]) / 2)
                changed = true
            elseif kz && kx && !ky
                known[y] = (2 * known[z][1] - known[x][1], 2 * known[z][2] - known[x][2])
                changed = true
            elseif kz && ky && !kx
                known[x] = (2 * known[z][1] - known[y][1], 2 * known[z][2] - known[y][2])
                changed = true
            end
        end
    end
    s = known["SHOVEL"]
    println(fmtr(s[1]), ",", fmtr(s[2]))

    up = unique(collect(values(known)))
    L = Int128(1)
    for p in up
        L = lcm(L, lcm(denominator(p[1]), denominator(p[2])))
    end
    sums = Int[]
    difs = Int[]
    for p in up
        x = Int(p[1] * L)
        y = Int(p[2] * L)
        push!(sums, x + y)
        push!(difs, x - y)
    end
    sk = bestdiag(sums)
    dk = bestdiag(difs)
    x = R(Int128(sk) + Int128(dk), 2) / L
    y = R(Int128(sk) - Int128(dk), 2) / L
    println(fmtr(x), ",", fmtr(y))
end

solve()

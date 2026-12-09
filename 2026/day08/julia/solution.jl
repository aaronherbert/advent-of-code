function charat(p::Int64, seed::String)
    s = length(seed)
    while p > s
        d = p - s
        n = Int64(floor((-1 + sqrt(1.0 + 8.0 * d)) / 2))
        n = max(n, 1)
        while s + n * (n + 1) ÷ 2 < p
            n += 1
        end
        while n > 1 && s + (n - 1) * n ÷ 2 >= p
            n -= 1
        end
        prev = s + (n - 1) * n ÷ 2
        k = p - prev
        p = 2n - k
    end
    return seed[p]
end

function main()
    txt = read(stdin, String)
    vals = String[]
    for line in split(txt, '\n')
        l = strip(line)
        isempty(l) && continue
        if occursin(':', l)
            l = strip(split(l, ':'; limit=2)[2])
        end
        push!(vals, String(l))
    end
    seed = vals[1]
    st = parse(Int64, vals[2])
    len = parse(Int64, vals[3])
    for off in (0, 100000000000000)
        io = IOBuffer()
        for i in 0:len-1
            write(io, charat(st + off + i, seed))
        end
        println(String(take!(io)))
    end
end

main()

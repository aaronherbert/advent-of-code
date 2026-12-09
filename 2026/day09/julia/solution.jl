struct G
    H::Int
    W::Int
    adjE::Matrix{Int}
    adjC::Matrix{Int}
    eA::Vector{Int}
    eB::Vector{Int}
    valid::Vector{Bool}
    n::Int
end

function setedge!(g::G, e::Vector{Int8}, id::Int, v::Int8, st::Vector{Int})
    e[id] = v
    push!(st, g.eA[id]); push!(st, g.eB[id])
end

function propagate!(g::G, e::Vector{Int8}, st::Vector{Int})::Bool
    while !isempty(st)
        i = pop!(st)
        g.valid[i] || continue
        p = 0; u = 0
        for d in 1:4
            id = g.adjE[i, d]
            id == 0 && continue
            v = e[id]
            if v == 1; p += 1; elseif v == 0; u += 1; end
        end
        if p > 2 || p + u < 2
            empty!(st)
            return false
        end
        if u > 0
            if p == 2
                for d in 1:4
                    id = g.adjE[i, d]
                    id != 0 && e[id] == 0 && setedge!(g, e, id, Int8(2), st)
                end
            elseif p + u == 2
                for d in 1:4
                    id = g.adjE[i, d]
                    id != 0 && e[id] == 0 && setedge!(g, e, id, Int8(1), st)
                end
            end
        end
    end
    return true
end

function mask(g::G, e::Vector{Int8}, i::Int)
    m = 0
    for d in 1:4
        id = g.adjE[i, d]
        if id != 0 && e[id] == 1
            m |= 1 << (d - 1)
        end
    end
    m
end

function shapeval(m::Int)
    m == 5 && return 2
    m == 10 && return 3
    m == 6 && return 5
    m == 12 && return 7
    m == 3 && return 11
    m == 9 && return 13
    return 0
end

function total(g::G, e::Vector{Int8})
    s = 0
    for i in 1:(g.H * g.W)
        g.valid[i] || continue
        v = shapeval(mask(g, e, i))
        v == 0 && continue
        r = (i - 1) ÷ g.W
        c = (i - 1) % g.W
        s += v * (1 + r + 1000 * c)
    end
    s
end

function solve(g::G, e::Vector{Int8}, st::Vector{Int})::Union{Vector{Int8},Nothing}
    N = g.H * g.W
    while true
        propagate!(g, e, st) || return nothing
        other = zeros(Int, N)
        len = zeros(Int, N)
        vis = falses(N)
        for s in 1:N
            g.valid[s] || continue
            vis[s] && continue
            pm = 0
            for d in 1:4
                id = g.adjE[s, d]
                id != 0 && e[id] == 1 && (pm += 1)
            end
            pm <= 1 || continue
            prev = 0; cur = s; cnt = 1
            vis[s] = true
            while true
                nxt = 0
                for d in 1:4
                    id = g.adjE[cur, d]
                    if id != 0 && e[id] == 1
                        c2 = g.adjC[cur, d]
                        if c2 != prev
                            nxt = c2
                        end
                    end
                end
                nxt == 0 && break
                prev = cur; cur = nxt; vis[cur] = true; cnt += 1
            end
            other[s] = cur; other[cur] = s
            len[s] = cnt; len[cur] = cnt
        end
        for s in 1:N
            if g.valid[s] && !vis[s]
                prev = 0; cur = s; cnt = 0
                while true
                    vis[cur] = true; cnt += 1
                    nxt = 0
                    for d in 1:4
                        id = g.adjE[cur, d]
                        if id != 0 && e[id] == 1
                            c2 = g.adjC[cur, d]
                            if c2 != prev && !(vis[c2] && c2 != s)
                                nxt = c2
                            end
                        end
                    end
                    if nxt == 0 || nxt == s
                        break
                    end
                    prev = cur; cur = nxt
                end
                return cnt < g.n ? nothing : e
            end
        end
        changed = false
        firstunk = 0
        for id in 1:length(e)
            g.eA[id] == 0 && continue
            if e[id] == 0
                a = g.eA[id]; b = g.eB[id]
                if other[a] == b && a != b && len[a] < g.n
                    setedge!(g, e, id, Int8(2), st)
                    changed = true
                elseif firstunk == 0
                    firstunk = id
                end
            end
        end
        changed && continue
        firstunk == 0 && return nothing
        for v in (Int8(1), Int8(2))
            e2 = copy(e)
            st2 = Int[]
            setedge!(g, e2, firstunk, v, st2)
            r = solve(g, e2, st2)
            r !== nothing && return r
        end
        return nothing
    end
end

function main()
    lines = filter(!isempty, split(read(stdin, String), '\n'))
    lines = [strip(String(l)) for l in lines]
    lines = filter(!isempty, lines)
    H = length(lines); W = maximum(length.(lines))
    N = H * W
    ch = fill('#', N)
    for r in 1:H, c in 1:length(lines[r])
        ch[(r - 1) * W + c] = lines[r][c]
    end
    valid = [x != '#' for x in ch]
    adjE = zeros(Int, N, 4)
    adjC = zeros(Int, N, 4)
    eA = zeros(Int, 2N); eB = zeros(Int, 2N)
    for r in 1:H, c in 1:W
        i = (r - 1) * W + c
        valid[i] || continue
        if c < W && valid[i + 1]
            id = 2i - 1
            eA[id] = i; eB[id] = i + 1
            adjE[i, 2] = id; adjC[i, 2] = i + 1
            adjE[i + 1, 4] = id; adjC[i + 1, 4] = i
        end
        if r < H && valid[i + W]
            id = 2i
            eA[id] = i; eB[id] = i + W
            adjE[i, 3] = id; adjC[i, 3] = i + W
            adjE[i + W, 1] = id; adjC[i + W, 1] = i
        end
    end
    g = G(H, W, adjE, adjC, eA, eB, valid, count(valid))
    e = zeros(Int8, 2N)
    fm = Dict('|' => 5, '-' => 10, 'F' => 6, '7' => 12, 'L' => 3, 'J' => 9)
    for i in 1:N
        haskey(fm, ch[i]) || continue
        m = fm[ch[i]]
        for d in 1:4
            id = adjE[i, d]
            id == 0 && continue
            e[id] = (m >> (d - 1)) & 1 == 1 ? Int8(1) : Int8(2)
        end
    end
    e1 = copy(e)
    st = Int[]
    for i in 1:N
        valid[i] && push!(st, i)
    end
    propagate!(g, e1, st)
    println(total(g, e1))
    st2 = Int[]
    for i in 1:N
        valid[i] && push!(st2, i)
    end
    r = solve(g, copy(e), st2)
    if r === nothing
        println(0)
    else
        println(total(g, r))
    end
end

main()

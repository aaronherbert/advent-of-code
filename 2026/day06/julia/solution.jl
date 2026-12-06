function bfs(adj, s)
    d = fill(-1, length(adj))
    d[s] = 0
    q = Int[s]
    i = 1
    while i <= length(q)
        u = q[i]; i += 1
        for v in adj[u]
            if d[v] < 0
                d[v] = d[u] + 1
                push!(q, v)
            end
        end
    end
    return d
end

function main()
    txt = read(stdin, String)
    edges = Tuple{Int,Int}[]
    mx = 0
    for line in split(txt, '\n')
        line = strip(line)
        isempty(line) && continue
        a, b = split(line, '-')
        x = parse(Int, a)
        mx = max(mx, x)
        for t in split(b, ',')
            y = parse(Int, strip(t))
            mx = max(mx, y)
            push!(edges, (x, y))
        end
    end
    adj = [Int[] for _ in 1:mx]
    for (x, y) in edges
        push!(adj[x], y)
        push!(adj[y], x)
    end
    for l in adj
        unique!(l)
    end
    present = [i for i in 1:mx if !isempty(adj[i])]
    c = first(i for i in present if length(adj[i]) == 2)
    d1 = bfs(adj, c)
    maxd = maximum(d1)
    n1 = maxd ÷ 2          # N-1
    c2 = first(i for i in present if length(adj[i]) == 2 && d1[i] == n1)
    d3 = bfs(adj, c2)
    xs = zeros(Int, mx)
    ys = zeros(Int, mx)
    for i in present
        xs[i] = (d1[i] - d3[i] + n1) ÷ 2
        ys[i] = (d1[i] + d3[i] - n1) ÷ 2
    end
    half = n1 ÷ 2
    mid = first(i for i in present if xs[i] == half && ys[i] == half)
    println(mid)

    T1 = (47.0, 30.0); T2 = (29.0, 59.0); T3 = (56.0, 35.0)
    g(i) = (Float64(xs[i]), Float64(ys[i]))
    G1 = g(1); G2 = g(2); G3 = g(3)
    u = (G2[1] - G1[1], G2[2] - G1[2])
    v = (G3[1] - G1[1], G3[2] - G1[2])
    p = (T2[1] - T1[1], T2[2] - T1[2])
    q = (T3[1] - T1[1], T3[2] - T1[2])
    D = u[1] * v[2] - v[1] * u[2]
    # A = [p q] * inv([u v]); inv = 1/D * [v2 -v1; -u2 u1]
    a11 = (p[1] * v[2] - q[1] * u[2]) / D
    a12 = (-p[1] * v[1] + q[1] * u[1]) / D
    a21 = (p[2] * v[2] - q[2] * u[2]) / D
    a22 = (-p[2] * v[1] + q[2] * u[1]) / D
    G = g(2026)
    dx = G[1] - G1[1]; dy = G[2] - G1[2]
    rx = T1[1] + a11 * dx + a12 * dy
    ry = T1[2] + a21 * dx + a22 * dy
    println(string(round(Int, rx), ",", round(Int, ry)))
end

main()

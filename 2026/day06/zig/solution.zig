const std = @import("std");

fn bfs(alloc: std.mem.Allocator, adj: []std.ArrayList(u32), src: u32) ![]i32 {
    const d = try alloc.alloc(i32, adj.len);
    @memset(d, -1);
    var q = std.ArrayList(u32).init(alloc);
    try q.append(src);
    d[src] = 0;
    var h: usize = 0;
    while (h < q.items.len) : (h += 1) {
        const u = q.items[h];
        for (adj[u].items) |v| {
            if (d[v] < 0) {
                d[v] = d[u] + 1;
                try q.append(v);
            }
        }
    }
    return d;
}

pub fn main() !void {
    const alloc = std.heap.page_allocator;
    const data = try std.io.getStdIn().reader().readAllAlloc(alloc, 1 << 28);
    var edges = std.ArrayList([2]u32).init(alloc);
    var maxid: u32 = 0;
    var lines = std.mem.tokenizeAny(u8, data, "\r\n");
    while (lines.next()) |line| {
        const di = std.mem.indexOfScalar(u8, line, '-') orelse continue;
        const a = try std.fmt.parseInt(u32, std.mem.trim(u8, line[0..di], " "), 10);
        maxid = @max(maxid, a);
        var it = std.mem.tokenizeAny(u8, line[di + 1 ..], ", ");
        while (it.next()) |tok| {
            const b = try std.fmt.parseInt(u32, tok, 10);
            maxid = @max(maxid, b);
            try edges.append(.{ a, b });
        }
    }
    const adj = try alloc.alloc(std.ArrayList(u32), maxid + 1);
    for (adj) |*l| l.* = std.ArrayList(u32).init(alloc);
    for (edges.items) |e| {
        try adj[e[0]].append(e[1]);
        try adj[e[1]].append(e[0]);
    }
    var count: usize = 0;
    for (adj) |*l| {
        std.mem.sort(u32, l.items, {}, std.sort.asc(u32));
        var w: usize = 0;
        for (l.items, 0..) |v, i| {
            if (i == 0 or v != l.items[i - 1]) {
                l.items[w] = v;
                w += 1;
            }
        }
        l.shrinkRetainingCapacity(w);
        if (w > 0) count += 1;
    }
    var n: i32 = 0;
    while (@as(usize, @intCast((n + 1) * (n + 1))) <= count) n += 1;

    var A: u32 = 0;
    for (adj, 0..) |l, i| {
        if (l.items.len == 2) {
            A = @intCast(i);
            break;
        }
    }
    const dA = try bfs(alloc, adj, A);
    var B: u32 = 0;
    for (adj, 0..) |l, i| {
        if (l.items.len == 2 and dA[i] == n - 1) {
            B = @intCast(i);
            break;
        }
    }
    const dB = try bfs(alloc, adj, B);
    const xs = try alloc.alloc(i32, adj.len);
    const ys = try alloc.alloc(i32, adj.len);
    var mid: usize = 0;
    for (adj, 0..) |l, i| {
        if (l.items.len == 0) continue;
        const y = @divExact(dA[i] + dB[i] - (n - 1), 2);
        const x = dA[i] - y;
        xs[i] = x;
        ys[i] = y;
        if (x * 2 == n - 1 and y * 2 == n - 1) mid = i;
    }
    const out = std.io.getStdOut().writer();
    try out.print("{d}\n", .{mid});

    const tg = [3][2]i32{ .{ 47, 30 }, .{ 29, 59 }, .{ 56, 35 } };
    var t: u32 = 0;
    while (t < 8) : (t += 1) {
        const sw = (t & 1) != 0;
        const sx: i32 = if (t & 2 != 0) -1 else 1;
        const sy: i32 = if (t & 4 != 0) -1 else 1;
        var tx: i32 = 0;
        var ty: i32 = 0;
        var ok = true;
        for (0..3) |k| {
            const id = k + 1;
            const u = (if (sw) ys[id] else xs[id]) * sx;
            const v = (if (sw) xs[id] else ys[id]) * sy;
            if (k == 0) {
                tx = tg[0][0] - u;
                ty = tg[0][1] - v;
            } else if (u + tx != tg[k][0] or v + ty != tg[k][1]) ok = false;
        }
        if (ok) {
            const id = 2026;
            const u = (if (sw) ys[id] else xs[id]) * sx + tx;
            const v = (if (sw) xs[id] else ys[id]) * sy + ty;
            try out.print("{d},{d}\n", .{ u, v });
            return;
        }
    }
    try out.print("-\n", .{});
}

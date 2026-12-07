const std = @import("std");

const R = struct {
    n: i128,
    d: i128,
    fn norm(n: i128, d: i128) R {
        var a: i128 = if (n < 0) -n else n;
        var b: i128 = if (d < 0) -d else d;
        while (b != 0) {
            const t = @rem(a, b);
            a = b;
            b = t;
        }
        if (a == 0) return R{ .n = 0, .d = 1 };
        var nn = @divExact(n, a);
        var dd = @divExact(d, a);
        if (dd < 0) {
            nn = -nn;
            dd = -dd;
        }
        return R{ .n = nn, .d = dd };
    }
    fn int(v: i128) R {
        return R{ .n = v, .d = 1 };
    }
    fn add(a: R, b: R) R {
        return norm(a.n * b.d + b.n * a.d, a.d * b.d);
    }
    fn sub(a: R, b: R) R {
        return norm(a.n * b.d - b.n * a.d, a.d * b.d);
    }
    fn mul(a: R, b: R) R {
        return norm(a.n * b.n, a.d * b.d);
    }
    fn div(a: R, b: R) R {
        return norm(a.n * b.d, a.d * b.n);
    }
    fn isZero(a: R) bool {
        return a.n == 0;
    }
};

const Eq = struct {
    ids: [3]usize = .{ 0, 0, 0 },
    co: [3]i64 = .{ 0, 0, 0 },
    cnt: usize = 0,
    cx: i64 = 0,
    cy: i64 = 0,

    fn addTerm(self: *Eq, id: usize, c: i64) void {
        for (0..self.cnt) |i| {
            if (self.ids[i] == id) {
                self.co[i] += c;
                return;
            }
        }
        self.ids[self.cnt] = id;
        self.co[self.cnt] = c;
        self.cnt += 1;
    }
};

const Pair = struct { x: i64, y: i64 };

fn pair(s: []const u8) !Pair {
    var it = std.mem.splitScalar(u8, s, ',');
    const a = it.next().?;
    const b = it.next().?;
    return Pair{ .x = try std.fmt.parseInt(i64, a, 10), .y = try std.fmt.parseInt(i64, b, 10) };
}

fn fmt(w: anytype, x: R, y: R) !void {
    if (x.d == 1 and y.d == 1) {
        try w.print("{d},{d}\n", .{ x.n, y.n });
    } else {
        try w.print("{d}/{d},{d}/{d}\n", .{ x.n, x.d, y.n, y.d });
    }
}

fn getId(m: *std.StringHashMap(usize), nm: *std.ArrayList([]const u8), s: []const u8) !usize {
    if (m.get(s)) |v| return v;
    const id = nm.items.len;
    try nm.append(s);
    try m.put(s, id);
    return id;
}

pub fn main() !void {
    const alloc = std.heap.page_allocator;
    const input = try std.io.getStdIn().readToEndAlloc(alloc, 1 << 28);
    var ids = std.StringHashMap(usize).init(alloc);
    var eqs = std.ArrayList(Eq).init(alloc);
    var names = std.ArrayList([]const u8).init(alloc);

    var li = std.mem.splitScalar(u8, input, '\n');
    while (li.next()) |l| {
        const t = std.mem.trim(u8, l, " \r\t");
        if (t.len == 0) continue;
        var it = std.mem.tokenizeScalar(u8, t, ' ');
        const name = it.next() orelse continue;
        _ = it.next();
        const t2 = it.next() orelse continue;
        var e = Eq{};
        const n = try getId(&ids, &names, name);
        if (std.mem.eql(u8, t2, "at")) {
            const p = try pair(it.next().?);
            e.addTerm(n, 1);
            e.cx = p.x;
            e.cy = p.y;
        } else if (std.mem.eql(u8, t2, "between")) {
            const a = try getId(&ids, &names, it.next().?);
            _ = it.next();
            const b = try getId(&ids, &names, it.next().?);
            e.addTerm(n, 2);
            e.addTerm(a, -1);
            e.addTerm(b, -1);
        } else {
            _ = it.next();
            const src = try getId(&ids, &names, it.next().?);
            const d = try pair(t2);
            e.addTerm(n, 1);
            e.addTerm(src, -1);
            e.cx = d.x;
            e.cy = d.y;
        }
        try eqs.append(e);
    }

    const nv = names.items.len;
    const known = try alloc.alloc(bool, nv);
    @memset(known, false);
    const vx = try alloc.alloc(R, nv);
    const vy = try alloc.alloc(R, nv);

    var round: usize = 0;
    while (round < 2) : (round += 1) {
        var changed = true;
        while (changed) {
            changed = false;
            for (eqs.items) |e| {
                var unk: usize = 0;
                var ui: usize = 0;
                var sx = R.int(e.cx);
                var sy = R.int(e.cy);
                for (0..e.cnt) |i| {
                    if (e.co[i] == 0) continue;
                    if (known[e.ids[i]]) {
                        const cf = R.int(e.co[i]);
                        sx = sx.sub(cf.mul(vx[e.ids[i]]));
                        sy = sy.sub(cf.mul(vy[e.ids[i]]));
                    } else {
                        unk += 1;
                        ui = i;
                    }
                }
                if (unk == 1) {
                    const cf = R.int(e.co[ui]);
                    vx[e.ids[ui]] = sx.div(cf);
                    vy[e.ids[ui]] = sy.div(cf);
                    known[e.ids[ui]] = true;
                    changed = true;
                }
            }
        }
        if (round == 1) break;
        const col = try alloc.alloc(usize, nv);
        var cols = std.ArrayList(usize).init(alloc);
        for (0..nv) |i| {
            if (!known[i]) {
                col[i] = cols.items.len;
                try cols.append(i);
            }
        }
        if (cols.items.len == 0) break;
        const nc = cols.items.len;
        var rows = std.ArrayList([]R).init(alloc);
        for (eqs.items) |e| {
            var any = false;
            for (0..e.cnt) |i| {
                if (e.co[i] != 0 and !known[e.ids[i]]) any = true;
            }
            if (!any) continue;
            const row = try alloc.alloc(R, nc + 2);
            for (row) |*cell| cell.* = R.int(0);
            var sx = R.int(e.cx);
            var sy = R.int(e.cy);
            for (0..e.cnt) |i| {
                if (e.co[i] == 0) continue;
                const id = e.ids[i];
                if (known[id]) {
                    const cf = R.int(e.co[i]);
                    sx = sx.sub(cf.mul(vx[id]));
                    sy = sy.sub(cf.mul(vy[id]));
                } else {
                    row[col[id]] = R.int(e.co[i]);
                }
            }
            row[nc] = sx;
            row[nc + 1] = sy;
            try rows.append(row);
        }
        const pivcol = try alloc.alloc(usize, rows.items.len);
        var rk: usize = 0;
        var cc: usize = 0;
        while (cc < nc and rk < rows.items.len) : (cc += 1) {
            var p: ?usize = null;
            for (rk..rows.items.len) |i| {
                if (!rows.items[i][cc].isZero()) {
                    p = i;
                    break;
                }
            }
            if (p == null) continue;
            std.mem.swap([]R, &rows.items[rk], &rows.items[p.?]);
            const pr = rows.items[rk];
            const pv = pr[cc];
            for (cc..nc + 2) |j| pr[j] = pr[j].div(pv);
            for (0..rows.items.len) |i| {
                if (i == rk) continue;
                const rr = rows.items[i];
                if (rr[cc].isZero()) continue;
                const f = rr[cc];
                for (cc..nc + 2) |j| rr[j] = rr[j].sub(f.mul(pr[j]));
            }
            pivcol[rk] = cc;
            rk += 1;
        }
        for (0..rk) |i| {
            const rr = rows.items[i];
            var single = true;
            for (0..nc) |j| {
                if (j != pivcol[i] and !rr[j].isZero()) {
                    single = false;
                    break;
                }
            }
            if (single) {
                const id = cols.items[pivcol[i]];
                vx[id] = rr[nc];
                vy[id] = rr[nc + 1];
                known[id] = true;
            }
        }
    }

    const out = std.io.getStdOut().writer();
    const names2 = [_][]const u8{ "SHOVEL", "X" };
    for (names2) |nm| {
        if (ids.get(nm)) |id| {
            if (known[id]) {
                try fmt(out, vx[id], vy[id]);
                continue;
            }
        }
        try out.print("0,0\n", .{});
    }
}

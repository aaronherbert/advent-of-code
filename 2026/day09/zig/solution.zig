const std = @import("std");

const A = std.heap.page_allocator;
var gH: usize = 0;
var gW: usize = 0;
var Ntot: u32 = 0;
var obs: []bool = undefined;
var queue: std.ArrayListUnmanaged(u32) = .{};
var finalEs: []u8 = undefined;

const State = struct {
    es: []u8,
    other: []u32,
    plen: []u32,
    closed: bool,
};

fn step(u: usize, d: usize) ?usize {
    const dr = [4]i32{ -1, 0, 1, 0 };
    const dc = [4]i32{ 0, 1, 0, -1 };
    const r: i32 = @intCast(u / gW);
    const c: i32 = @intCast(u % gW);
    const nr = r + dr[d];
    const nc = c + dc[d];
    if (nr < 0 or nc < 0 or nr >= @as(i32, @intCast(gH)) or nc >= @as(i32, @intCast(gW))) return null;
    return @as(usize, @intCast(nr)) * gW + @as(usize, @intCast(nc));
}

fn eid(u: usize, d: usize) ?usize {
    const v = step(u, d) orelse return null;
    return switch (d) {
        0 => v * 2 + 1,
        1 => u * 2,
        2 => u * 2 + 1,
        else => v * 2,
    };
}

fn yesCount(s: *State, u: usize) u32 {
    var y: u32 = 0;
    for (0..4) |d| {
        if (eid(u, d)) |e| {
            if (s.es[e] == 1) y += 1;
        }
    }
    return y;
}

fn setEdge(s: *State, e: usize, val: u8) bool {
    if (s.es[e] != 0) return s.es[e] == val;
    s.es[e] = val;
    const u: usize = e / 2;
    const v: usize = if (e % 2 == 0) u + 1 else u + gW;
    queue.append(A, @intCast(u)) catch unreachable;
    queue.append(A, @intCast(v)) catch unreachable;
    if (val == 1) {
        if (yesCount(s, u) > 2 or yesCount(s, v) > 2) return false;
        const oa = s.other[u];
        const ob = s.other[v];
        if (oa == v) {
            if (s.plen[u] != Ntot) return false;
            s.closed = true;
        } else {
            const nl = s.plen[u] + s.plen[v];
            s.other[oa] = ob;
            s.other[ob] = oa;
            s.plen[oa] = nl;
            s.plen[ob] = nl;
            queue.append(A, oa) catch unreachable;
            queue.append(A, ob) catch unreachable;
        }
    }
    return true;
}

fn propagate(s: *State) bool {
    while (queue.items.len > 0) {
        const u: usize = queue.pop().?;
        if (obs[u]) continue;
        var y: u32 = 0;
        var k: u32 = 0;
        var es: [4]isize = .{ -1, -1, -1, -1 };
        for (0..4) |d| {
            if (eid(u, d)) |e| {
                es[d] = @intCast(e);
                if (s.es[e] == 1) y += 1 else if (s.es[e] == 0) k += 1;
            }
        }
        if (y > 2 or y + k < 2) {
            queue.clearRetainingCapacity();
            return false;
        }
        if (k == 0) continue;
        if (y == 2) {
            for (0..4) |d| {
                if (es[d] >= 0 and s.es[@intCast(es[d])] == 0) {
                    if (!setEdge(s, @intCast(es[d]), 2)) {
                        queue.clearRetainingCapacity();
                        return false;
                    }
                }
            }
        } else if (y + k == 2) {
            for (0..4) |d| {
                if (es[d] >= 0 and s.es[@intCast(es[d])] == 0) {
                    if (!setEdge(s, @intCast(es[d]), 1)) {
                        queue.clearRetainingCapacity();
                        return false;
                    }
                }
            }
        } else if (y == 1) {
            for (0..4) |d| {
                if (es[d] >= 0 and s.es[@intCast(es[d])] == 0) {
                    const b = step(u, d).?;
                    if (yesCount(s, b) == 1 and s.other[u] == b and s.plen[u] < Ntot) {
                        if (!setEdge(s, @intCast(es[d]), 2)) {
                            queue.clearRetainingCapacity();
                            return false;
                        }
                    }
                }
            }
        }
    }
    return true;
}

fn clone(s: *State) !State {
    const n = s.other.len;
    const es = try A.alloc(u8, s.es.len);
    const ot = try A.alloc(u32, n);
    const pl = try A.alloc(u32, n);
    @memcpy(es, s.es);
    @memcpy(ot, s.other);
    @memcpy(pl, s.plen);
    return .{ .es = es, .other = ot, .plen = pl, .closed = s.closed };
}

fn freeState(s: *State) void {
    A.free(s.es);
    A.free(s.other);
    A.free(s.plen);
}

fn solve(s: *State) bool {
    if (!propagate(s)) return false;
    const n = gH * gW;
    var pick: ?usize = null;
    var pick0: ?usize = null;
    for (0..n) |u| {
        if (obs[u]) continue;
        var y: u32 = 0;
        var fe: ?usize = null;
        for (0..4) |d| {
            if (eid(u, d)) |e| {
                if (s.es[e] == 1) y += 1 else if (s.es[e] == 0 and fe == null) fe = e;
            }
        }
        if (fe) |e| {
            if (y == 1) {
                pick = e;
                break;
            } else if (pick0 == null) pick0 = e;
        }
    }
    const e = pick orelse (pick0 orelse {
        if (!s.closed) return false;
        @memcpy(finalEs, s.es);
        return true;
    });
    var c = clone(s) catch return false;
    if (setEdge(&c, e, 1) and solve(&c)) {
        freeState(&c);
        return true;
    }
    queue.clearRetainingCapacity();
    freeState(&c);
    if (!setEdge(s, e, 2)) {
        queue.clearRetainingCapacity();
        return false;
    }
    return solve(s);
}

fn cost(m: u8) u64 {
    return switch (m) {
        5 => 2,
        10 => 3,
        6 => 5,
        12 => 7,
        3 => 11,
        9 => 13,
        else => 0,
    };
}

pub fn main() !void {
    const input = try std.io.getStdIn().readToEndAlloc(A, 1 << 28);
    var lines = std.ArrayListUnmanaged([]const u8){};
    var it = std.mem.splitScalar(u8, input, '\n');
    while (it.next()) |ln| {
        const t = std.mem.trimRight(u8, ln, "\r");
        if (t.len > 0) try lines.append(A, t);
    }
    const H = lines.items.len;
    const W = lines.items[0].len;
    gH = H;
    gW = W;
    const n = H * W;

    const orig = try A.alloc(u8, n);
    const isDot = try A.alloc(bool, n);
    obs = try A.alloc(bool, n);
    for (0..H) |r| for (0..W) |c| {
        const ch = lines.items[r][c];
        const m: u8 = switch (ch) {
            '|' => 5,
            '-' => 10,
            'F' => 6,
            '7' => 12,
            'L' => 3,
            'J' => 9,
            '.' => 15,
            else => 0,
        };
        orig[r * W + c] = m;
        isDot[r * W + c] = ch == '.';
        obs[r * W + c] = ch == '#';
    };

    // Part 1
    const mask = try A.alloc(u8, n);
    @memcpy(mask, orig);
    const known = try A.alloc(bool, n);
    for (0..n) |i| known[i] = !isDot[i];
    var changed = true;
    while (changed) {
        changed = false;
        for (0..n) |i| {
            if (known[i]) continue;
            var nm: u8 = mask[i];
            var forced: u8 = 0;
            for (0..4) |d| {
                const bit: u8 = @as(u8, 1) << @intCast(d);
                if (step(i, d)) |j| {
                    const ob: u8 = @as(u8, 1) << @intCast((d + 2) % 4);
                    if (mask[j] & ob == 0) nm &= ~bit else if (known[j]) forced |= bit;
                } else nm &= ~bit;
            }
            if (@popCount(forced) == 2) nm = forced;
            if (nm != mask[i]) {
                mask[i] = nm;
                changed = true;
            }
            if (@popCount(nm) == 2) {
                known[i] = true;
                changed = true;
            }
        }
    }
    var p1: u64 = 0;
    for (0..H) |r| for (0..W) |c| {
        const i = r * W + c;
        if (known[i]) p1 += cost(mask[i]) * (1 + r + 1000 * c);
    };

    // Part 2
    var cntCells: u32 = 0;
    for (0..n) |i| {
        if (!obs[i]) cntCells += 1;
    }
    Ntot = cntCells;
    var s: State = .{
        .es = try A.alloc(u8, 2 * n),
        .other = try A.alloc(u32, n),
        .plen = try A.alloc(u32, n),
        .closed = false,
    };
    finalEs = try A.alloc(u8, 2 * n);
    @memset(s.es, 2);
    for (0..n) |i| {
        s.other[i] = @intCast(i);
        s.plen[i] = 1;
    }
    for (0..n) |u| {
        if (obs[u]) continue;
        for (1..3) |d| {
            if (step(u, d)) |v| {
                if (!obs[v]) s.es[eid(u, d).?] = 0;
            }
        }
    }
    var ok = true;
    for (0..n) |u| {
        if (obs[u] or isDot[u]) continue;
        for (0..4) |d| {
            const e = eid(u, d) orelse continue;
            if (s.es[e] != 0) continue;
            const want: u8 = if ((orig[u] >> @intCast(d)) & 1 != 0) 1 else 2;
            if (!setEdge(&s, e, want)) ok = false;
        }
    }
    for (0..n) |u| queue.append(A, @intCast(u)) catch unreachable;
    @memset(finalEs, 2);
    if (ok) _ = solve(&s);

    var p2: u64 = 0;
    for (0..H) |r| for (0..W) |c| {
        const u = r * W + c;
        if (obs[u]) continue;
        var m: u8 = 0;
        for (0..4) |d| {
            if (eid(u, d)) |e| {
                if (finalEs[e] == 1) m |= @as(u8, 1) << @intCast(d);
            }
        }
        p2 += cost(m) * (1 + r + 1000 * c);
    };

    const out = std.io.getStdOut().writer();
    try out.print("{d}\n{d}\n", .{ p1, p2 });
}

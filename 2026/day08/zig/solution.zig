const std = @import("std");

fn charAt(seed: []const u8, p0: i64) u8 {
    const len0: i64 = @intCast(seed.len);
    var p = p0;
    while (p > len0) {
        var lo: i64 = 1;
        var hi: i64 = 300_000_000;
        while (lo < hi) {
            const mid = lo + @divFloor(hi - lo, 2);
            if (len0 + @divFloor(mid * (mid + 1), 2) >= p) {
                hi = mid;
            } else {
                lo = mid + 1;
            }
        }
        const n = lo;
        const prev = len0 + @divFloor((n - 1) * n, 2);
        const k = p - prev - 1;
        p = 2 * n - 1 - k;
    }
    return seed[@intCast(p - 1)];
}

pub fn main() !void {
    const alloc = std.heap.page_allocator;
    const input = try std.io.getStdIn().readToEndAlloc(alloc, 1 << 20);
    var vals: [3][]const u8 = undefined;
    var cnt: usize = 0;
    var it = std.mem.splitScalar(u8, input, '\n');
    while (it.next()) |line| {
        var t = std.mem.trim(u8, line, " \r\t");
        if (t.len == 0) continue;
        if (std.mem.indexOfScalar(u8, t, ':')) |i| {
            t = std.mem.trim(u8, t[i + 1 ..], " \r\t");
        }
        if (cnt < 3) {
            vals[cnt] = t;
            cnt += 1;
        }
    }
    const seed = vals[0];
    const start = try std.fmt.parseInt(i64, vals[1], 10);
    const length = try std.fmt.parseInt(usize, vals[2], 10);

    const out = std.io.getStdOut().writer();
    const offsets = [2]i64{ 0, 100000000000000 };
    for (offsets) |off| {
        const buf = try alloc.alloc(u8, length);
        for (0..length) |i| {
            buf[i] = charAt(seed, start + off + @as(i64, @intCast(i)));
        }
        try out.print("{s}\n", .{buf});
    }
}

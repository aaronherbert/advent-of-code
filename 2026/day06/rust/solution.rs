use std::io::Read;
use std::collections::VecDeque;

fn bfs(adj: &Vec<Vec<usize>>, s: usize) -> Vec<i64> {
    let mut d = vec![-1i64; adj.len()];
    d[s] = 0;
    let mut q = VecDeque::new();
    q.push_back(s);
    while let Some(u) = q.pop_front() {
        for &v in &adj[u] {
            if d[v] < 0 {
                d[v] = d[u] + 1;
                q.push_back(v);
            }
        }
    }
    d
}

fn main() {
    let mut s = String::new();
    std::io::stdin().read_to_string(&mut s).unwrap();
    let mut edges = Vec::new();
    let mut mx = 0;
    for line in s.lines() {
        let line = line.trim();
        if line.is_empty() {
            continue;
        }
        let (a, b) = line.split_once('-').unwrap();
        let a: usize = a.trim().parse().unwrap();
        mx = mx.max(a);
        for t in b.split(',') {
            let t: usize = t.trim().parse().unwrap();
            mx = mx.max(t);
            edges.push((a, t));
        }
    }
    let mut adj = vec![Vec::new(); mx + 1];
    for &(a, b) in &edges {
        adj[a].push(b);
        adj[b].push(a);
    }
    let mut present = vec![false; mx + 1];
    for i in 0..=mx {
        adj[i].sort();
        adj[i].dedup();
        if !adj[i].is_empty() {
            present[i] = true;
        }
    }
    let cnt = present.iter().filter(|&&p| p).count();
    let mut n = (cnt as f64).sqrt().round() as i64;
    while n * n > cnt as i64 {
        n -= 1;
    }
    let corners: Vec<usize> = (0..=mx).filter(|&i| present[i] && adj[i].len() == 2).collect();
    let a = corners[0];
    let da = bfs(&adj, a);
    let b = *corners.iter().find(|&&c| da[c] == n - 1).unwrap();
    let db = bfs(&adj, b);
    let mut co = vec![(0i64, 0i64); mx + 1];
    for v in 0..=mx {
        if present[v] {
            let x = (da[v] - db[v] + n - 1) / 2;
            let y = da[v] - x;
            co[v] = (x, y);
        }
    }
    let c = (n - 1) / 2;
    let mid = (0..=mx).find(|&v| present[v] && co[v] == (c, c)).unwrap();
    println!("{}", mid);

    let tg = [(1usize, (47i64, 30i64)), (2, (29, 59)), (3, (56, 35))];
    let tf = |sw: bool, sx: i64, sy: i64, p: (i64, i64)| -> (i64, i64) {
        let (x, y) = if sw { (p.1, p.0) } else { p };
        (x * sx, y * sy)
    };
    for sw in [false, true] {
        for sx in [-1i64, 1] {
            for sy in [-1i64, 1] {
                let l1 = tf(sw, sx, sy, co[1]);
                let off = (tg[0].1 .0 - l1.0, tg[0].1 .1 - l1.1);
                let ok = tg.iter().all(|&(id, t)| {
                    let l = tf(sw, sx, sy, co[id]);
                    (l.0 + off.0, l.1 + off.1) == t
                });
                if ok {
                    let l = tf(sw, sx, sy, co[2026]);
                    println!("{},{}", l.0 + off.0, l.1 + off.1);
                    return;
                }
            }
        }
    }
    println!("-");
}

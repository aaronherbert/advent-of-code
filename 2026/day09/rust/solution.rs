use std::collections::VecDeque;
use std::io::Read;

const NONE: usize = usize::MAX;
const MASKS: [u16; 7] = [0, 3, 5, 6, 9, 10, 12];

fn info(s: u16, d: usize) -> (bool, bool) {
    let mut c = false;
    let mut n = false;
    for &m in MASKS.iter() {
        if (s >> m) & 1 == 1 {
            if (m >> d) & 1 == 1 {
                c = true;
            } else {
                n = true;
            }
        }
    }
    (c, n)
}

fn revise(cand: &Vec<u16>, nb: &Vec<[usize; 4]>, i: usize) -> u16 {
    let s = cand[i];
    let mut ns = 0u16;
    for &m in MASKS.iter() {
        if (s >> m) & 1 == 0 {
            continue;
        }
        let mut ok = true;
        for d in 0..4 {
            let j = nb[i][d];
            let (c, n) = if j == NONE { (false, true) } else { info(cand[j], (d + 2) % 4) };
            if (m >> d) & 1 == 1 {
                if !c {
                    ok = false;
                    break;
                }
            } else if !n {
                ok = false;
                break;
            }
        }
        if ok {
            ns |= 1 << m;
        }
    }
    ns
}

fn defmask(s: u16) -> u16 {
    let mut a = 15u16;
    for &m in MASKS.iter() {
        if (s >> m) & 1 == 1 {
            a &= m;
        }
    }
    a
}

fn cycle_rule(cand: &mut Vec<u16>, nb: &Vec<[usize; 4]>, t: usize, out: &mut Vec<usize>) -> bool {
    let n = cand.len();
    let dm: Vec<u16> = cand.iter().map(|&s| if s == 1 { 0 } else { defmask(s) }).collect();
    let mut vis = vec![false; n];
    for i in 0..n {
        if cand[i] == 1 || vis[i] || dm[i].count_ones() != 1 {
            continue;
        }
        vis[i] = true;
        let d = dm[i].trailing_zeros() as usize;
        let mut cur = nb[i][d];
        let mut came = (d + 2) % 4;
        let mut len = 2;
        loop {
            vis[cur] = true;
            if dm[cur].count_ones() == 2 {
                let nd = (dm[cur] & !(1 << came)).trailing_zeros() as usize;
                cur = nb[cur][nd];
                came = (nd + 2) % 4;
                len += 1;
            } else {
                break;
            }
        }
        if len < t {
            let end = cur;
            for d in 0..4 {
                if (dm[i] >> d) & 1 == 0 && nb[i][d] == end {
                    let mut ns = 0u16;
                    for &m in MASKS.iter() {
                        if (cand[i] >> m) & 1 == 1 && (m >> d) & 1 == 0 {
                            ns |= 1 << m;
                        }
                    }
                    if ns != cand[i] {
                        cand[i] = ns;
                        out.push(i);
                    }
                    if ns == 0 {
                        return false;
                    }
                }
            }
        }
    }
    for i in 0..n {
        if cand[i] == 1 || vis[i] || dm[i].count_ones() != 2 {
            continue;
        }
        let mut cnt = 0;
        let mut cur = i;
        let mut came = 4usize;
        loop {
            vis[cur] = true;
            cnt += 1;
            let mut mm = dm[cur];
            if came < 4 {
                mm &= !(1 << came);
            }
            let nd = mm.trailing_zeros() as usize;
            cur = nb[cur][nd];
            came = (nd + 2) % 4;
            if cur == i {
                break;
            }
        }
        if cnt < t {
            return false;
        }
    }
    true
}

fn propagate(cand: &mut Vec<u16>, seeds: Vec<usize>, nb: &Vec<[usize; 4]>, t: usize, cyc: bool) -> bool {
    let n = cand.len();
    let mut q = VecDeque::new();
    let mut inq = vec![false; n];
    for s in seeds {
        if !inq[s] {
            inq[s] = true;
            q.push_back(s);
        }
        for d in 0..4 {
            let j = nb[s][d];
            if j != NONE && !inq[j] {
                inq[j] = true;
                q.push_back(j);
            }
        }
    }
    loop {
        while let Some(i) = q.pop_front() {
            inq[i] = false;
            let ns = revise(cand, nb, i);
            if ns == 0 {
                return false;
            }
            if ns != cand[i] {
                cand[i] = ns;
                for d in 0..4 {
                    let j = nb[i][d];
                    if j != NONE && !inq[j] {
                        inq[j] = true;
                        q.push_back(j);
                    }
                }
                if !inq[i] {
                    inq[i] = true;
                    q.push_back(i);
                }
            }
        }
        if !cyc {
            return true;
        }
        let mut out = Vec::new();
        if !cycle_rule(cand, nb, t, &mut out) {
            return false;
        }
        if out.is_empty() {
            return true;
        }
        for i in out {
            if !inq[i] {
                inq[i] = true;
                q.push_back(i);
            }
            for d in 0..4 {
                let j = nb[i][d];
                if j != NONE && !inq[j] {
                    inq[j] = true;
                    q.push_back(j);
                }
            }
        }
    }
}

fn search(cand: Vec<u16>, nb: &Vec<[usize; 4]>, t: usize) -> Option<Vec<u16>> {
    let mut best = NONE;
    let mut bc = 100;
    for i in 0..cand.len() {
        let c = cand[i].count_ones();
        if c > 1 && c < bc {
            bc = c;
            best = i;
        }
    }
    if best == NONE {
        return Some(cand);
    }
    for &m in MASKS.iter() {
        if (cand[best] >> m) & 1 == 1 {
            let mut c2 = cand.clone();
            c2[best] = 1 << m;
            if propagate(&mut c2, vec![best], nb, t, true) {
                if let Some(r) = search(c2, nb, t) {
                    return Some(r);
                }
            }
        }
    }
    None
}

fn weight(m: u16) -> u64 {
    match m {
        5 => 2,
        10 => 3,
        6 => 5,
        12 => 7,
        3 => 11,
        9 => 13,
        _ => 0,
    }
}

fn total(cand: &Vec<u16>, h: usize, w: usize) -> u64 {
    let mut s = 0;
    for r in 0..h {
        for c in 0..w {
            let set = cand[r * w + c];
            if set.count_ones() == 1 {
                let m = set.trailing_zeros() as u16;
                s += weight(m) * (1 + r as u64 + 1000 * c as u64);
            }
        }
    }
    s
}

fn main() {
    let mut inp = String::new();
    std::io::stdin().read_to_string(&mut inp).unwrap();
    let grid: Vec<&[u8]> = inp.lines().filter(|l| !l.is_empty()).map(|l| l.as_bytes()).collect();
    let h = grid.len();
    let w = grid[0].len();
    let dots: u16 = (1 << 3) | (1 << 5) | (1 << 6) | (1 << 9) | (1 << 10) | (1 << 12);
    let mut cand = vec![0u16; h * w];
    for r in 0..h {
        for c in 0..w {
            cand[r * w + c] = match grid[r][c] {
                b'#' => 1,
                b'|' => 1 << 5,
                b'-' => 1 << 10,
                b'F' => 1 << 6,
                b'7' => 1 << 12,
                b'L' => 1 << 3,
                b'J' => 1 << 9,
                _ => dots,
            };
        }
    }
    let mut nb = vec![[NONE; 4]; h * w];
    for r in 0..h {
        for c in 0..w {
            let i = r * w + c;
            if r > 0 {
                nb[i][0] = i - w;
            }
            if c + 1 < w {
                nb[i][1] = i + 1;
            }
            if r + 1 < h {
                nb[i][2] = i + w;
            }
            if c > 0 {
                nb[i][3] = i - 1;
            }
        }
    }
    let t = cand.iter().filter(|&&s| s != 1).count();
    let all: Vec<usize> = (0..h * w).collect();
    propagate(&mut cand, all, &nb, t, false);
    println!("{}", total(&cand, h, w));
    let mut c2 = cand.clone();
    let all: Vec<usize> = (0..h * w).collect();
    let ans = if propagate(&mut c2, all, &nb, t, true) {
        search(c2, &nb, t)
    } else {
        None
    };
    match ans {
        Some(r) => println!("{}", total(&r, h, w)),
        None => println!("-"),
    }
}

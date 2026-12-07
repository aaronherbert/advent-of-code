use std::collections::HashMap;
use std::io::Read;

const S: i128 = 1 << 30;
type V = (i128, i128);

struct Dsu {
    p: Vec<usize>,
    o: Vec<V>,
}

impl Dsu {
    fn find(&self, mut x: usize) -> (usize, V) {
        let mut off = (0, 0);
        while self.p[x] != x {
            off = (off.0 + self.o[x].0, off.1 + self.o[x].1);
            x = self.p[x];
        }
        (x, off)
    }
    fn union(&mut self, a: usize, b: usize, d: V) -> bool {
        let (ra, oa) = self.find(a);
        let (rb, ob) = self.find(b);
        if ra == rb {
            return false;
        }
        self.p[rb] = ra;
        self.o[rb] = (oa.0 + d.0 - ob.0, oa.1 + d.1 - ob.1);
        true
    }
}

fn pair(s: &str) -> V {
    let mut it = s.split(',');
    let a: i128 = it.next().unwrap().trim().parse().unwrap();
    let b: i128 = it.next().unwrap().trim().parse().unwrap();
    (a * S, b * S)
}

fn main() {
    let mut inp = String::new();
    std::io::stdin().read_to_string(&mut inp).unwrap();
    let mut ids: HashMap<String, usize> = HashMap::new();
    ids.insert("#ORIGIN".to_string(), 0);
    fn get(s: &str, ids: &mut HashMap<String, usize>) -> usize {
        let n = ids.len();
        *ids.entry(s.to_string()).or_insert(n)
    }
    let mut ats: Vec<(usize, V)> = Vec::new();
    let mut froms: Vec<(usize, usize, V)> = Vec::new();
    let mut rules: Vec<(usize, usize, usize)> = Vec::new();
    for line in inp.lines() {
        let w: Vec<&str> = line.split_whitespace().collect();
        if w.len() < 3 || w[1] != "is" {
            continue;
        }
        let name = get(w[0], &mut ids);
        if w[2] == "at" && w.len() >= 4 {
            ats.push((name, pair(w[3])));
        } else if w[2] == "between" && w.len() >= 6 {
            let a = get(w[3], &mut ids);
            let b = get(w[5], &mut ids);
            rules.push((name, a, b));
        } else if w.len() >= 5 && w[3] == "from" {
            let o = get(w[4], &mut ids);
            froms.push((o, name, pair(w[2])));
        }
    }
    let n = ids.len();
    let mut d = Dsu { p: (0..n).collect(), o: vec![(0, 0); n] };
    for (a, v) in ats {
        d.union(0, a, v);
    }
    for (o, nm, v) in froms {
        d.union(o, nm, v);
    }
    // roots
    let mut ridx = vec![usize::MAX; n];
    let mut m = 0;
    for i in 0..n {
        if d.p[i] == i {
            ridx[i] = m;
            m += 1;
        }
    }
    let sf = S as f64;
    let mut rows: Vec<Vec<f64>> = Vec::new();
    for &(z, a, b) in &rules {
        let (rz, oz) = d.find(z);
        let (ra, oa) = d.find(a);
        let (rb, ob) = d.find(b);
        let mut row = vec![0.0f64; m + 2];
        row[ridx[ra]] += 1.0;
        row[ridx[rb]] += 1.0;
        row[ridx[rz]] -= 2.0;
        row[m] = -((oa.0 + ob.0 - 2 * oz.0) as f64) / sf;
        row[m + 1] = -((oa.1 + ob.1 - 2 * oz.1) as f64) / sf;
        rows.push(row);
    }
    {
        // origin node 0 is at 0 : R0 + off0 = 0, off0 = 0 for root of 0
        let (r0, o0) = d.find(0);
        let mut row = vec![0.0f64; m + 2];
        row[ridx[r0]] = 1.0;
        row[m] = -(o0.0 as f64) / sf;
        row[m + 1] = -(o0.1 as f64) / sf;
        rows.push(row);
    }
    let nr = rows.len();
    let mut prow: Vec<Option<usize>> = vec![None; m];
    let mut next = 0;
    for col in 0..m {
        if next >= nr {
            break;
        }
        let mut best = next;
        let mut bv = 0.0;
        for r in next..nr {
            if rows[r][col].abs() > bv {
                bv = rows[r][col].abs();
                best = r;
            }
        }
        if bv < 1e-9 {
            continue;
        }
        rows.swap(next, best);
        let pv = rows[next][col];
        for c in 0..m + 2 {
            rows[next][c] /= pv;
        }
        let pr = rows[next].clone();
        for r in 0..nr {
            if r != next {
                let f = rows[r][col];
                if f != 0.0 {
                    for c in 0..m + 2 {
                        rows[r][c] -= f * pr[c];
                    }
                }
            }
        }
        prow[col] = Some(next);
        next += 1;
    }
    for nm in ["SHOVEL", "X"] {
        let mut out = "-".to_string();
        if let Some(&i) = ids.get(nm) {
            let (r, off) = d.find(i);
            let c = ridx[r];
            if let Some(pr) = prow[c] {
                let mut ok = true;
                for k in 0..m {
                    if k != c && prow[k].is_none() && rows[pr][k].abs() > 1e-9 {
                        ok = false;
                        break;
                    }
                }
                if ok {
                    let x = rows[pr][m] + off.0 as f64 / sf;
                    let y = rows[pr][m + 1] + off.1 as f64 / sf;
                    out = format!("{},{}", x.round() as i64, y.round() as i64);
                }
            }
        }
        println!("{}", out);
    }
}

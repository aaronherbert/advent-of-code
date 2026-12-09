use std::io::Read;

fn resolve(seed: &[u8], mut p: u64) -> u8 {
    let s = seed.len() as u64;
    loop {
        if p <= s {
            return seed[(p - 1) as usize];
        }
        let need = p - s;
        // smallest n with n(n+1)/2 >= need
        let mut n = (((8.0 * need as f64 + 1.0).sqrt() - 1.0) / 2.0) as u64;
        while n * (n + 1) / 2 < need {
            n += 1;
        }
        while n > 1 && (n - 1) * n / 2 >= need {
            n -= 1;
        }
        let prev = s + n * (n - 1) / 2;
        let j = p - prev;
        p = 2 * n - j;
    }
}

fn main() {
    let mut inp = String::new();
    std::io::stdin().read_to_string(&mut inp).unwrap();
    let vals: Vec<&str> = inp
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|l| l.rsplit(':').next().unwrap().trim())
        .collect();
    let seed = vals[0].as_bytes();
    let start: u64 = vals[1].parse().unwrap();
    let len: u64 = vals[2].parse().unwrap();
    for off in [0u64, 100000000000000u64] {
        let mut out = String::new();
        for i in 0..len {
            out.push(resolve(seed, start + off + i) as char);
        }
        println!("{}", out);
    }
}

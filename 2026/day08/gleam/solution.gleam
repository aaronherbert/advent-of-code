import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

@external(erlang, "aoc_stdin", "read_all")
fn read_all() -> String

fn val(line: String) -> String {
  case string.split_once(line, ":") {
    Ok(#(_, v)) -> string.trim(v)
    Error(_) -> string.trim(line)
  }
}

fn total(n: Int, g: Int) -> Int {
  n + g * { g + 1 } / 2
}

fn up(n: Int, p: Int, g: Int) -> Int {
  case total(n, g) < p {
    True -> up(n, p, g + 1)
    False -> g
  }
}

fn down(n: Int, p: Int, g: Int) -> Int {
  case g > 1 && total(n, g - 1) >= p {
    True -> down(n, p, g - 1)
    False -> g
  }
}

fn letter(p: Int, n: Int, seed: String) -> String {
  case p <= n {
    True -> string.slice(seed, p - 1, 1)
    False -> {
      let s =
        float.square_root(int.to_float(8 * { p - n } + 1))
        |> result.unwrap(1.0)
      let g0 = int.max(1, float.truncate(s -. 1.0) / 2)
      let g = up(n, p, g0) |> down(n, p, _)
      let prev = total(n, g - 1)
      let k = p - prev
      letter(2 * g - k, n, seed)
    }
  }
}

fn build(i: Int, start: Int, n: Int, seed: String, acc: List(String)) {
  case i < 0 {
    True -> acc
    False -> build(i - 1, start, n, seed, [letter(start + i, n, seed), ..acc])
  }
}

fn word(start: Int, len: Int, n: Int, seed: String) -> String {
  build(len - 1, start, n, seed, [])
  |> list.fold("", fn(a, b) { a <> b })
}

pub fn main() -> Nil {
  let lines =
    read_all()
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(l) { l != "" })
  case lines {
    [a, b, c, ..] -> {
      let seed = val(a)
      let start = int.parse(val(b)) |> result.unwrap(1)
      let len = int.parse(val(c)) |> result.unwrap(0)
      let n = string.length(seed)
      io.println(word(start, len, n, seed))
      io.println(word(start + 100_000_000_000_000, len, n, seed))
    }
    _ -> Nil
  }
}

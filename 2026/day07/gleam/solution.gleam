import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

@external(erlang, "aoc_stdin", "read_all")
fn read_all() -> String

type Rule {
  At(String, Int, Int)
  Off(String, Int, Int, String)
  Mid(String, String, String)
}

fn pi(s: String) -> Int {
  string.replace(s, "+", "")
  |> int.parse
  |> result.unwrap(0)
}

fn pair(s: String) -> #(Int, Int) {
  case string.split(s, ",") {
    [a, b] -> #(pi(a), pi(b))
    _ -> #(0, 0)
  }
}

fn parse(line: String) -> Result(Rule, Nil) {
  case string.split(string.trim(line), " ") {
    [n, "is", "at", p] -> {
      let #(x, y) = pair(p)
      Ok(At(n, x, y))
    }
    [n, "is", "between", a, "and", b] -> Ok(Mid(n, a, b))
    [n, "is", d, "from", m] -> {
      let #(x, y) = pair(d)
      Ok(Off(n, x, y, m))
    }
    _ -> Error(Nil)
  }
}

fn try_rule(
  rule: Rule,
  known: Dict(String, #(Int, Int)),
) -> Result(#(String, #(Int, Int)), Nil) {
  case rule {
    At(n, x, y) -> Ok(#(n, #(x, y)))
    Off(n, dx, dy, m) ->
      case dict.get(known, m) {
        Ok(#(x, y)) -> Ok(#(n, #(x + dx, y + dy)))
        Error(_) -> Error(Nil)
      }
    Mid(n, a, b) ->
      case dict.get(known, a), dict.get(known, b) {
        Ok(#(x1, y1)), Ok(#(x2, y2)) ->
          Ok(#(n, #({ x1 + x2 } / 2, { y1 + y2 } / 2)))
        _, _ -> Error(Nil)
      }
  }
}

fn solve(rules: List(Rule), known: Dict(String, #(Int, Int))) {
  let #(known2, rest) =
    list.fold(rules, #(known, []), fn(acc, r) {
      let #(k, rem) = acc
      case try_rule(r, k) {
        Ok(#(n, p)) -> #(dict.insert(k, n, p), rem)
        Error(_) -> #(k, [r, ..rem])
      }
    })
  case list.length(rest) == list.length(rules) {
    True -> known2
    False -> solve(rest, known2)
  }
}

fn show(known: Dict(String, #(Int, Int)), name: String) -> String {
  case dict.get(known, name) {
    Ok(#(x, y)) -> int.to_string(x) <> "," <> int.to_string(y)
    Error(_) -> "?"
  }
}

pub fn main() -> Nil {
  let rules =
    read_all()
    |> string.split("\n")
    |> list.filter_map(parse)
  let known = solve(rules, dict.new())
  io.println(show(known, "SHOVEL"))
  io.println(show(known, "X"))
}

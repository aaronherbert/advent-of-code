import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string

@external(erlang, "aoc_stdin", "read_all")
fn read_all() -> String

fn add_edge(adj: Dict(Int, Set(Int)), a: Int, b: Int) -> Dict(Int, Set(Int)) {
  dict.upsert(adj, a, fn(o) {
    case o {
      Some(s) -> set.insert(s, b)
      None -> set.from_list([b])
    }
  })
}

fn bfs(
  adj: Dict(Int, Set(Int)),
  frontier: List(Int),
  dist: Dict(Int, Int),
  d: Int,
) -> Dict(Int, Int) {
  case frontier {
    [] -> dist
    _ -> {
      let #(nd, next) =
        list.fold(frontier, #(dist, []), fn(acc, v) {
          let neigh = case dict.get(adj, v) {
            Ok(s) -> set.to_list(s)
            Error(_) -> []
          }
          list.fold(neigh, acc, fn(a, u) {
            let #(dd, nx) = a
            case dict.has_key(dd, u) {
              True -> a
              False -> #(dict.insert(dd, u, d + 1), [u, ..nx])
            }
          })
        })
      bfs(adj, next, nd, d + 1)
    }
  }
}

fn dist_from(adj: Dict(Int, Set(Int)), s: Int) -> Dict(Int, Int) {
  bfs(adj, [s], dict.from_list([#(s, 0)]), 0)
}

pub fn main() -> Nil {
  let adj =
    read_all()
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(l) { l != "" })
    |> list.fold(dict.new(), fn(adj, line) {
      case string.split_once(line, "-") {
        Ok(#(a, rest)) -> {
          let assert Ok(ai) = int.parse(a)
          list.fold(string.split(rest, ","), adj, fn(m, t) {
            let assert Ok(ti) = int.parse(string.trim(t))
            add_edge(add_edge(m, ai, ti), ti, ai)
          })
        }
        Error(_) -> adj
      }
    })
  let total = dict.size(adj)
  let n = int.square_root(total) |> result.unwrap(0.0) |> float.round
  let corners =
    dict.to_list(adj)
    |> list.filter(fn(p) { set.size(p.1) == 2 })
    |> list.map(fn(p) { p.0 })
    |> list.sort(int.compare)
  let assert [a, ..] = corners
  let da = dist_from(adj, a)
  let assert Ok(b) =
    list.find(corners, fn(c) { dict.get(da, c) == Ok(n - 1) })
  let db = dist_from(adj, b)
  let coords =
    dict.map_values(da, fn(v, dav) {
      let dbv = dict.get(db, v) |> result.unwrap(0)
      #({ dav - dbv + n - 1 } / 2, { dav + dbv - { n - 1 } } / 2)
    })
  let m = { n - 1 } / 2
  let p1 =
    dict.to_list(coords)
    |> list.find(fn(p) { p.1 == #(m, m) })
    |> result.map(fn(p) { p.0 })
    |> result.unwrap(0)
  let get = fn(i) {
    let assert Ok(c) = dict.get(coords, i)
    c
  }
  let q1 = get(1)
  let q2 = get(2)
  let q3 = get(3)
  let q = get(2026)
  let ts = [
    #(1, 0, 0, 1),
    #(1, 0, 0, -1),
    #(-1, 0, 0, 1),
    #(-1, 0, 0, -1),
    #(0, 1, 1, 0),
    #(0, 1, -1, 0),
    #(0, -1, 1, 0),
    #(0, -1, -1, 0),
  ]
  let apply = fn(t: #(Int, Int, Int, Int), p: #(Int, Int)) {
    #(t.0 * p.0 + t.1 * p.1, t.2 * p.0 + t.3 * p.1)
  }
  let res =
    list.find_map(ts, fn(t) {
      let r1 = apply(t, q1)
      let tx = 47 - r1.0
      let ty = 30 - r1.1
      let f = fn(p) {
        let r = apply(t, p)
        #(r.0 + tx, r.1 + ty)
      }
      case f(q2) == #(29, 59) && f(q3) == #(56, 35) {
        True -> Ok(f(q))
        False -> Error(Nil)
      }
    })
  let #(x, y) = result.unwrap(res, #(0, 0))
  io.println(int.to_string(p1))
  io.println(int.to_string(x) <> "," <> int.to_string(y))
}

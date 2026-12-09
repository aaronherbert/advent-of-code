import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

@external(erlang, "aoc_stdin", "read_all")
fn read_all() -> String

type St {
  St(e: Dict(Int, Int), ends: Dict(Int, Int), ones: Int)
}

type Ctx {
  Ctx(adj: Dict(Int, List(#(Int, Int, Int))), n: Int, w: Int, cyc: Bool)
}

fn other(ends: Dict(Int, Int), x: Int) -> Int {
  case dict.get(ends, x) {
    Ok(v) -> v
    Error(_) -> x
  }
}

fn one(ctx: Ctx, st: St, edge: Int, a: Int, b: Int) {
  let e = dict.insert(st.e, edge, 1)
  let ones = st.ones + 1
  case ctx.cyc {
    False -> Ok(#(St(e, st.ends, ones), [a, b]))
    True -> {
      let ea = other(st.ends, a)
      let eb = other(st.ends, b)
      case ea == b {
        True ->
          case ones == ctx.n {
            True -> Ok(#(St(e, st.ends, ones), [a, b]))
            False -> Error(Nil)
          }
        False -> {
          let ends =
            st.ends |> dict.insert(ea, eb) |> dict.insert(eb, ea)
          let st2 = St(e, ends, ones)
          let adjs = dict.get(ctx.adj, ea) |> result.unwrap([])
          let found = case ones == ctx.n - 1 {
            True -> Error(Nil)
            False ->
              list.find(adjs, fn(t) {
                let #(ed, nb, _) = t
                nb == eb && result.is_error(dict.get(e, ed))
              })
          }
          case found {
            Ok(#(ed, _, _)) ->
              Ok(#(St(..st2, e: dict.insert(e, ed, 0)), [a, b, ea, eb]))
            Error(_) -> Ok(#(st2, [a, b]))
          }
        }
      }
    }
  }
}

fn assign(ctx: Ctx, st: St, edge: Int, a: Int, b: Int, val: Int) {
  case dict.get(st.e, edge) {
    Ok(v) ->
      case v == val {
        True -> Ok(#(st, []))
        False -> Error(Nil)
      }
    Error(_) ->
      case val {
        0 -> Ok(#(St(..st, e: dict.insert(st.e, edge, 0)), [a, b]))
        _ -> one(ctx, st, edge, a, b)
      }
  }
}

fn info(ctx: Ctx, st: St, c: Int) {
  let adjs = dict.get(ctx.adj, c) |> result.unwrap([])
  let n1 =
    list.count(adjs, fn(t) { dict.get(st.e, t.0) == Ok(1) })
  let unk = list.filter(adjs, fn(t) { result.is_error(dict.get(st.e, t.0)) })
  #(n1, unk)
}

fn set_all(ctx: Ctx, st: St, c: Int, unk: List(#(Int, Int, Int)), val: Int, rest: List(Int)) {
  use #(s, q) <- result.try(
    list.try_fold(unk, #(st, rest), fn(acc, ent) {
      let #(edge, nb, _) = ent
      use #(s, q) <- result.try(assign(ctx, acc.0, edge, c, nb, val))
      Ok(#(s, list.append(q, acc.1)))
    }),
  )
  propagate(ctx, s, q)
}

fn propagate(ctx: Ctx, st: St, queue: List(Int)) -> Result(St, Nil) {
  case queue {
    [] -> Ok(st)
    [c, ..rest] -> {
      let #(n1, unk) = info(ctx, st, c)
      let nu = list.length(unk)
      case n1 > 2 {
        True -> Error(Nil)
        False ->
          case n1 == 2 && nu > 0 {
            True -> set_all(ctx, st, c, unk, 0, rest)
            False ->
              case n1 + nu < 2 {
                True -> Error(Nil)
                False ->
                  case n1 + nu == 2 && nu > 0 {
                    True -> set_all(ctx, st, c, unk, 1, rest)
                    False -> propagate(ctx, st, rest)
                  }
              }
          }
      }
    }
  }
}

fn dirs(ch: String) -> List(Int) {
  case ch {
    "|" -> [0, 1]
    "-" -> [2, 3]
    "F" -> [1, 3]
    "7" -> [1, 2]
    "L" -> [0, 3]
    "J" -> [0, 2]
    _ -> []
  }
}

fn init(ctx: Ctx, open: List(#(Int, String))) -> Result(St, Nil) {
  let known = list.filter(open, fn(t) { t.1 != "." })
  use #(st, q) <- result.try(
    list.try_fold(known, #(St(dict.new(), dict.new(), 0), []), fn(acc, t) {
      let #(id, ch) = t
      let ds = dirs(ch)
      let adjs = dict.get(ctx.adj, id) |> result.unwrap([])
      list.try_fold(adjs, acc, fn(acc2, ent) {
        let #(edge, nb, d) = ent
        let val = case list.contains(ds, d) {
          True -> 1
          False -> 0
        }
        use #(s, q) <- result.try(assign(ctx, acc2.0, edge, id, nb, val))
        Ok(#(s, list.append(q, acc2.1)))
      })
    }),
  )
  propagate(ctx, st, list.append(q, list.map(open, fn(t) { t.0 })))
}

fn total(ctx: Ctx, st: St, open: List(#(Int, String))) -> Int {
  list.fold(open, 0, fn(acc, t) {
    let id = t.0
    let adjs = dict.get(ctx.adj, id) |> result.unwrap([])
    let ds =
      adjs
      |> list.filter(fn(x) { dict.get(st.e, x.0) == Ok(1) })
      |> list.map(fn(x) { x.2 })
      |> list.sort(int.compare)
    let base = case ds {
      [0, 1] -> 2
      [2, 3] -> 3
      [1, 3] -> 5
      [1, 2] -> 7
      [0, 3] -> 11
      [0, 2] -> 13
      _ -> 0
    }
    let r = id / ctx.w
    let c = id % ctx.w
    acc + base * { 1 + r + 1000 * c }
  })
}

fn choose(ctx: Ctx, st: St, cells: List(Int)) {
  let pick = fn(want_one: Bool) {
    list.find_map(cells, fn(c) {
      let #(n1, unk) = info(ctx, st, c)
      case unk {
        [first, ..] ->
          case !want_one || n1 == 1 {
            True -> Ok(#(c, first))
            False -> Error(Nil)
          }
        [] -> Error(Nil)
      }
    })
  }
  case pick(True) {
    Ok(x) -> Ok(x)
    Error(_) -> pick(False)
  }
}

fn solve(ctx: Ctx, st: St, cells: List(Int)) -> Result(St, Nil) {
  case st.ones == ctx.n {
    True -> Ok(st)
    False ->
      case choose(ctx, st, cells) {
        Error(_) -> Error(Nil)
        Ok(#(c, #(edge, nb, _))) -> {
          let try_val = fn(val: Int) {
            use #(s, q) <- result.try(assign(ctx, st, edge, c, nb, val))
            use s2 <- result.try(propagate(ctx, s, q))
            solve(ctx, s2, cells)
          }
          case try_val(1) {
            Ok(s) -> Ok(s)
            Error(_) -> try_val(0)
          }
        }
      }
  }
}

pub fn main() -> Nil {
  let lines =
    read_all()
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(l) { l != "" })
  let h = list.length(lines)
  let w = case lines {
    [f, ..] -> string.length(f)
    [] -> 0
  }
  let open =
    lines
    |> list.index_map(fn(line, r) {
      string.to_graphemes(line)
      |> list.index_map(fn(ch, c) { #(r * w + c, ch) })
    })
    |> list.flatten
    |> list.filter(fn(t) { t.1 != "#" })
  let openset = dict.from_list(open)
  let adj =
    list.map(open, fn(t) {
      let id = t.0
      let r = id / w
      let c = id % w
      let cands = [
        #(r > 0, id - w, 2 * { id - w } + 1, 0),
        #(r < h - 1, id + w, 2 * id + 1, 1),
        #(c > 0, id - 1, 2 * { id - 1 }, 2),
        #(c < w - 1, id + 1, 2 * id, 3),
      ]
      let es =
        list.filter_map(cands, fn(x) {
          case x.0 && dict.has_key(openset, x.1) {
            True -> Ok(#(x.2, x.1, x.3))
            False -> Error(Nil)
          }
        })
      #(id, es)
    })
    |> dict.from_list
  let n = list.length(open)
  let ctx1 = Ctx(adj, n, w, False)
  let ctx2 = Ctx(adj, n, w, True)
  let p1 = case init(ctx1, open) {
    Ok(st) -> int.to_string(total(ctx1, st, open))
    Error(_) -> "0"
  }
  let p2 = case init(ctx2, open) {
    Ok(st) ->
      case solve(ctx2, st, list.map(open, fn(t) { t.0 })) {
        Ok(s) -> int.to_string(total(ctx2, s, open))
        Error(_) -> "0"
      }
    Error(_) -> "0"
  }
  io.println(p1)
  io.println(p2)
}

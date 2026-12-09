defmodule D do
  def nb(p, w, h) do
    r = div(p, w)
    c = rem(p, w)
    l = if c > 0, do: [{:l, 2 * (p - 1), p - 1}], else: []
    l = if c < w - 1, do: [{:r, 2 * p, p + 1} | l], else: l
    l = if r > 0, do: [{:u, 2 * (p - w) + 1, p - w} | l], else: l
    if r < h - 1, do: [{:d, 2 * p + 1, p + w} | l], else: l
  end

  def set_edge(s, key, u, v, q) do
    case Map.get(s.e, key, :unk) do
      :set ->
        {s, q}

      :off ->
        throw(:fail)

      :unk ->
        du = Map.get(s.d, u, 0) + 1
        dv = Map.get(s.d, v, 0) + 1
        if du > 2 or dv > 2, do: throw(:fail)
        d = s.d |> Map.put(u, du) |> Map.put(v, dv)
        s = %{s | e: Map.put(s.e, key, :set), d: d}
        q = [u, v | q]
        if s.cyc, do: join(s, u, v, q), else: {s, q}
    end
  end

  defp join(s, u, v, q) do
    {a, la} = Map.get(s.o, u, {u, 0})
    {b, lb} = Map.get(s.o, v, {v, 0})

    if a == v do
      if la + 1 == s.n, do: {s, q}, else: throw(:fail)
    else
      len = la + lb + 1
      o = s.o |> Map.put(a, {b, len}) |> Map.put(b, {a, len})
      s = %{s | o: o}

      if len + 1 != s.n do
        Enum.reduce(nb(a, s.w, s.h), {s, q}, fn {_, key, x}, {s2, q2} ->
          if x == b and Map.get(s2.e, key, :unk) == :unk do
            set_off(s2, key, a, b, q2)
          else
            {s2, q2}
          end
        end)
      else
        {s, q}
      end
    end
  end

  def set_off(s, key, u, v, q) do
    case Map.get(s.e, key, :unk) do
      :off -> {s, q}
      :set -> throw(:fail)
      :unk -> {%{s | e: Map.put(s.e, key, :off)}, [u, v | q]}
    end
  end

  def run(s, []), do: s

  def run(s, [p | q]) do
    nbs = nb(p, s.w, s.h)
    sets = Enum.count(nbs, fn {_, k, _} -> Map.get(s.e, k, :unk) == :set end)
    unks = for {_, k, x} <- nbs, Map.get(s.e, k, :unk) == :unk, do: {k, x}
    nu = length(unks)

    cond do
      sets > 2 ->
        throw(:fail)

      sets == 2 ->
        {s2, q2} = Enum.reduce(unks, {s, q}, fn {k, x}, {a, b} -> set_off(a, k, p, x, b) end)
        run(s2, q2)

      sets + nu < 2 ->
        throw(:fail)

      sets + nu == 2 and nu > 0 ->
        {s2, q2} = Enum.reduce(unks, {s, q}, fn {k, x}, {a, b} -> set_edge(a, k, p, x, b) end)
        run(s2, q2)

      true ->
        run(s, q)
    end
  end

  def init(grid, w, h, cyc) do
    s = %{e: %{}, d: %{}, o: %{}, w: w, h: h, n: 0, cyc: cyc}
    cells = for {p, ch} <- grid, ch != "#", do: p
    s = %{s | n: length(cells)}

    e =
      Enum.reduce(grid, %{}, fn
        {p, "#"}, acc ->
          Enum.reduce(nb(p, w, h), acc, fn {_, k, _}, a -> Map.put(a, k, :off) end)

        _, acc ->
          acc
      end)

    s = %{s | e: e}

    {s, q} =
      Enum.reduce(grid, {s, []}, fn {p, ch}, {s, q} ->
        dirs =
          case ch do
            "|" -> [:u, :d]
            "-" -> [:l, :r]
            "F" -> [:d, :r]
            "7" -> [:d, :l]
            "L" -> [:u, :r]
            "J" -> [:u, :l]
            _ -> nil
          end

        if dirs == nil do
          {s, q}
        else
          Enum.reduce(nb(p, w, h), {s, q}, fn {dir, k, x}, {a, b} ->
            if dir in dirs, do: set_edge(a, k, p, x, b), else: set_off(a, k, p, x, b)
          end)
        end
      end)

    {run(s, q ++ cells), Enum.sort(cells)}
  end

  def pick(s, cells) do
    {_, best} =
      Enum.reduce_while(cells, {99, nil}, fn p, {bs, bb} ->
        deg = Map.get(s.d, p, 0)
        nbs = nb(p, s.w, s.h)
        unks = for {_, k, x} <- nbs, Map.get(s.e, k, :unk) == :unk, do: {k, x}
        sc = length(unks) * 2 + if(deg == 1, do: 0, else: 1)

        cond do
          deg == 1 and length(unks) == 2 -> {:halt, {sc, {p, hd(unks)}}}
          sc < bs -> {:cont, {sc, {p, hd(unks)}}}
          true -> {:cont, {bs, bb}}
        end
      end)

    best
  end

  def solve(s, cells) do
    cells = Enum.filter(cells, fn p -> Map.get(s.d, p, 0) < 2 end)

    if cells == [] do
      s
    else
      {p, {k, x}} = pick(s, cells)

      attempt(
        fn -> {s2, q} = set_edge(s, k, p, x, []); run(s2, q) end,
        cells
      ) ||
        attempt(
          fn -> {s2, q} = set_off(s, k, p, x, []); run(s2, q) end,
          cells
        )
    end
  end

  defp attempt(f, cells) do
    try do
      s2 = f.()
      solve(s2, cells)
    catch
      :fail -> nil
    end
  end

  def score(s) do
    Enum.reduce(s.d, 0, fn
      {p, 2}, acc ->
        dirs =
          for {dir, k, _} <- nb(p, s.w, s.h), Map.get(s.e, k, :unk) == :set, do: dir

        v =
          case Enum.sort(dirs) do
            [:d, :u] -> 2
            [:l, :r] -> 3
            [:d, :r] -> 5
            [:d, :l] -> 7
            [:r, :u] -> 11
            [:l, :u] -> 13
            _ -> 0
          end

        acc + v * (1 + div(p, s.w) + 1000 * rem(p, s.w))

      _, acc ->
        acc
    end)
  end
end

lines =
  IO.read(:stdio, :eof)
  |> String.split("\n", trim: true)
  |> Enum.map(&String.trim/1)

h = length(lines)
w = String.length(hd(lines))

grid =
  for {line, r} <- Enum.with_index(lines),
      {ch, c} <- Enum.with_index(String.graphemes(line)),
      do: {r * w + c, ch}

{s1, _} = D.init(grid, w, h, false)
IO.puts(D.score(s1))

{s2, cells} = D.init(grid, w, h, true)
res = D.solve(s2, cells)
IO.puts(if res, do: D.score(res), else: 0)

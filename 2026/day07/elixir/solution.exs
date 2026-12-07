defmodule R do
  def new(n, d) do
    g = Integer.gcd(n, d)
    g = if g == 0, do: 1, else: g
    s = if d < 0, do: -1, else: 1
    {s * div(n, g), s * div(d, g)}
  end

  def add({a, b}, {c, d}), do: new(a * d + c * b, b * d)
  def mul({a, b}, {c, d}), do: new(a * c, b * d)
  def zero?({a, _}), do: a == 0
end

defmodule S do
  # expr: {terms :: %{var => rat}, const :: rat}
  def addterm(terms, v, c) do
    nv = R.add(Map.get(terms, v, {0, 1}), c)
    if R.zero?(nv), do: Map.delete(terms, v), else: Map.put(terms, v, nv)
  end

  def subst({terms, c}, v, {et, ec}) do
    case Map.pop(terms, v) do
      {nil, _} ->
        {terms, c}

      {coef, rest} ->
        t = Enum.reduce(et, rest, fn {k, kc}, acc -> addterm(acc, k, R.mul(coef, kc)) end)
        {t, R.add(c, R.mul(coef, ec))}
    end
  end

  def subst_all(expr, sol) do
    Enum.reduce(Map.keys(elem(expr, 0)), expr, fn v, e ->
      case Map.fetch(sol, v) do
        {:ok, s} -> subst(e, v, s)
        :error -> e
      end
    end)
  end

  def add_eq(eq, sol) do
    {terms, c} = subst_all(eq, sol)

    if map_size(terms) == 0 do
      sol
    else
      [{v, a} | _] = Enum.sort(Map.to_list(terms))
      inv = R.new(-elem(a, 1), elem(a, 0))
      rest = Map.delete(terms, v)
      nt = Map.new(rest, fn {k, kc} -> {k, R.mul(kc, inv)} end)
      e = {nt, R.mul(c, inv)}

      sol2 =
        Map.new(sol, fn {k, ex} -> {k, subst(ex, v, e)} end)

      Map.put(sol2, v, e)
    end
  end

  def eqs(cons, axis) do
    Enum.map(cons, fn
      {:at, n, x, y} ->
        k = if axis == 0, do: x, else: y
        {%{n => {1, 1}}, {-k, 1}}

      {:off, n, dx, dy, f} ->
        d = if axis == 0, do: dx, else: dy
        t = addterm(%{}, n, {1, 1})
        t = addterm(t, f, {-1, 1})
        {t, {-d, 1}}

      {:mid, m, a, b} ->
        t = addterm(%{}, m, {2, 1})
        t = addterm(t, a, {-1, 1})
        t = addterm(t, b, {-1, 1})
        {t, {0, 1}}
    end)
  end

  def solve(cons, axis) do
    Enum.reduce(eqs(cons, axis), %{}, fn e, sol -> add_eq(e, sol) end)
  end

  def get(sol, name) do
    case Map.fetch(sol, name) do
      {:ok, {t, {n, d}}} when map_size(t) == 0 -> div(n, d)
      _ -> nil
    end
  end
end

num = fn s -> s |> String.trim_leading("+") |> String.to_integer() end

cons =
  IO.read(:stdio, :eof)
  |> String.split(~r/\r?\n/, trim: true)
  |> Enum.flat_map(fn line ->
    line = String.trim(line)

    cond do
      m = Regex.run(~r/^(\S+) is at\s+([+-]?\d+)\s*,\s*([+-]?\d+)$/, line) ->
        [_, n, x, y] = m
        [{:at, n, num.(x), num.(y)}]

      m = Regex.run(~r/^(\S+) is\s+([+-]?\d+)\s*,\s*([+-]?\d+) from (\S+)$/, line) ->
        [_, n, x, y, f] = m
        [{:off, n, num.(x), num.(y), f}]

      m = Regex.run(~r/^(\S+) is between (\S+) and (\S+)$/, line) ->
        [_, n, a, b] = m
        [{:mid, n, a, b}]

      true ->
        []
    end
  end)

sx = S.solve(cons, 0)
sy = S.solve(cons, 1)

for name <- ["SHOVEL", "X"] do
  IO.puts("#{S.get(sx, name)},#{S.get(sy, name)}")
end

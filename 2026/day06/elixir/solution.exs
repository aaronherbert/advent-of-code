defmodule S do
  def bfs(adj, src) do
    loop(adj, [src], %{src => 0}, 0)
  end

  defp loop(_adj, [], dist, _d), do: dist

  defp loop(adj, frontier, dist, d) do
    {next, dist} =
      Enum.reduce(frontier, {[], dist}, fn u, acc ->
        Enum.reduce(Map.get(adj, u, []), acc, fn v, {nl, ds} ->
          if Map.has_key?(ds, v), do: {nl, ds}, else: {[v | nl], Map.put(ds, v, d + 1)}
        end)
      end)

    loop(adj, next, dist, d + 1)
  end
end

input = IO.read(:stdio, :eof)

edges =
  input
  |> String.split("\n", trim: true)
  |> Enum.flat_map(fn line ->
    [a, rest] = String.split(String.trim(line), "-", parts: 2)
    a = String.to_integer(String.trim(a))
    rest |> String.split(",", trim: true) |> Enum.map(&{a, String.to_integer(String.trim(&1))})
  end)

adj =
  Enum.reduce(edges, %{}, fn {a, b}, m ->
    m |> Map.update(a, MapSet.new([b]), &MapSet.put(&1, b)) |> Map.update(b, MapSet.new([a]), &MapSet.put(&1, a))
  end)
  |> Map.new(fn {k, v} -> {k, MapSet.to_list(v)} end)

corners = for {k, v} <- adj, length(v) == 2, do: k
c = Enum.min(corners)
dc = S.bfs(adj, c)
n1 = dc |> Map.values() |> Enum.max() |> div(2)
[a, b] = Enum.sort(for k <- corners, dc[k] == n1, do: k)
da = S.bfs(adj, a)
db = S.bfs(adj, b)

coords =
  Map.new(dc, fn {v, d} ->
    {v, {div(d - da[v] + n1, 2), div(d - db[v] + n1, 2)}}
  end)

mid = div(n1, 2)
{center, _} = Enum.find(coords, fn {_, p} -> p == {mid, mid} end)

targets = [{1, {47, 30}}, {2, {29, 59}}, {3, {56, 35}}]

fs =
  for sw <- [false, true], s1 <- [1, -1], s2 <- [1, -1] do
    fn {x, y} ->
      {u, v} = if sw, do: {y, x}, else: {x, y}
      {s1 * u, s2 * v}
    end
  end

f =
  Enum.find(fs, fn f ->
    {_, {tx, ty}} = hd(targets)
    {fx, fy} = f.(coords[1])
    {dx, dy} = {tx - fx, ty - fy}

    Enum.all?(targets, fn {id, {px, py}} ->
      {x, y} = f.(coords[id])
      {x + dx, y + dy} == {px, py}
    end)
  end)

{_, {tx, ty}} = hd(targets)
{fx, fy} = f.(coords[1])
{x, y} = f.(coords[2026])

IO.puts(center)
IO.puts("#{x + tx - fx},#{y + ty - fy}")

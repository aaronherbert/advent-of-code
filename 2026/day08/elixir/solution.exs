defmodule Solver do
  def find_n(lo, hi, p, l0) do
    if lo >= hi do
      lo
    else
      mid = div(lo + hi, 2)
      if l0 + div(mid * (mid + 1), 2) >= p do
        find_n(lo, mid, p, l0)
      else
        find_n(mid + 1, hi, p, l0)
      end
    end
  end

  # p is 1-indexed
  def char_at(p, seed, l0) do
    if p <= l0 do
      :binary.at(seed, p - 1)
    else
      n = find_n(1, 400_000_000, p, l0)
      prev = l0 + div(n * (n - 1), 2)
      k = p - prev
      char_at(2 * n - k, seed, l0)
    end
  end

  def password(start, len, seed) do
    l0 = byte_size(seed)
    for i <- 0..(len - 1), into: <<>> do
      <<char_at(start + i, seed, l0)>>
    end
  end
end

input = IO.read(:stdio, :eof)
[_, seed] = Regex.run(~r/Seed:\s*([a-zA-Z]+)/i, input)
[_, s] = Regex.run(~r/start:\s*(\d+)/i, input)
[_, l] = Regex.run(~r/length:\s*(\d+)/i, input)
start = String.to_integer(s)
len = String.to_integer(l)

IO.puts(Solver.password(start, len, seed))
IO.puts(Solver.password(start + 100_000_000_000_000, len, seed))

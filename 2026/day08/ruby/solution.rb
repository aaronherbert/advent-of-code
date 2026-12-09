text = $stdin.read
seed = text[/seed\D*?([a-zA-Z]+)\s*$/i, 1] || text[/seed:?\s*([a-zA-Z]+)/i, 1]
start = text[/start\D*(\d+)/i, 1].to_i
len = text[/length\D*(\d+)/i, 1].to_i
l0 = seed.length

def charat(seed, l0, p)
  while p >= l0
    t = p - l0
    n = (Integer.sqrt(8 * (t + 1) + 1) - 1) / 2
    n -= 1 while n > 0 && n * (n + 1) / 2 >= t + 1
    n += 1 while n * (n + 1) / 2 < t + 1
    prev = l0 + (n - 1) * n / 2
    k = p - prev
    p = 2 * n - 2 - k
  end
  seed[p]
end

[start, start + 100000000000000].each do |s|
  out = +""
  len.times { |i| out << charat(seed, l0, s - 1 + i) }
  puts out
end

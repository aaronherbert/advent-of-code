adj = Hash.new { |h, k| h[k] = [] }
$stdin.read.each_line do |l|
  l = l.strip
  next if l.empty?
  a, rest = l.split("-", 2)
  a = a.to_i
  rest.split(",").each do |b|
    b = b.to_i
    adj[a] << b
    adj[b] << a
  end
end
adj.each_value(&:uniq!)
n = Integer.sqrt(adj.size)

bfs = lambda do |s|
  d = { s => 0 }
  q = [s]
  i = 0
  while i < q.size
    u = q[i]; i += 1
    adj[u].each do |v|
      next if d.key?(v)
      d[v] = d[u] + 1
      q << v
    end
  end
  d
end

corners = adj.keys.select { |k| adj[k].size == 2 }
a = corners[0]
da = bfs.(a)
b = corners.find { |c| da[c] == n - 1 }
db = bfs.(b)
pos = {}
adj.each_key do |k|
  y = (da[k] + db[k] - (n - 1)) / 2
  x = da[k] - y
  pos[k] = [x, y]
end

mid = (n - 1) / 2
puts pos.find { |_, v| v == [mid, mid] }[0]

targets = { 1 => [47, 30], 2 => [29, 59], 3 => [56, 35] }
ans = nil
[false, true].each do |sw|
  [1, -1].each do |sx|
    [1, -1].each do |sy|
      f = lambda do |p|
        u, v = sw ? [p[1], p[0]] : [p[0], p[1]]
        [sx * u, sy * v]
      end
      f1 = f.(pos[1])
      ox = targets[1][0] - f1[0]
      oy = targets[1][1] - f1[1]
      ok = [2, 3].all? do |i|
        q = f.(pos[i])
        [q[0] + ox, q[1] + oy] == targets[i]
      end
      if ok && ans.nil?
        q = f.(pos[2026])
        ans = "#{q[0] + ox},#{q[1] + oy}"
      end
    end
  end
end
puts ans

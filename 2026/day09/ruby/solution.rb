R_GRID = $stdin.read.split("\n").map(&:strip).reject(&:empty?)
R = R_GRID.size
C = R_GRID[0].size
N = R * C
CELL = R_GRID.join
OPEN = Array.new(N) { |i| CELL[i] != '#' }
TOTAL = OPEN.count(true)
SHAPES = { '|' => [0, 1], '-' => [2, 3], 'F' => [1, 3], '7' => [1, 2], 'L' => [0, 3], 'J' => [0, 2] }
COST = { [0, 1] => 2, [2, 3] => 3, [1, 3] => 5, [1, 2] => 7, [0, 3] => 11, [0, 2] => 13 }

ADJ = Array.new(N) { [] }
E0 = Array.new(2 * N, 0)
N.times do |i|
  next unless OPEN[i]
  r, c = i.divmod(C)
  ADJ[i] << [2 * i + 1, i + C, 1] if r < R - 1 && OPEN[i + C]
  ADJ[i] << [2 * (i - C) + 1, i - C, 0] if r > 0 && OPEN[i - C]
  ADJ[i] << [2 * i, i + 1, 3] if c < C - 1 && OPEN[i + 1]
  ADJ[i] << [2 * (i - 1), i - 1, 2] if c > 0 && OPEN[i - 1]
  ADJ[i].each { |ed, _, _| E0[ed] = -1 }
end
N.times do |i|
  s = SHAPES[CELL[i]]
  next unless s
  ADJ[i].each { |ed, _, d| E0[ed] = s.include?(d) ? 1 : 0 }
end

def propagate(e, q)
  while (i = q.pop)
    on = 0
    unk = 0
    ADJ[i].each do |ed, _, _|
      v = e[ed]
      if v == 1 then on += 1 elsif v == -1 then unk += 1 end
    end
    return false if on > 2 || on + unk < 2
    next if unk == 0
    val = if on == 2 then 0 elsif on + unk == 2 then 1 else next end
    ADJ[i].each do |ed, o, _|
      if e[ed] == -1
        e[ed] = val
        q << o
      end
    end
  end
  true
end

# returns false on contradiction, true otherwise; pushes changes onto q
def loop_rule(e, q)
  deg = Array.new(N, 0)
  N.times do |i|
    next unless OPEN[i]
    ADJ[i].each { |ed, _, _| deg[i] += 1 if e[ed] == 1 }
  end
  visited = Array.new(N, false)
  vis = 0
  N.times do |i|
    next unless OPEN[i] && !visited[i]
    if deg[i] == 0
      visited[i] = true
      vis += 1
      next
    end
    next unless deg[i] == 1
    prev = -1
    cur = i
    len = 1
    visited[i] = true
    loop do
      nxt = nil
      ADJ[cur].each do |ed, o, _|
        if e[ed] == 1 && ed != prev
          nxt = [ed, o]
          break
        end
      end
      break unless nxt
      prev, cur = nxt
      visited[cur] = true
      len += 1
    end
    vis += len
    next if len == TOTAL
    ADJ[i].each do |ed, o, _|
      if o == cur && e[ed] == -1
        e[ed] = 0
        q << i
        q << cur
      end
    end
  end
  return false if vis > 0 && vis < TOTAL && N.times.any? { |i| OPEN[i] && !visited[i] && deg[i] == 2 } && vis + 0 > 0 && cycle_bad?(visited, deg)
  true
end

def cycle_bad?(visited, deg)
  # any unvisited degree-2 node means a closed cycle that does not cover everything
  N.times.any? { |i| OPEN[i] && !visited[i] }
end

def solve(e, q)
  loop do
    return nil unless propagate(e, q)
    return nil unless loop_rule(e, q)
    break if q.empty?
  end
  idx = e.index(-1)
  if idx.nil?
    # verify single cycle
    start = N.times.find { |i| OPEN[i] }
    prev = -1
    cur = start
    cnt = 0
    loop do
      nxt = nil
      ADJ[cur].each do |ed, o, _|
        if e[ed] == 1 && ed != prev
          nxt = [ed, o]
          break
        end
      end
      return nil unless nxt
      prev, cur = nxt
      cnt += 1
      break if cur == start
    end
    return cnt == TOTAL ? e : nil
  end
  u = idx / 2
  v = idx.odd? ? u + C : u + 1
  [1, 0].each do |val|
    e2 = e.dup
    e2[idx] = val
    res = solve(e2, [u, v])
    return res if res
  end
  nil
end

def total(e)
  sum = 0
  N.times do |i|
    next unless OPEN[i]
    ds = []
    ADJ[i].each { |ed, _, d| ds << d if e[ed] == 1 }
    next unless ds.size == 2
    r, c = i.divmod(C)
    sum += COST[ds.sort] * (1 + r + 1000 * c)
  end
  sum
end

all = (0...N).select { |i| OPEN[i] }
e1 = E0.dup
propagate(e1, all.dup)
puts total(e1)

e2 = solve(E0.dup, all.dup)
puts e2 ? total(e2) : '-'

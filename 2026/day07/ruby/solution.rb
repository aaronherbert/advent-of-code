lines = $stdin.read.split("\n").map(&:strip).reject(&:empty?)
pos = {}
rules = []
lines.each do |l|
  if (m = l.match(/\A(\w+) is at ([+-]?\d+),\s*([+-]?\d+)\z/))
    pos[m[1]] = [Rational(m[2].to_i), Rational(m[3].to_i)]
  elsif (m = l.match(/\A(\w+) is ([+-]?\d+),\s*([+-]?\d+) from (\w+)\z/))
    rules << [:off, m[1], m[2].to_i, m[3].to_i, m[4]]
  elsif (m = l.match(/\A(\w+) is between (\w+) and (\w+)\z/))
    rules << [:mid, m[1], m[2], m[3]]
  end
end

loop do
  changed = false
  rules.each do |r|
    if r[0] == :off
      y = r[1]; x = r[4]; dx = r[2]; dy = r[3]
      if pos[x] && !pos[y]
        pos[y] = [pos[x][0] + dx, pos[x][1] + dy]
        changed = true
      elsif pos[y] && !pos[x]
        pos[x] = [pos[y][0] - dx, pos[y][1] - dy]
        changed = true
      end
    else
      z, a, b = r[1], r[2], r[3]
      if pos[a] && pos[b] && !pos[z]
        pos[z] = [(pos[a][0] + pos[b][0]) / 2, (pos[a][1] + pos[b][1]) / 2]
        changed = true
      elsif pos[z] && pos[a] && !pos[b]
        pos[b] = [2 * pos[z][0] - pos[a][0], 2 * pos[z][1] - pos[a][1]]
        changed = true
      elsif pos[z] && pos[b] && !pos[a]
        pos[a] = [2 * pos[z][0] - pos[b][0], 2 * pos[z][1] - pos[b][1]]
        changed = true
      end
    end
  end
  break unless changed
end

def fmt1(v)
  v = Rational(v)
  v.denominator == 1 ? v.to_i.to_s : v.to_f.to_s
end

def fmt(p)
  return "-" unless p
  p.map { |v| fmt1(v) }.join(",")
end

pts = pos.values.uniq
dc = Hash.new(0)
sc = Hash.new(0)
pts.each do |x, y|
  dc[x - y] += 1
  sc[x + y] += 1
end

center = nil
unless pts.empty?
  d = dc.max_by { |k, c| [c, k] }[0]
  s = sc.max_by { |k, c| [c, k] }[0]
  center = [(s + d) / 2, (s - d) / 2]
end

puts fmt(pos["SHOVEL"])
puts fmt(center)

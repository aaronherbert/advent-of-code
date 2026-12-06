local data = io.read('a')
local adj = {}
local ids = {}
local function add(a, b)
  if not adj[a] then adj[a] = {}; ids[#ids + 1] = a end
  adj[a][b] = true
end
for line in data:gmatch("[^\r\n]+") do
  local a, rest = line:match("^%s*(%d+)%-(.*)$")
  if a then
    a = tonumber(a)
    if not adj[a] then adj[a] = {}; ids[#ids + 1] = a end
    for b in rest:gmatch("%d+") do
      b = tonumber(b)
      add(a, b)
      add(b, a)
    end
  end
end
local total = #ids
local n = math.floor(math.sqrt(total) + 0.5)

local function bfs(s)
  local d = {[s] = 0}
  local q = {s}
  local h = 1
  while h <= #q do
    local u = q[h]; h = h + 1
    for v in pairs(adj[u]) do
      if not d[v] then d[v] = d[u] + 1; q[#q + 1] = v end
    end
  end
  return d
end

local function deg(u)
  local c = 0
  for _ in pairs(adj[u]) do c = c + 1 end
  return c
end

table.sort(ids)
local corners = {}
for _, u in ipairs(ids) do
  if deg(u) == 2 then corners[#corners + 1] = u end
end
local c0 = corners[1]
local d0 = bfs(c0)
local c1
for i = 2, #corners do
  if d0[corners[i]] == n - 1 then c1 = corners[i]; break end
end
local d1 = bfs(c1)
local pos = {}
for _, u in ipairs(ids) do
  local x = (d0[u] - d1[u] + n - 1) // 2
  local y = (d0[u] + d1[u] - (n - 1)) // 2
  pos[u] = {x, y}
end

local mid = (n - 1) // 2
local p1
for _, u in ipairs(ids) do
  if pos[u][1] == mid and pos[u][2] == mid then p1 = u end
end

local targets = {[1] = {47, 30}, [2] = {29, 59}, [3] = {56, 35}}
local function xf(p, swap, sx, sy)
  local x, y = p[1], p[2]
  if swap then x, y = y, x end
  return x * sx, y * sy
end

local ans2 = "?"
for _, swap in ipairs({false, true}) do
  for _, sx in ipairs({1, -1}) do
    for _, sy in ipairs({1, -1}) do
      local ax, ay = xf(pos[1], swap, sx, sy)
      local tx, ty = targets[1][1] - ax, targets[1][2] - ay
      local ok = true
      for k = 2, 3 do
        local bx, by = xf(pos[k], swap, sx, sy)
        if bx + tx ~= targets[k][1] or by + ty ~= targets[k][2] then ok = false end
      end
      if ok then
        local bx, by = xf(pos[2026], swap, sx, sy)
        ans2 = (bx + tx) .. "," .. (by + ty)
      end
    end
  end
end

print(p1)
print(ans2)

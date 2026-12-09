local data = io.read('a')
local g, H, W = {}, 0, 0
for line in data:gmatch("[^\r\n]+") do
  W = #line
  for c = 1, W do g[H * W + c - 1] = line:sub(c, c) end
  H = H + 1
end
local N = H * W
local NE = 2 * N
local ea, eb, ex = {}, {}, {}
local inc = {}
local total = 0
for i = 0, N - 1 do inc[i] = {}; if g[i] ~= '#' then total = total + 1 end end
for e = 1, NE do ex[e] = false end
for i = 0, N - 1 do
  local r, c = i // W, i % W
  if g[i] ~= '#' then
    if c < W - 1 and g[i + 1] ~= '#' then
      local e = 2 * i + 1; ex[e] = true; ea[e] = i; eb[e] = i + 1
    end
    if r < H - 1 and g[i + W] ~= '#' then
      local e = 2 * i + 2; ex[e] = true; ea[e] = i; eb[e] = i + W
    end
  end
end
local allEdges = {}
for e = 1, NE do
  if ex[e] then
    allEdges[#allEdges + 1] = e
    table.insert(inc[ea[e]], e); table.insert(inc[eb[e]], e)
  end
end
local function edgeOf(i, d)
  local r, c = i // W, i % W
  local e
  if d == 'R' then e = 2 * i + 1
  elseif d == 'D' then e = 2 * i + 2
  elseif d == 'L' then if c == 0 then return nil end e = 2 * (i - 1) + 1
  else if r == 0 then return nil end e = 2 * (i - W) + 2 end
  if ex[e] then return e end
  return nil
end
local dirs = { ['|'] = "UD", ['-'] = "LR", F = "DR", ['7'] = "DL", L = "UR", J = "UL" }

local E0 = {}
for e = 1, NE do E0[e] = ex[e] and 0 or 2 end
for i = 0, N - 1 do
  local d = dirs[g[i]]
  if d then
    for k = 1, 2 do
      local e = edgeOf(i, d:sub(k, k))
      if e then E0[e] = 1 end
    end
  end
end
for i = 0, N - 1 do
  if dirs[g[i]] then
    for _, e in ipairs(inc[i]) do if E0[e] == 0 then E0[e] = 2 end end
  end
end

local function propagate(E, cyc)
  local stack, sp = {}, 0
  for i = 0, N - 1 do if g[i] ~= '#' then sp = sp + 1; stack[sp] = i end end
  while true do
    while sp > 0 do
      local i = stack[sp]; sp = sp - 1
      local ch, un = 0, 0
      local l = inc[i]
      for k = 1, #l do
        local v = E[l[k]]
        if v == 1 then ch = ch + 1 elseif v == 0 then un = un + 1 end
      end
      if ch > 2 or ch + un < 2 then return false end
      if un > 0 and (ch == 2 or ch + un == 2) then
        local nv = (ch == 2) and 2 or 1
        for k = 1, #l do
          local e = l[k]
          if E[e] == 0 then
            E[e] = nv
            sp = sp + 1; stack[sp] = ea[e]
            sp = sp + 1; stack[sp] = eb[e]
          end
        end
      end
    end
    if not cyc then break end
    local par, sz = {}, {}
    for i = 0, N - 1 do par[i] = i; sz[i] = 1 end
    local function find(x)
      while par[x] ~= x do par[x] = par[par[x]]; x = par[x] end
      return x
    end
    local closures = {}
    for _, e in ipairs(allEdges) do
      if E[e] == 1 then
        local a, b = find(ea[e]), find(eb[e])
        if a == b then closures[#closures + 1] = a
        else
          if sz[a] < sz[b] then a, b = b, a end
          par[b] = a; sz[a] = sz[a] + sz[b]
        end
      end
    end
    for _, a in ipairs(closures) do
      if sz[find(a)] < total then return false end
    end
    for _, e in ipairs(allEdges) do
      if E[e] == 0 then
        local a, b = find(ea[e]), find(eb[e])
        if a == b and sz[a] < total then
          E[e] = 2
          sp = sp + 1; stack[sp] = ea[e]
          sp = sp + 1; stack[sp] = eb[e]
        end
      end
    end
    if sp == 0 then break end
  end
  return true
end

local function score(E, onlyDone)
  local sum = 0
  for i = 0, N - 1 do
    if g[i] ~= '#' then
      local u, d, l, r
      local e
      e = edgeOf(i, 'U'); u = e and E[e] == 1
      e = edgeOf(i, 'D'); d = e and E[e] == 1
      e = edgeOf(i, 'L'); l = e and E[e] == 1
      e = edgeOf(i, 'R'); r = e and E[e] == 1
      local v = 0
      if u and d then v = 2
      elseif l and r then v = 3
      elseif d and r then v = 5
      elseif d and l then v = 7
      elseif u and r then v = 11
      elseif u and l then v = 13 end
      if v > 0 then
        sum = sum + v * (1 + i // W + 1000 * (i % W))
      end
    end
  end
  return sum
end

local E1 = table.move(E0, 1, NE, 1, {})
propagate(E1, false)
local ans1 = score(E1)

local function solve(E)
  if not propagate(E, true) then return nil end
  local pick
  for _, e in ipairs(allEdges) do
    if E[e] == 0 then pick = e; break end
  end
  if not pick then return E end
  local A = table.move(E, 1, NE, 1, {})
  A[pick] = 1
  local res = solve(A)
  if res then return res end
  E[pick] = 2
  return solve(E)
end

local res = solve(table.move(E0, 1, NE, 1, {}))
local ans2 = res and score(res) or "-"
print(ans1)
print(ans2)

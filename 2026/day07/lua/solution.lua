local text = io.read('a')
local eqs = {{}, {}}  -- per axis: list of {terms, const}

local function add(axis, terms, c)
  local e = eqs[axis]
  e[#e + 1] = {terms, c}
end

local function addTerm(t, k, v)
  t[k] = (t[k] or 0) + v
end

for line in text:gmatch("[^\r\n]+") do
  local n, x, y = line:match("^(%u+) is at ([+-]?%d+),([+-]?%d+)%s*$")
  if n then
    add(1, {[n] = 1}, tonumber(x))
    add(2, {[n] = 1}, tonumber(y))
  else
    local n2, dx, dy, f = line:match("^(%u+) is ([+-]?%d+),([+-]?%d+) from (%u+)%s*$")
    if n2 then
      for axis, d in ipairs({tonumber(dx), tonumber(dy)}) do
        local t = {}
        addTerm(t, n2, 1)
        addTerm(t, f, -1)
        add(axis, t, d)
      end
    else
      local n3, a, b = line:match("^(%u+) is between (%u+) and (%u+)%s*$")
      if n3 then
        for axis = 1, 2 do
          local t = {}
          addTerm(t, n3, 2)
          addTerm(t, a, -1)
          addTerm(t, b, -1)
          add(axis, t, 0)
        end
      end
    end
  end
end

local EPS = 1e-9

local function solve(axis)
  local subs = {}  -- var -> {c=const, t={var->coef}}
  for _, e in ipairs(eqs[axis]) do
    local c = e[2]
    local t = {}
    for v, co in pairs(e[1]) do
      local s = subs[v]
      if s then
        c = c - co * s.c
        for v2, c2 in pairs(s.t) do addTerm(t, v2, co * c2) end
      else
        addTerm(t, v, co)
      end
    end
    local p
    for v, co in pairs(t) do
      if math.abs(co) > EPS then
        if not p or v < p then p = v end
      else
        t[v] = nil
      end
    end
    if p then
      local cp = t[p]
      local ns = {c = c / cp, t = {}}
      for v, co in pairs(t) do
        if v ~= p and math.abs(co) > EPS then ns.t[v] = -co / cp end
      end
      for _, s in pairs(subs) do
        local k = s.t[p]
        if k then
          s.t[p] = nil
          s.c = s.c + k * ns.c
          for v, co in pairs(ns.t) do
            local nv = (s.t[v] or 0) + k * co
            if math.abs(nv) > EPS then s.t[v] = nv else s.t[v] = nil end
          end
        end
      end
      subs[p] = ns
    end
  end
  return subs
end

local sol = {solve(1), solve(2)}

local function fmt(v)
  local r = math.floor(v + 0.5)
  if math.abs(v - r) < 1e-6 then return string.format("%d", r) end
  return string.format("%.1f", v)
end

local function show(n)
  local out = {}
  for axis = 1, 2 do
    local s = sol[axis][n]
    if not s or next(s.t) ~= nil then return "-" end
    out[axis] = fmt(s.c)
  end
  return out[1] .. "," .. out[2]
end

print(show("SHOVEL"))
print(show("X"))

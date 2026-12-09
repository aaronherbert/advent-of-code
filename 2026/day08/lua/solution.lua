local data = io.read('a')
local lines = {}
for l in data:gmatch("[^\r\n]+") do lines[#lines+1] = l end
local seed
for w in lines[1]:gmatch("%a+") do seed = w end
local function lastnum(s)
  local r
  for w in s:gmatch("%d+") do r = w end
  return math.tointeger(tonumber(r))
end
local start = lastnum(lines[2])
local len = lastnum(lines[3])
local L = #seed

local function charat(p)
  while p > L do
    local N = math.floor((math.sqrt(8.0 * (p - L) + 1) - 1) / 2)
    if N < 1 then N = 1 end
    while L + N * (N + 1) // 2 < p do N = N + 1 end
    while N > 1 and L + (N - 1) * N // 2 >= p do N = N - 1 end
    local j = p - (L + N * (N - 1) // 2) - 1
    p = 2 * N - 1 - j
  end
  return seed:sub(p, p)
end

local function solve(s)
  local t = {}
  for i = 0, len - 1 do t[#t+1] = charat(s + i) end
  return table.concat(t)
end

print(solve(start))
print(solve(start + 100000000000000))

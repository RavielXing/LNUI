local _, MDT = ...
local Layout = {}
MDT.PullLabelLayout = Layout
local abs, cos, sin, sqrt, max, min, pi = math.abs, math.cos, math.sin, math.sqrt, math.max, math.min, math.pi
local COST = {
  insidePerHeight = 0.25, insideMax = 0.9,
  partly = 1, partlyOutside = 1.5,
  outside = 2, outsidePerHeight = 1.5,
  coverEnemy = 2,
  crossesLine = 1,
  insideOtherNested = 0.3, insideOther = 3,
}
local MAX_COVER = 0.45
local KEEP_SLACK = 0.25
local PAUSE_EVERY = 250

function Layout.AreaCenter(poly)
  local n = #poly
  local area, cx, cy = 0, 0, 0

  for i = 1, n do
    local p, q = poly[i], poly[i % n + 1]
    local f = p[1] * q[2] - q[1] * p[2]
    area = area + f
    cx = cx + (p[1] + q[1]) * f
    cy = cy + (p[2] + q[2]) * f
  end

  if abs(area) > 1e-6 then return cx / (3 * area), cy / (3 * area) end
  local sx, sy = 0, 0
  for i = 1, n do sx, sy = sx + poly[i][1], sy + poly[i][2] end

  return sx / n, sy / n
end

function Layout.Contains(poly, x, y)
  local n = #poly
  if n < 3 then return false end
  local sign = 0

  for i = 1, n do
    local p, q = poly[i], poly[i % n + 1]
    local c = (q[1] - p[1]) * (y - p[2]) - (q[2] - p[2]) * (x - p[1])

    if c ~= 0 then
      local side = c > 0 and 1 or -1

      if sign == 0 then
        sign = side
      elseif side ~= sign then
        return false
      end
    end
  end

  return true
end

function Layout.NearestOnOutline(poly, x, y)
  local n = #poly
  local bestX, bestY, best = poly[1][1], poly[1][2], math.huge

  for i = 1, n do
    local p, q = poly[i], poly[i % n + 1]
    local dx, dy = q[1] - p[1], q[2] - p[2]
    local length = dx * dx + dy * dy
    local t = length > 0 and max(0, min(1, ((x - p[1]) * dx + (y - p[2]) * dy) / length)) or 0
    local px, py = p[1] + t * dx, p[2] + t * dy
    local distance = (px - x) ^ 2 + (py - y) ^ 2
    if distance < best then best, bestX, bestY = distance, px, py end
  end

  return bestX, bestY
end

local function boxOf(poly)
  local left, right, bottom, top = math.huge, -math.huge, math.huge, -math.huge

  for _, p in ipairs(poly) do
    left, right = min(left, p[1]), max(right, p[1])
    bottom, top = min(bottom, p[2]), max(top, p[2])
  end

  return { left = left, right = right, bottom = bottom, top = top }
end

local function boxesTouch(a, left, right, bottom, top)
  return a.left <= right and a.right >= left and a.bottom <= top and a.top >= bottom
end

local function segmentTouchesBox(x1, y1, x2, y2, left, right, bottom, top)
  local dx, dy = x2 - x1, y2 - y1
  local t0, t1 = 0, 1

  for side = 1, 4 do
    local p, q

    if side == 1 then
      p, q = -dx, x1 - left
    elseif side == 2 then
      p, q = dx, right - x1
    elseif side == 3 then
      p, q = -dy, y1 - bottom
    else
      p, q = dy, top - y1
    end

    if p == 0 then
      if q < 0 then return false end
    else
      local u = q / p

      if p < 0 then
        if u > t1 then return false end
        if u > t0 then t0 = u end
      else
        if u < t0 then return false end
        if u < t1 then t1 = u end
      end
    end
  end

  return true
end

local function edgesNear(polys, left, right, bottom, top)
  local edges = {}

  for _, poly in ipairs(polys) do
    local n = #poly

    for i = 1, n do
      local p, q = poly[i], poly[i % n + 1]
      local l, r, b, t = min(p[1], q[1]), max(p[1], q[1]), min(p[2], q[2]), max(p[2], q[2])

      if l <= right and r >= left and b <= top and t >= bottom then
        edges[#edges + 1] = { p[1], p[2], q[1], q[2], l, r, b, t }
      end
    end
  end

  return edges
end

local function crossesLine(edges, l, r, b, t)

  for _, e in ipairs(edges) do
    if e[5] <= r and e[6] >= l and e[7] <= t and e[8] >= b and segmentTouchesBox(e[1], e[2], e[3], e[4], l, r, b, t) then
      return true
    end
  end

  return false
end

function Layout.Place(requests, enemies, opts)
  opts = opts or {}
  local pad, bounds = opts.pad or 0, opts.bounds
  local boxes = {}
  for i, request in ipairs(requests) do boxes[i] = boxOf(request.outline) end
  local placed, placements = {}, {}
  local tested = 0

  for i, request in ipairs(requests) do
    local own = request.outline
    local width, height = request.width, request.height
    local halfW, halfH = width / 2, height / 2
    local anchorX, anchorY = Layout.AreaCenter(own)
    local ownRadius = 0
    for _, p in ipairs(own) do ownRadius = max(ownRadius, sqrt((p[1] - anchorX) ^ 2 + (p[2] - anchorY) ^ 2)) end
    local reach = ownRadius + height * (opts.reach or 6)
    local stretch = sqrt(max(1, min(3, width / height)))
    local ownBox, halfDiagonal = boxes[i], sqrt(halfW * halfW + halfH * halfH)
    local near = reach * stretch + halfW + halfH + pad
    local nearLeft, nearRight, nearBottom, nearTop = anchorX - near, anchorX + near, anchorY - near, anchorY + near
    local nearEnemies, nearPins, others, otherPolys = {}, {}, {}, {}

    local function addNear(into, list)

      for _, item in ipairs(list) do
        local r = item[3]

        if item[1] + r >= nearLeft and item[1] - r <= nearRight and item[2] + r >= nearBottom and item[2] - r <= nearTop then
          into[#into + 1] = item
        end
      end
    end

    addNear(nearEnemies, enemies)
    addNear(nearPins, opts.pins or {})

    for j, box in ipairs(boxes) do
      if j ~= i and boxesTouch(box, nearLeft, nearRight, nearBottom, nearTop) then
        others[#others + 1] = { poly = requests[j].outline, box = box }
        otherPolys[#otherPolys + 1] = requests[j].outline
      end
    end

    local otherEdges = edgesNear(otherPolys, nearLeft, nearRight, nearBottom, nearTop)
    local ownEdges = edgesNear({ own }, nearLeft, nearRight, nearBottom, nearTop)

    local function cost(x, y, r, limit)
      tested = tested + 1
      if opts.pause and tested % PAUSE_EVERY == 0 then opts.pause() end
      local left, right, bottom, top = x - halfW - pad, x + halfW + pad, y - halfH - pad, y + halfH + pad
      if bounds and (left < bounds.left or right > bounds.right or bottom < bounds.bottom or top > bounds.top) then return end
      local l, rr, b, t = x - halfW, x + halfW, y - halfH, y + halfH
      local value, insideOwn
      local touchesOwn = boxesTouch(ownBox, l, rr, b, t)
      local corners = 0

      if touchesOwn then
        for _, corner in ipairs({ { l, b }, { rr, b }, { l, t }, { rr, t } }) do
          if Layout.Contains(own, corner[1], corner[2]) then corners = corners + 1 end
        end
      end

      if corners == 4 then
        insideOwn = true
        value = min(COST.insidePerHeight * r / height, COST.insideMax)
      elseif touchesOwn and (corners > 0 or Layout.Contains(own, x, y) or crossesLine(ownEdges, l, rr, b, t)) then
        insideOwn = Layout.Contains(own, x, y)
        local held, samples = 0, 0

        for column = 0, 4 do
          for row = 0, 2 do
            samples = samples + 1
            if Layout.Contains(own, l + (rr - l) * column / 4, b + (t - b) * row / 2) then held = held + 1 end
          end
        end

        value = COST.partly + COST.partlyOutside * (1 - held / samples)
      else
        local nearest = max(0, sqrt((x - anchorX) ^ 2 + (y - anchorY) ^ 2) - ownRadius - halfDiagonal)
        if limit and COST.outside + COST.outsidePerHeight * nearest / height >= limit then return limit end
        local lx, ly = Layout.NearestOnOutline(own, x, y)
        local gx, gy = max(0, abs(lx - x) - halfW), max(0, abs(ly - y) - halfH)
        value = COST.outside + COST.outsidePerHeight * sqrt(gx * gx + gy * gy) / height
      end

      if limit and value >= limit then return value end

      for _, pin in ipairs(nearPins) do
        local px, py, pr = pin[1], pin[2], pin[3]
        local dx, dy = max(left, min(px, right)) - px, max(bottom, min(py, top)) - py
        if dx * dx + dy * dy < pr * pr then return end
      end

      for _, other in ipairs(placed) do
        if left < other.right and right > other.left and bottom < other.top and top > other.bottom then return end
      end

      for _, enemy in ipairs(nearEnemies) do
        local ex, ey, er = enemy[1], enemy[2], enemy[3]
        local dx, dy = max(l, min(ex, rr)) - ex, max(b, min(ey, t)) - ey
        local distance = dx * dx + dy * dy

        if distance < er * er then
          local depth = 1 - sqrt(distance) / er
          if depth > MAX_COVER then return end
          value = value + COST.coverEnemy * depth
        end
      end

      if limit and value >= limit then return value end
      local insideOther = false

      for _, other in ipairs(others) do
        if boxesTouch(other.box, x, x, y, y) and Layout.Contains(other.poly, x, y) then
          insideOther = true
          break
        end
      end

      if insideOther then value = value + (insideOwn and COST.insideOtherNested or COST.insideOther) end

      if crossesLine(otherEdges, l, rr, b, t) or (not insideOwn and crossesLine(ownEdges, l, rr, b, t)) then
        value = value + COST.crossesLine
      end

      return value
    end

    local function cheapestFrom(r)
      local outsideGap = max(0, r - ownRadius - halfDiagonal)
      local outside = COST.outside + COST.outsidePerHeight * outsideGap / height
      if r > ownRadius + halfDiagonal then return outside end
      if r > ownRadius then return min(COST.partly, outside) end

      return min(COST.insidePerHeight * r / height, outside)
    end

    local x, y, best, path
    local previous = request.previous

    if previous then
      local value = cost(previous.x, previous.y, sqrt(((previous.x - anchorX) / stretch) ^ 2 + (previous.y - anchorY) ^ 2))
      if value and value <= previous.cost + KEEP_SLACK then x, y, best = previous.x, previous.y, min(value, previous.cost) end
    end

    if not x then
      local step = height / 2
      local theta, r = 0, 0
      local walked, bestAt = opts.paths and {}, 0
      local walkedCount = 0

      while r <= reach and (not best or cheapestFrom(r) < best) do
        local px, py = anchorX + stretch * r * cos(theta), anchorY + r * sin(theta)
        walkedCount = walkedCount + 2
        if walked then walked[walkedCount - 1], walked[walkedCount] = px, py end
        local value = cost(px, py, r, best)
        if value and (not best or value < best) then x, y, best, bestAt = px, py, value, walkedCount end
        theta = theta + (r < step and 0.8 or step / r)
        r = step * theta / (2 * pi)
      end

      if walked and bestAt > 2 then
        for j = #walked, bestAt + 1, -1 do walked[j] = nil end
        path = walked
      end
    end

    x, y = x or anchorX, y or anchorY
    local placement = { x = x, y = y, anchorX = anchorX, anchorY = anchorY, cost = best or math.huge, path = path }

    if not Layout.Contains(own, x, y) then
      local lx, ly = Layout.NearestOnOutline(own, x, y)
      local dx, dy = max(0, abs(lx - x) - halfW), max(0, abs(ly - y) - halfH)

      if sqrt(dx * dx + dy * dy) > height * (opts.leaderGap or 0.75) then
        placement.leaderX, placement.leaderY = lx, ly
      end
    end

    placements[request.key] = placement
    placed[#placed + 1] = { left = x - halfW, right = x + halfW, bottom = y - halfH, top = y + halfH }
    if opts.pause then opts.pause() end
  end

  return placements
end

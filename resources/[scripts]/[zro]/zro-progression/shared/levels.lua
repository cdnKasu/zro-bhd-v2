-- Level math shared by client and server (and the phone app gets the numbers from here).
Levels = {}

local cache = {}

-- XP needed to go from `level` to `level + 1`
function Levels.Step(level)
    local curve = Config and Config.Curve or { base = 100, growth = 1.35 }
    return math.floor(curve.base * curve.growth ^ (level - 1) + 0.5)
end

-- total XP needed to reach `level` (level 1 = 0 XP)
function Levels.Total(level)
    if level <= 1 then return 0 end
    if cache[level] then return cache[level] end
    local total = 0
    for n = 1, level - 1 do total = total + Levels.Step(n) end
    cache[level] = total
    return total
end

-- level for an XP amount, capped at maxLevel
function Levels.FromXP(xp, maxLevel)
    maxLevel = maxLevel or 100
    local level = 1
    while level < maxLevel and xp >= Levels.Total(level + 1) do
        level = level + 1
    end
    return level
end

-- everything the UI needs for one skill
function Levels.Describe(xp, maxLevel)
    local level = Levels.FromXP(xp, maxLevel)
    local floor = Levels.Total(level)
    local maxed = level >= (maxLevel or 100)
    local nextAt = maxed and floor or Levels.Total(level + 1)
    return {
        xp = xp,
        level = level,
        maxed = maxed,
        into = xp - floor,                 -- XP earned inside this level
        need = maxed and 0 or (nextAt - floor), -- XP this level takes
        nextAt = nextAt,
    }
end

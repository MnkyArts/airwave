-- Airwave 98.6: local, presentation only. The five map markers use the
-- game's swept hit tests. They do not award career points or gate a finish.
local records = {
    airwave_1 = {1, "North Bowl"},
    airwave_2 = {2, "Dead Air"},
    airwave_3 = {3, "Flyover"},
    airwave_4 = {4, "Skybar"},
    airwave_5 = {5, "Encore"},
}
local sectors = {
    {0, "A I R W A V E", "98.6 FM   /   Find five gold records"},
    {641, "THE MIX BOWL", "Pink flags mark takeoffs"},
    {1120, "NEEDLE WOODS", "Cut right at the mint beacons"},
    {1780, "HIGH FIDELITY", "Left to the bridge, low for the tunnel"},
    {2665, "HIGH STREET", "Ride the rooftops on your right"},
    {3610, "THE SOUND CHECK", "One more for the crowd"},
}
local ink, white = tocolor(17,15,34,217), tocolor(255,255,255)
local yellow, green, red = tocolor(255,202,45), tocolor(87,255,203), tocolor(255,66,103)
local empty = tocolor(97,97,117)
local big, small = {size=23}, {size=17}
local seen, count, sector, running = {}, 0, 0, false
local clock, start, duration, priority = 0, 0, 0, 0
local title, detail, accent = "", "", green
local hunt, radio = get("record_hunt"), get("radio")
local best = 0
local lastCombo = 0

local function instance()
    local i = getInstance()
    if i and i.drop == "ssx:drop/airwave" and i.state == "running" then return i end
    return nil
end

local function begin()
    seen, count, sector, running = {}, 0, 0, true
    start, duration, priority, lastCombo = 0, 0, 0, 0
    local ok, value = pcall(storage.getProfile, "gold_best")
    best = if ok and type(value) == "number" then value else 0
end

local function broadcast(i, headline, line, color, rank, length)
    if i.clock < start + duration and rank < priority then return end
    title, detail, accent = headline, line, color
    start, duration, priority = i.clock, length, rank
end

addEventHandler("onClientSettingChange", root, function(key, value)
    if key == "record_hunt" then hunt = value end
    if key == "radio" then radio = value end
    duration = 0
end)

addEventHandler("onClientMarkerHit", root, function(rider, forward)
    if not hunt or not forward then return end
    local record = records[getElementID(source)]
    local i = instance()
    if not record or not i then return end
    if not running then begin() end
    local n = record[1]
    if seen[n] then return end
    seen[n] = true
    count += 1
    if count > best then
        best = count
        pcall(storage.setProfile, "gold_best", best)
    end
    if count == 5 then
        broadcast(i, "FULL SET   /   5 OF 5", "All five cuts in one run", yellow, 3, 3800)
    else
        broadcast(i, "GOLD   /   " .. record[2], string.format("%d of 5   /   Best: %d",count,best), yellow, 3, 2400)
    end
end)

-- v0.4.4: react to the game's actual combo result, not attempted spins.
addEventHandler("onClientComboEnd", root, function(ok, _, bonus, total, combo)
    if not radio or not ok or not running or total < 15000 or total <= lastCombo then return end
    local i = instance()
    if not i or i.clock < start + duration then return end
    lastCombo = total
    local label = if total >= 100000 then "OFF THE DIAL" elseif total >= 50000 then "HEAVY ROTATION" else "ON AIR"
    broadcast(i, label, string.format("Best chain   /   %d points", total), red, 1, 1800)
end)

local function updateRadio(i, r)
    if not i or i.state ~= "running" then
        running = false
        return
    end
    if not running or i.clock < clock then begin() end
    clock = i.clock
    if not r then return end
    local nextSector = sectors[sector+1]
    if nextSector and r.position.z >= nextSector[1] then
        sector += 1
        if radio then
            local line = nextSector[3]
            if sector == 1 and not hunt then line = "98.6 FM   /   Summit to stage" end
            broadcast(i, nextSector[2], line, green, 2, 2700)
        end
    end
    if duration <= 0 or clock >= start+duration then return end
    -- A short lower-third in the 1280x720 HUD. No permanent overlay.
    local t = math.min(1,(clock-start)/160,(start+duration-clock)/200)
    local x = 56 - (1-t)^2*415
    draw.rect(x,459,365,76,ink)
    draw.rect(x,459,6,76,accent)
    draw.text(title,x+19,465,accent,big)
    draw.text(detail,x+19,493,white,small)
    if hunt then
        for n=1,5 do
            draw.rect(x+19+(n-1)*65,522,59,4,if seen[n] then yellow else empty)
        end
    end
end

-- Airwave v0.4.4 stage cues. Keep the four local lights near active scenery,
-- move only as the next zone comes into range. No per-frame allocations
-- of lights and no riders, global environment or other maps modified.
local cues = {
    {-100, {-26.00,2073.55,37,0x33EDC5}, {26.00,2073.78,37,0xFF245F}, {-17.71,1978.06,148,0x33EDC5}, {24.29,1967.50,148,0xFF245F}},
    {61, {-17.71,1978.06,148,0x33EDC5}, {24.29,1967.50,148,0xFF245F}, {31.21,1851.69,300,0x33EDC5}, {97.21,1811.29,300,0xFF245F}},
    {172, {31.21,1851.69,300,0x33EDC5}, {97.21,1811.29,300,0xFF245F}, {82.18,1697.67,452,0x33EDC5}, {146.18,1723.88,452,0xFF245F}},
    {324, {82.18,1697.67,452,0x33EDC5}, {146.18,1723.88,452,0xFF245F}, {29.33,1574.26,586,0x33EDC5}, {89.33,1594.77,586,0xFF245F}},
    {476, {29.33,1574.26,586,0x33EDC5}, {89.33,1594.77,586,0xFF245F}, {-71.08,1409.63,724,0x33EDC5}, {-15.08,1434.82,724,0xFF245F}},
    {610, {-71.08,1409.63,724,0x33EDC5}, {-15.08,1434.82,724,0xFF245F}, {-136.76,1309.08,850,0x33EDC5}, {-66.76,1305.64,850,0xFF245F}},
    {748, {-136.76,1309.08,850,0x33EDC5}, {-66.76,1305.64,850,0xFF245F}, {-119.42,1209.29,973,0x33EDC5}, {-57.42,1202.10,973,0xFF245F}},
    {874, {-119.42,1209.29,973,0x33EDC5}, {-57.42,1202.10,973,0xFF245F}, {-51.41,1096.79,1105,0x33EDC5}, {0.59,1061.17,1105,0xFF245F}},
    {997, {-51.41,1096.79,1105,0x33EDC5}, {0.59,1061.17,1105,0xFF245F}, {-14.41,891.93,1300,0x33EDC5}, {37.59,887.54,1300,0xFF245F}},
    {1129, {-14.41,891.93,1300,0x33EDC5}, {37.59,887.54,1300,0xFF245F}, {-18.00,693.46,1516,0x33EDC5}, {148.79,704.24,1516,0xFF245F}},
    {1324, {-18.00,693.46,1516,0x33EDC5}, {148.79,704.24,1516,0xFF245F}, {18.84,557.83,1664,0x33EDC5}, {74.84,560.86,1664,0xFF245F}},
    {1540, {18.84,557.83,1664,0x33EDC5}, {74.84,560.86,1664,0xFF245F}, {-36.82,390.12,1840,0x33EDC5}, {17.18,369.96,1840,0xFF245F}},
    {1688, {-36.82,390.12,1840,0x33EDC5}, {17.18,369.96,1840,0xFF245F}, {-40.15,256.64,1980,0x33EDC5}, {39.85,288.34,1980,0xFF245F}},
    {1864, {-40.15,256.64,1980,0x33EDC5}, {39.85,288.34,1980,0xFF245F}, {-31.00,173.84,2090,0x33EDC5}, {31.00,205.84,2090,0xFF245F}},
    {2004, {-31.00,173.84,2090,0x33EDC5}, {31.00,205.84,2090,0xFF245F}, {-22.00,68.94,2230,0x33EDC5}, {22.00,71.14,2230,0xFF245F}},
    {2114, {-22.00,68.94,2230,0x33EDC5}, {22.00,71.14,2230,0xFF245F}, {-15.00,16.34,2300,0x879EFF}, {15.00,16.38,2300,0x879EFF}},
    {2254, {-15.00,16.34,2300,0x879EFF}, {15.00,16.38,2300,0x879EFF}, {-25.00,-51.03,2390,0x33EDC5}, {25.00,-43.51,2390,0xFF245F}},
    {2324, {-25.00,-51.03,2390,0x33EDC5}, {25.00,-43.51,2390,0xFF245F}, {-34.00,-116.66,2520,0x33EDC5}, {34.00,-148.66,2520,0xFF245F}},
    {2414, {-34.00,-116.66,2520,0x33EDC5}, {34.00,-148.66,2520,0xFF245F}, {-3.60,-280.31,2712,0x33EDC5}, {48.40,-326.82,2712,0xFF245F}},
    {2544, {-3.60,-280.31,2712,0x33EDC5}, {48.40,-326.82,2712,0xFF245F}, {52.98,-442.11,2840,0x33EDC5}, {116.98,-462.61,2840,0xFF245F}},
    {2736, {52.98,-442.11,2840,0x33EDC5}, {116.98,-462.61,2840,0xFF245F}, {77.80,-636.13,3054,0x33EDC5}, {127.80,-625.01,3054,0xFF245F}},
    {2864, {77.80,-636.13,3054,0x33EDC5}, {127.80,-625.01,3054,0xFF245F}, {17.24,-705.39,3164,0x33EDC5}, {107.24,-699.40,3164,0xFF245F}},
    {3078, {17.24,-705.39,3164,0x33EDC5}, {107.24,-699.40,3164,0xFF245F}, {-76.36,-878.72,3360,0x33EDC5}, {-22.36,-849.03,3360,0xFF245F}},
    {3188, {-76.36,-878.72,3360,0x33EDC5}, {-22.36,-849.03,3360,0xFF245F}, {-121.66,-1012.79,3534,0x33EDC5}, {-65.66,-1022.61,3534,0xFF245F}},
    {3384, {-121.66,-1012.79,3534,0x33EDC5}, {-65.66,-1022.61,3534,0xFF245F}, {-72.45,-1157.76,3708,0x33EDC5}, {-8.45,-1201.46,3708,0xFF245F}},
    {3558, {-72.45,-1157.76,3708,0x33EDC5}, {-8.45,-1201.46,3708,0xFF245F}, {-19.06,-1299.04,3828,0x33EDC5}, {40.94,-1290.29,3828,0xFF245F}},
    {3732, {-19.06,-1299.04,3828,0x33EDC5}, {40.94,-1290.29,3828,0xFF245F}, {-9.06,-1394.50,3964,0x33EDC5}, {38.94,-1404.31,3964,0xFF245F}},
    {3852, {-9.06,-1394.50,3964,0x33EDC5}, {38.94,-1404.31,3964,0xFF245F}, {-29.70,-1524.16,4090,0x33EDC5}, {34.30,-1507.59,4090,0xFF245F}},
    {3988, {-29.70,-1524.16,4090,0x33EDC5}, {34.30,-1507.59,4090,0xFF245F}, {-33.00,-1625.26,4216,0xFFAC35}, {33.00,-1625.26,4216,0xFFAC35}},
    {4114, {-33.00,-1625.26,4216,0xFFAC35}, {33.00,-1625.26,4216,0xFFAC35}, {-28.00,-1688.83,4320,0xFFAC35}, {28.00,-1688.83,4320,0xFFAC35}},
    {4240, {-28.00,-1688.83,4320,0xFFAC35}, {28.00,-1688.83,4320,0xFFAC35}, {-37.00,-1721.46,4400,0xFFAC35}, {37.00,-1721.46,4400,0xFFAC35}},
}
local spots = {
    {-34.00, 2068.58, 37, "ssx:particles/fx/lynx/fx_markerflare_blue", 1.7},
    {34.00, 2069.03, 37, "ssx:particles/fx/lynx/fx_markerflare_red", 1.7},
    {-21.71, 1968.29, 148, "ssx:particles/fx/lynx/fx_markersmoke_blue", 1.15},
    {28.29, 1955.50, 148, "ssx:particles/fx/lynx/fx_markersmoke_orange", 1.15},
    {59.18, 1698.64, 452, "ssx:particles/fx/lynx/fx_markerflare_blue", 1.7},
    {169.18, 1717.27, 452, "ssx:particles/fx/lynx/fx_markerflare_red", 1.7},
    {-131.21, 1338.75, 800, "ssx:particles/fx/lynx/fx_markerflare_blue", 1.7},
    {-39.21, 1370.30, 800, "ssx:particles/fx/lynx/fx_markerflare_red", 1.7},
    {-67.41, 1085.88, 1105, "ssx:particles/fx/lynx/fx_markersmoke_blue", 1.15},
    {16.59, 1057.11, 1105, "ssx:particles/fx/lynx/fx_markersmoke_orange", 1.15},
    {-44.41, 896.55, 1300, "ssx:particles/fx/lynx/fx_markerflare_blue", 1.7},
    {67.59, 889.13, 1300, "ssx:particles/fx/lynx/fx_markerflare_red", 1.7},
    {-62.82, 377.14, 1840, "ssx:particles/fx/lynx/fx_markersmoke_blue", 1.15},
    {43.18, 372.91, 1840, "ssx:particles/fx/lynx/fx_markersmoke_orange", 1.15},
    {-73.00, 190.43, 2060, "ssx:particles/fx/lynx/fx_markerflare_blue", 1.7},
    {73.00, 213.35, 2060, "ssx:particles/fx/lynx/fx_markerflare_red", 1.7},
    {-34.00, 2.84, 2310, "ssx:particles/fx/lynx/fx_markerflare_blue", 1.7},
    {34.00, 2.85, 2310, "ssx:particles/fx/lynx/fx_markerflare_red", 1.7},
    {-24.60, -292.85, 2712, "ssx:particles/fx/lynx/fx_markersmoke_blue", 1.15},
    {69.40, -334.59, 2712, "ssx:particles/fx/lynx/fx_markersmoke_orange", 1.15},
    {53.91, -596.51, 3024, "ssx:particles/fx/lynx/fx_markerflare_blue", 1.7},
    {161.91, -604.13, 3024, "ssx:particles/fx/lynx/fx_markerflare_red", 1.7},
    {-84.96, -840.93, 3330, "ssx:particles/fx/lynx/fx_markerflare_blue", 1.7},
    {17.04, -837.44, 3330, "ssx:particles/fx/lynx/fx_markerflare_red", 1.7},
    {-115.84, -1122.62, 3670, "ssx:particles/fx/lynx/fx_markersmoke_blue", 1.15},
    {-1.84, -1162.09, 3670, "ssx:particles/fx/lynx/fx_markersmoke_orange", 1.15},
    {-39.98, -1385.24, 3930, "ssx:particles/fx/lynx/fx_markersmoke_blue", 1.15},
    {74.02, -1379.57, 3930, "ssx:particles/fx/lynx/fx_markersmoke_orange", 1.15},
    {-54.00, -1631.07, 4216, "ssx:particles/fx/lynx/fx_markersmoke_blue", 1.15},
    {54.00, -1631.07, 4216, "ssx:particles/fx/lynx/fx_markersmoke_orange", 1.15},
    {-47.00, -1723.60, 4390, "ssx:particles/fx/lynx/fx_markersmoke_blue", 1.15},
    {47.00, -1723.60, 4390, "ssx:particles/fx/lynx/fx_markersmoke_orange", 1.15},
}
local awards = {
    airwave_1 = {x=141.795, y=1722.735, z=428},
    airwave_2 = {x=-18.000, y=692.459, z=1516},
    airwave_3 = {x=6.000, y=47.340, z=2300},
    airwave_4 = {x=7.380, y=-705.717, z=3164},
    airwave_5 = {x=0.000, y=-1610.207, z=4221},
}

-- One moving return cabin in view. No script work for the crowds.
local lifts = {
    {-208.553, 1337.473, 880, 208},
    {-59.755, 800.339, 1496, 295},
    {-104.529, 354.755, 1940, 208},
}
local car, span, lastMove = nil, nil, nil
local function clearCar()
    if car then car:remove() end
    car, span, lastMove = nil, nil, nil
end

local function shuttle(z, clock)
    if not place.model then return end
    if lastMove and clock >= lastMove and clock-lastMove < 50 then return end
    local nextSpan
    for _,v in ipairs(lifts) do
        if v[3]-z < 300 and v[3]-z > -55 then
            nextSpan = v
            break
        end
    end
    if span ~= nextSpan or (car and car:state() == "removed") then
        clearCar()
        span = nextSpan
    end
    lastMove = clock
    if not span or car == false then return end
    local t = .5 + .444*math.sin(clock*.00012+span[3])
    local at = {x=span[1]+span[4]*t, y=span[2]+11*t-44*t*(1-t)-12.9, z=span[3]}
    if car then
        car:set({at=at})
    else
        car = place.model({object="ssx:object/lift_cablecar_a_gameobject",
            at=at, size={x=.66,y=.66,z=.66}}) or false
    end
end

local lamps, jets, fired = {}, {}, {}
local current = 0
local function removeAll(t)
    for _,obj in pairs(t) do if obj then obj:remove() end end
    table.clear(t)
end

local function shift(n)
    local cue = cues[n]
    for k=1,4 do
        local v = cue[k+1]
        local at = { x=v[1], y=v[2], z=v[3] }
        if lamps[k] and lamps[k]:state() == "removed" then lamps[k] = nil end
        if lamps[k] then
            lamps[k]:set({at=at, colour=v[4]})
        else
            lamps[k] = place.light({kind="point", at=at, colour=v[4], diffuse=2.1,
                inner=8, outer=45, falloff=1.6, specularOn=false})
        end
    end
    current = n
end

addEventHandler("onClientMarkerHit",root,function(rider,forward)
    if not forward or current == 0 or not place or not place.effect then return end
    local key = getElementID(source)
    local at = awards[key]
    if not at or fired[key] then return end
    fired[key] = true
    local burst = place.effect({at=at, particles="ssx:particles/fx/lynx/fx_geotag_pickup_burst_tier2",scale=1.4})
    if burst then
        setTimer(function() burst:remove() end,2200,1)
    end
end)

-- spots is sorted by station. The live range is (z-45,z+190), just
-- as before. Move either end in both directions for rewinds and skips.
local first, last = 1, 0
local function retire(j)
    if jets[j] then jets[j]:remove() end
    jets[j] = nil
end

local function particles(z,refresh)
    local left, right = first, last
    while left <= #spots and spots[left][3]-z <= -45 do left += 1 end
    while left > 1 and spots[left-1][3]-z > -45 do left -= 1 end
    while right < #spots and spots[right+1][3]-z < 190 do right += 1 end
    while right > 0 and spots[right][3]-z >= 190 do right -= 1 end
    if left == first and right == last and not refresh then return end
    for j=first,math.min(last,left-1) do retire(j) end
    for j=math.max(first,right+1),last do retire(j) end
    first, last = left, right
    for j=first,last do
        if jets[j] == nil or (jets[j] and jets[j]:state() == "removed") then
            local p = spots[j]
            jets[j] = place.effect({at={x=p[1],y=p[2],z=p[3]},particles=p[4],scale=p[5]}) or false
        end
    end
end

-- State transitions arrive as events. Avoid building a game.getState()
-- table on every frame, especially when there is no HUD to draw.
local inRide = nil
local lastSample, sampled, nextSample, nextRefresh = nil, nil, 0, 0
addEventHandler("onClientStateChange",root,function(state)
    inRide = state == "ride"
    lastSample, sampled, nextSample, nextRefresh = nil, nil, 0, 0
end)

-- Poll the rider at 20 Hz on open stretches. Within 12 m of a transition
-- we return to per-frame samples. Markers use engine events, never this
-- clock. The overlay still animates at the full display frame rate.
local function nearCue(z)
    local district = sectors[sector+1]
    if district and z >= district[1]-12 then return true end
    if current > 1 and z <= cues[current][1]+12 then return true end
    if current < #cues and z >= cues[current+1][1]-12 then return true end
    -- Activation at station - 190; retirement at station + 45.
    return (last < #spots and z >= spots[last+1][3]-202)
        or (last > 0 and z <= spots[last][3]-178)
        or (first <= #spots and z >= spots[first][3]+33)
        or (first > 1 and z <= spots[first-1][3]+57)
end

addEventHandler("onClientRender",root,function()
    local i = getInstance()
    if not i or i.drop ~= "ssx:drop/airwave" or i.state == "results" then
        running = false
        lastSample, sampled = nil, nil
        if current > 0 then
            removeAll(lamps)
            removeAll(jets)
            clearCar()
            current, first, last = 0, 1, 0
            fired = {}
        end
        return
    end
    if inRide == nil then inRide = game.getState().state == "ride" end
    local now = i.clock
    local reset = not lastSample or now < lastSample
    local read = reset or not sampled or now >= nextSample
    if read then
        local rider = getLocalRider()
        sampled = rider and getRiderState(rider)
        lastSample = now
        nextSample = now+50
    end
    updateRadio(i,inRide and sampled)
    if not sampled or not place or not place.light or not place.effect then return end
    local z = sampled.position.z
    shuttle(z,now)
    if not read then return end
    -- Placed handles belong to the level. Refresh stale handles immediately
    -- on a reset, and occasionally in steady state instead of every frame.
    local refresh = reset or now >= nextRefresh
    if refresh then nextRefresh = now+500 end
    local n = math.max(1,current)
    while n > 1 and z <= cues[n][1] do n -= 1 end
    while n < #cues and z > cues[n+1][1] do n += 1 end
    if current ~= n or (refresh and lamps[1] and lamps[1]:state() == "removed") then shift(n) end
    particles(z,refresh)
    if nearCue(z) then nextSample = now end
end)

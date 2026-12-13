-- A map launch uses its title as Launch.event. The client exposes that
-- as a lower-case drop name, while game.getState().event is the mode.
local DROP = "ssx:drop/airwave"
local SONG = "airwave:music/theme"
local playedThisSession = false
local active = false

local function stopOpener()
    if active then
        active = false
        music.stop(0.5)
    end
end

addEventHandler("onClientStateChange", root, function(state, old)
    if state == "paused" then
        if active then music.pause() end
        return
    end
    if state ~= "ride" then
        -- Do not carry the opener through results or back into the menus.
        stopOpener()
        return
    end
    if old == "paused" then
        if active then music.resume() end
        return
    end
    if playedThisSession or not get("play_opener") then return end
    local ride = getInstance()
    if not ride or ride.drop ~= DROP then return end

    -- The script player releases the normal music bus at EOF. Never loop
    -- or replace the map's soundtrack with a fixed map.toml playlist.
    if music.play(SONG, { fade = 1 }) then
        playedThisSession = true
        active = true
    end
end)

addEventHandler("onClientSongEnd", root, function(id)
    if id == SONG then active = false end
end)

addEventHandler("onClientSettingChange", root, function(key, value)
    if key == "play_opener" and not value then stopOpener() end
end)

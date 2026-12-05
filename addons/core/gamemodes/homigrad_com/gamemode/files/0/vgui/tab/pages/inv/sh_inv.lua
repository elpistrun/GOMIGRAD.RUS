--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/0/vgui/tab/pages/inv/sh_inv.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:12
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

gg = gg or {}

gg.ItemColors = {
    [1] = Color(255,255,255,50),
    [2] = Color(0,255,34,50),
    [3] = Color(168,38,255,50),
    [4] = Color(76,189,255,50),
    [5] = Color(255,39,39,50),
    [6] = Color(255,218,52,50),
    [7] = Color(255,115,0,50),
    [8] = Color(0,47,255,50),
}

gg.ChangeColor = {
    ["tr_hidebomb"] = 5,
    ["ent_jack_gmod_ezarmor_maska"] = 6,
    ["ent_jack_gmod_ezarmor_mhtorso"] = 6,
    ["gg_melee_policebat"] = 4,
    ["gg_melee_bayonet"] = 5,
    ["swep_eventspeaker"] = 8,
}

gg.startcolors = {
    ["gg_"] = 3,
    ["gg_melee_"] = 2,
    ["ent_jack_gmod_ezarmor_"] = 4,
}

function gg.AutoItemColors(class)
    if not class then return gg.ItemColors[1] end 

    if gg.ChangeColor[class] then
        return gg.ItemColors[gg.ChangeColor[class]]
    end

    for prefix, colorIndex in pairs(gg.startcolors) do
        if string.StartWith(class, prefix) then
            return gg.ItemColors[colorIndex]
        end
    end

    return gg.ItemColors[1]
end

// drag and put
gg.DefaultItemSound = {
    drag = {"gomigrad/looting_01.wav","gomigrad/looting_02.wav","gomigrad/looting_03.wav"},
    put = {"gomigrad/looting_01.wav","gomigrad/looting_02.wav","gomigrad/looting_03.wav"},
}

gg.ChangeSound = {
}

gg.startsound = {
    ["gg_"] = {
        drag = {"gomigrad/vgui/physics/weapon_impact_soft1.wav", "gomigrad/vgui/physics/weapon_impact_soft2.wav","gomigrad/vgui/physics/weapon_impact_soft3.wav"},
        put = {"gomigrad/vgui/physics/weapon_impact_hard1.wav", "gomigrad/vgui/physics/weapon_impact_hard2.wav","gomigrad/vgui/physics/weapon_impact_hard3.wav"},
    },
}

local function pickSound(snd)
    if istable(snd) then
        return #snd > 0 and snd[math.random(#snd)] or nil
    end
    return isstring(snd) and snd ~= "" and snd or nil
end

function gg.AutoItemSound(class, action)
    local fallback = pickSound(gg.DefaultItemSound[action])
    if not class then return fallback end

    local exact = gg.ChangeSound[class]
    if exact then
        return pickSound(exact[action]) or fallback
    end

    for prefix, sounds in pairs(gg.startsound) do
        if string.StartWith(class, prefix) then
            return pickSound(sounds[action]) or fallback
        end
    end

    return fallback
end

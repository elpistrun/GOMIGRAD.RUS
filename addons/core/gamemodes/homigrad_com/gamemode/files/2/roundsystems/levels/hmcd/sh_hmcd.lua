--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/2/roundsystems/levels/hmcd/sh_hmcd.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:12
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

CreateLevel("hmcd")

hmcd = hmcd or {}

hmcd.Name = "Homicide"
hmcd.NameColor = Color(255,255,255)

hmcd.Teams = {
    [1] = {
        Name = "Невиновный",
        Color = Color(0,162,255),
        Desc = "Найди снаряжение и найди предателя",
    },
    [2] = {
        Name = "Трейтор",
        Color = Color(255,70,70),
        Desc = "Убей всех скрытно, успей всех убить до конца раунда.",
    },
    [3] = {
        Name = "Вооруженный",
        Color = Color(255,178,63),
        Desc = "У тебя завалялся дробовик от деда, и ты решил спасти этот мир от трейтора.",
    },
}

hmcd.Models = {
    -- Males
    "models/player/Group01/male_05.mdl",
    "models/player/Group01/male_01.mdl",
    "models/player/Group01/male_09.mdl",
    "models/player/Group01/male_06.mdl",
    "models/player/Group01/male_04.mdl",
    "models/player/Group01/male_02.mdl",
    "models/player/Group01/male_07.mdl",
    "models/player/Group02/male_08.mdl",
    "models/player/Group02/male_04.mdl",
    "models/player/Group02/male_06.mdl"
}

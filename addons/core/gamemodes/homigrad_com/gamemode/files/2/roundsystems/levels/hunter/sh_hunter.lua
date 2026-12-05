--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/2/roundsystems/levels/hunter/sh_hunter.lua <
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

CreateLevel("hunter")

hunter = hunter or {}

hunter.Name = "Hunter"
hunter.NameColor = Color(255,255,255)

hunter.Teams = {
    [1] = {
        Name = "Прячущиеся",
        Color = Color(51,255,0),
        Desc = "ты нев",
    },
    [2] = {
        Name = "Искатель",
        Color = Color(255,70,70),
        Desc = "ты негр",
    },
    [3] = {
        Name = "Полицейские",
        Color = Color(63,178,255),
        Desc = "ты простяк",
    },
}

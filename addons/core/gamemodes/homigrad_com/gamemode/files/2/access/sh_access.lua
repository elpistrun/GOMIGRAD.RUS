--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/2/access/sh_access.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:12
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

local valid_group = {
    ["superadmin"] = true,
    ["admin"] = true,

    ["dsuperadmin"] = true,
    ["dadmin"] = true,

    ["operator"] = true,
    ["doperator"] = true,
}

local function HasAccess(ply)
    if not IsValid(ply) then return false end

    local group = ply:GetUserGroup()
    if group == "superadmin" then return true end

    return valid_group[group] and ply:Team() == 1002
end

if CLIENT then
    hook.Add("SpawnMenuOpen", "RestrictSpawnMenu", function()
        if not HasAccess(LocalPlayer()) then
            return false
        end
    end)

    hook.Add("ContextMenuOpen", "RestrictContextMenu", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return false end

        local group = ply:GetUserGroup()
        if not valid_group[group] and group ~= "megasponsor" then
            return false
        end
    end)
end

hook.Add("CanProperty", "RestrictCanProperty", function(ply, property, ent)
    if not HasAccess(ply) then
        return false
    end
end)

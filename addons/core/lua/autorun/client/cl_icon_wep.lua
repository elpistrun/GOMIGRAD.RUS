--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/autorun/client/cl_icon_wep.lua <
    > Callstack:  <
]]

local function use_custom_wep(wep)
    if not wep then return false end

    if wep.DrawWeaponSelection == NDrawWeaponSelection then
        return true
    end

    if wep.IconPos ~= nil then
        return true
    end

    return false
end

local function isicon_visible_parent(icon, sx, sy, w, h)
    local lx, ty = sx, sy
    local rx, by = sx + w, sy + h
    local cur = icon

    while IsValid(cur:GetParent()) do
        cur = cur:GetParent()
        local px1, py1 = cur:LocalToScreen(0, 0)
        local px2, py2 = cur:LocalToScreen(cur:GetWide(), cur:GetTall())
        lx = math.max(lx, px1)
        ty = math.max(ty, py1)
        rx = math.min(rx, px2)
        by = math.min(by, py2)
    end

    return lx < rx and ty < by
end

if spawnmenu and spawnmenu.CreateContentIcon then
    _G._OrigSpawnmenuCreateContentIcon = _G._OrigSpawnmenuCreateContentIcon or spawnmenu.CreateContentIcon

    function spawnmenu.CreateContentIcon(contentType, parent, obj)
        local icon = _G._OrigSpawnmenuCreateContentIcon(contentType, parent, obj)

        if contentType == "weapon" and IsValid(icon) and istable(obj) and obj.spawnname then
            local wep = weapons.Get(obj.spawnname)

            if use_custom_wep(wep) and IsValid(icon.Image) then
                icon.Image.PaintAt = function(pnl, x, y, w, h)
                    local sx, sy = icon:LocalToScreen(x, y - 20)
                    if not isicon_visible_parent(icon, sx, sy, w, h) then return end

                    if isfunction(NDrawWeaponSelection) then
                        NDrawWeaponSelection(wep, sx, sy, w, h, 255)
                    end
                end
            end
        end

        return icon
    end
end

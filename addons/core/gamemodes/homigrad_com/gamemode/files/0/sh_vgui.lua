--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/0/sh_vgui.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:12
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

if CLIENT then

    function draw.DrawRoundedMask(r, x, y, w, h)
        local poly = {}
        
        for i = 0, 15 do
            local a = math.rad(180 + (i / 15) * 90)
            table.insert(poly, {x = x + r + math.cos(a) * r, y = y + r + math.sin(a) * r})
        end

        for i = 0, 15 do
            local a = math.rad(270 + (i / 15) * 90)
            table.insert(poly, {x = x + w - r + math.cos(a) * r, y = y + r + math.sin(a) * r})
        end

        for i = 0, 15 do
            local a = math.rad(0 + (i / 15) * 90)
            table.insert(poly, {x = x + w - r + math.cos(a) * r, y = y + h - r + math.sin(a) * r})
        end

        for i = 0, 15 do
            local a = math.rad(90 + (i / 15) * 90)
            table.insert(poly, {x = x + r + math.cos(a) * r, y = y + h - r + math.sin(a) * r})
        end
        
        draw.NoTexture()
        surface.DrawPoly(poly)
    end

    function GetSizeFont(name, maxW, compact)
        if not compact then
            surface.SetFont("GG.1")
            if surface.GetTextSize(name) <= maxW then return "GG.1" end
        end

        surface.SetFont("GG.5")
        if surface.GetTextSize(name) <= maxW then return "GG.5" end

        return "GG.6"
    end
    
end

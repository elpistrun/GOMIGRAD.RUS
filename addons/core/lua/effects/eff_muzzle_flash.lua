--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/effects/eff_muzzle_flash.lua <
    > Callstack:  <
]]

function EFFECT:Init(data)
    local wep = data:GetEntity()
    local hitPos = data:GetOrigin()
    
    if IsValid(wep) and type(wep.DoEffects) == "function" then
        wep:DoEffects(true, hitPos)
    end
end

function EFFECT:Think() return false end
function EFFECT:Render() end

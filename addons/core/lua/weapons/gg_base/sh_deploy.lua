--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_base/sh_deploy.lua <
    > Callstack: addons/core/lua/weapons/gg_base/cl_init.lua:6 <
]]

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    if not IsFirstTimePredicted() then return true end
    
    self:SetHoldType(self.HoldType)

    self.IsReloading = false

    timer.Remove("wpn_reload_" .. self:EntIndex())

    gg.PlayAnimation(self, "draw")

	return true
end

function SWEP:Holster(wpn)

    timer.Remove("wpn_reload_" .. self:EntIndex())

    self.IsReloading = false

    return true
end


function SWEP:OnRemove()
    timer.Remove("wpn_reload_" .. self:EntIndex())
    if CLIENT and self.WModel and IsValid(self.WModel[1]) then
        self.WModel[1]:Remove()
    end
end

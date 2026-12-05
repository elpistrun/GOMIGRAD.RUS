AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
AddCSLuaFile("sh_wm.lua")

include("shared.lua")
include("sh_wm.lua")

function SWEP:Initialize()
	self:SetHoldType(self.HoldType or "melee")
end

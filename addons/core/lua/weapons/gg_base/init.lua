AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
AddCSLuaFile("sh_movement.lua")
AddCSLuaFile("sh_wm.lua")
AddCSLuaFile("sh_firing.lua")
AddCSLuaFile("sh_effects.lua")
AddCSLuaFile("sh_deploy.lua")

include("shared.lua")
include("sh_movement.lua")
include("sh_wm.lua")
include("sh_firing.lua")
include("sh_effects.lua")
include("sh_deploy.lua")

function SWEP:Initialize()
	self:SetHoldType(self.HoldType or "rpg")
end

--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_med_base/shared.lua <
    > Callstack: addons/core/lua/weapons/gg_med_base/cl_init.lua:1 <
]]

SWEP.Base = "weapon_base"

SWEP.SupportTPIK = true

SWEP.PrintName = "База медикаментов"

SWEP.Category = "Weapons - Medicaments"

SWEP.Spawnable = false
SWEP.AdminSpawnable = false
SWEP.AdminOnly = false

SWEP.ViewModelFOV = 60
SWEP.WorldModel = ""
SWEP.ViewModelFlip = false

SWEP.DrawWeaponSelection = NDrawWeaponSelection

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.Slot = 0
SWEP.SlotPos = 2

SWEP.UseHands = true
SWEP.FiresUnderwater = false
SWEP.DrawCrosshair = false
SWEP.DrawAmmo = true

SWEP.WorldOffset = {Pos = Vector(3,0,4), Ang = Angle(0,0,0)}
SWEP.LWorldOffset = {Pos = Vector(0,-9,-2), Ang = Angle(0,0,0)}

SWEP.Primary.Damage = 25
SWEP.Primary.Ammo = "none"
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Recoil = 0.5
SWEP.Primary.Delay = 0.65
SWEP.Primary.Force = 40

SWEP.Secondary.ClipSize = 0
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.ShouldDecal = true
SWEP.HoldTypeWep = ""
SWEP.DamageType = DMG_CLUB

SWEP.Animations = {

}

local function PlayAnimSound(ent, snd, level, pitch, volume, channel)
	if istable(snd) then
		snd = snd[math.random(#snd)]
	end
	if not isstring(snd) or snd == "" then return end

	ent:EmitSound(snd, level or 75, pitch or 100, volume or 1, channel or CHAN_AUTO)
end

local function GetMeleeEyePos(owner, rag)
	local target = IsValid(rag) and rag or owner
	local attachId = target:LookupAttachment("eyes")
	if attachId and attachId > 0 then
		local attach = target:GetAttachment(attachId)
		if attach then
			return attach.Pos
		end
	end

	return owner:GetShootPos()
end

local tr = {}
function EyeTrace(ply)
	local rag = ply:GetNWEntity("FakeRagdoll")
	local ignoreEnt = IsValid(rag) and rag or nil

	tr.start = GetMeleeEyePos(ply, rag)
	tr.endpos = tr.start + ply:GetAngles():Forward() * 80
	tr.filter = ignoreEnt and { ply, ignoreEnt } or ply
	return util.TraceLine(tr)
end

function SWEP:DrawHUD()
	if not (GetViewEntity() == LocalPlayer()) then return end
	if LocalPlayer():InVehicle() then return end

	local ply = self:GetOwner()
	if not IsValid(ply) then return end

	local rag = ply:GetNWEntity("FakeRagdoll")
	local ignoreEnt = IsValid(rag) and rag or nil

	local t = {
		start = GetMeleeEyePos(ply, rag),
		endpos = GetMeleeEyePos(ply, rag) + ply:GetAngles():Forward() * 80,
		filter = ignoreEnt and { ply, ignoreEnt } or ply
	}
	local Tr = util.TraceLine(t)
	local hitPos = Tr.HitPos
	if Tr.Hit then
		local Size = math.Clamp(1 - ((hitPos - ply:GetShootPos()):Length() / 80) ^ 2, .1, .3)
		surface.SetDrawColor(Color(200, 200, 200, 200))
		draw.NoTexture()
		Circle(hitPos:ToScreen().x, hitPos:ToScreen().y, 55 * Size, 32)

		surface.SetDrawColor(Color(255, 255, 255, 200))
		draw.NoTexture()
		Circle(hitPos:ToScreen().x, hitPos:ToScreen().y, 40 * Size, 32)
	end
end


function SWEP:Initialize()
	self:SetHoldType( self.HoldTypeWep )

	gg.PlayAnimation(self, "draw")
end

function SWEP:Deploy()
	if not IsFirstTimePredicted() then return true end
	self:SetNextPrimaryFire(CurTime())
	self:SetHoldType(self.HoldTypeWep)

	gg.PlayAnimation(self, "draw")

	return true
end

function SWEP:Holster()
	return true
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if owner:GetNWBool("gg_Unconscious") then return end
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

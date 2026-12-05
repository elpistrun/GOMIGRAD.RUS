--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_melee_base/shared.lua <
    > Callstack: addons/core/lua/weapons/gg_melee_base/cl_init.lua:1 <
]]

SWEP.Base = "weapon_base"

SWEP.SupportTPIK = true

SWEP.PrintName = "База ближнего боя"

SWEP.Category = "Ближний Бой"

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

function Circle( x, y, radius, seg )
	local cir = {}

	table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
	for i = 0, seg do
		local a = math.rad( ( i / seg ) * -360 )
		table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )
	end

	local a = math.rad( 0 ) -- This is needed for non absolute segment counts
	table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )

	surface.DrawPoly( cir )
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

function SWEP:PlayAnimEvents(animName, attackID)
	local owner = self:GetOwner()
	if not IsValid(owner) then return false end

	local anim_table = self.Animations and self.Animations[animName]
	if not anim_table then return false end

	if anim_table.vp and IsFirstTimePredicted() then
		owner:ViewPunch(anim_table.vp)
	end

	if anim_table.sounds then
		if anim_table.sounds.cloud then
			self:PlayHitEvent(anim_table.sounds.cloud, attackID, true)
		end

		for _, sound_play in ipairs(anim_table.sounds) do
			local delay = sound_play.timer or 0
			local snd = sound_play.cloud or sound_play.snd or sound_play[1]

			if delay > 0 then
				if SERVER then
					timer.Simple(delay, function()
						if IsValid(self) and IsValid(owner) and owner:Alive() and owner:GetActiveWeapon() == self and self.AttackID == attackID then
							if snd then
								PlayAnimSound(self, snd, sound_play.level or 75, sound_play.pitch or 100, sound_play.volume or 1, CHAN_AUTO)
							end

							if sound_play.vp then
								owner:ViewPunch(sound_play.vp)
							end
						end
					end)
				end
			else
				if IsFirstTimePredicted() then
					if snd then
						PlayAnimSound(self, snd, sound_play.level or 75, sound_play.pitch or 100, sound_play.volume or 1, CHAN_AUTO)
					end

					if sound_play.vp then
						owner:ViewPunch(sound_play.vp)
					end
				end
			end
		end
	end

	if anim_table.viewpunch then
		for _, punch in ipairs(anim_table.viewpunch) do
			if punch.vp then
				local delay = punch.timer or 0

				if delay > 0 then
					if SERVER then
						timer.Simple(delay, function()
							if IsValid(self) and IsValid(owner) and owner:Alive() and owner:GetActiveWeapon() == self and self.AttackID == attackID then
								owner:ViewPunch(punch.vp)
							end
						end)
					end
				else
					if IsFirstTimePredicted() then
						owner:ViewPunch(punch.vp)
					end
				end
			end
		end
	end

	return true
end

function SWEP:PlayHitEvent(hitData, attackID, predicted)
	local owner = self:GetOwner()
	if not IsValid(owner) or not hitData then return end

	local snd, delay, vp, level, pitch, volume
	local defaultLevel = predicted and 75 or 60

	if isstring(hitData) then
		snd = hitData
	elseif istable(hitData) then
		local entry
		if #hitData > 0 then
			local idx = predicted and math.Clamp(math.floor(util.SharedRandom("melee_snd_" .. self:EntIndex(), 1, #hitData + 1)), 1, #hitData) or math.random(#hitData)
			entry = hitData[idx]
		else
			entry = hitData
		end

		if istable(entry) then
			snd = entry.cloud or entry.snd or entry[1]
			delay = entry.timer or hitData.timer or 0
			vp = entry.vp or hitData.vp
			level = entry.level or hitData.level or defaultLevel
			pitch = entry.pitch or hitData.pitch or 100
			volume = entry.volume or hitData.volume or 1
		elseif isstring(entry) then
			snd = entry
			delay = hitData.timer or 0
			vp = hitData.vp
			level = hitData.level or defaultLevel
			pitch = hitData.pitch or 100
			volume = hitData.volume or 1
		end
	end

	delay = delay or 0

	local function run()
		if not IsValid(self) or not IsValid(owner) then return end

		if isstring(snd) and snd ~= "" then
			local emitter = predicted and self or owner
			emitter:EmitSound(snd, level or defaultLevel, pitch or 100, volume or 1, CHAN_AUTO)
		end

		if vp then
			owner:ViewPunch(vp)
		end
	end

	if delay > 0 then
		if SERVER then
			timer.Simple(delay, function()
				if IsValid(self) and IsValid(owner) and owner:Alive() and owner:GetActiveWeapon() == self and self.AttackID == attackID then
					run()
				end
			end)
		end
	elseif not predicted or IsFirstTimePredicted() then
		run()
	end
end

function SWEP:PlayHitEvent(hitData, attackID)
	local owner = self:GetOwner()
	if not IsValid(owner) or not hitData then return end

	local snd, delay, vp, level, pitch, volume

	if isstring(hitData) then
		snd = hitData
	elseif istable(hitData) then
		local entry = (#hitData > 0) and hitData[math.random(#hitData)] or hitData

		if istable(entry) then
			snd = entry.snd or entry[1]
			delay = entry.timer or hitData.timer or 0
			vp = entry.vp or hitData.vp
			level = entry.level or hitData.level or 60
			pitch = entry.pitch or hitData.pitch or 100
			volume = entry.volume or hitData.volume or 1
		elseif isstring(entry) then
			snd = entry
			delay = hitData.timer or 0
			vp = hitData.vp
			level = hitData.level or 60
			pitch = hitData.pitch or 100
			volume = hitData.volume or 1
		end
	end

	delay = delay or 0

	local function run()
		if not IsValid(self) or not IsValid(owner) then return end

		if isstring(snd) and snd ~= "" then
			owner:EmitSound(snd, level or 60, pitch or 100, volume or 1, CHAN_AUTO)
		end

		if vp then
			owner:ViewPunch(vp)
		end
	end

	if delay > 0 then
		if SERVER then
			timer.Simple(delay, function()
				if IsValid(self) and IsValid(owner) and owner:Alive() and owner:GetActiveWeapon() == self and self.AttackID == attackID then
					run()
				end
			end)
		end
	else
		run()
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

	self.AttackID = (self.AttackID or 0) + 1
	gg.PlayAnimation(self, "draw")
	self:PlayAnimEvents("draw", self.AttackID)

	return true
end

function SWEP:Holster()
	self.AttackID = (self.AttackID or 0) + 1
	return true
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if owner:GetNWBool("gg_Unconscious") then return end

	owner:SetAnimation( PLAYER_ATTACK1 )
	self:SetNextPrimaryFire( CurTime() + self.Primary.Delay )

	self.AttackID = (self.AttackID or 0) + 1
	local attackID = self.AttackID

	local animName = "fire" .. (util.SharedRandom("melee_fire_" .. self:EntIndex(), 0, 1) < 0.5 and 1 or 2)

	if IsFirstTimePredicted() then
		gg.PlayAnimation(self, animName)
	end

	local anim_table = self.Animations and self.Animations[animName]
	if not self:PlayAnimEvents(animName, attackID) and SERVER then
		owner:EmitSound( "weapons/slam/throw.wav", 60 )
	end

	local anim_sounds = anim_table and anim_table.sounds
	local hitSound = anim_sounds and anim_sounds.hit_snd
	local fleshHitSound = anim_sounds and anim_sounds.flesh_snd

	owner:LagCompensation( true )

	local rag = owner:GetNWEntity("FakeRagdoll")
	local ignoreEnt = IsValid(rag) and rag or nil
	local startPos = GetMeleeEyePos(owner, rag)
	local endPos = startPos + owner:GetAngles():Forward() * 80

	local tra = {
		start = startPos,
		endpos = endPos,
		filter = ignoreEnt and { owner, ignoreEnt } or owner,
		mask = MASK_SHOT
	}
	local Tr = util.TraceLine(tra)

	local tr
	if not Tr.Hit then
		local t = {
			start = startPos,
			endpos = endPos,
			filter = function(ent)
				return ent ~= owner and ent ~= ignoreEnt and (ent:IsPlayer() or ent:IsRagdoll())
			end,
			mins = -Vector(10, 10, 10),
			maxs = Vector(10, 10, 10)
		}
		tr = util.TraceHull(t)
	else
		tr = Tr
	end

	local pos1 = tr.HitPos + tr.HitNormal
	local pos2 = tr.HitPos - tr.HitNormal

	if true then
		if SERVER and tr.HitWorld then
			self:PlayHitEvent( hitSound, attackID )
		end

		if IsValid( tr.Entity ) and SERVER then
			local dir = owner:GetAimVector()
			local force = dir * (self.Primary.Force * 120)

			local dmginfo = DamageInfo()
			dmginfo:SetDamageType( self.DamageType )
			dmginfo:SetAttacker( owner )
			dmginfo:SetInflictor( self )
			dmginfo:SetDamagePosition( tr.HitPos )
			dmginfo:SetDamageForce( force )

			if tr.Entity:IsNPC() or tr.Entity:IsPlayer() then
				local angle = owner:GetAngles().y - tr.Entity:GetAngles().y
				if angle < -180 then angle = 360 + angle end

				if angle <= 90 and angle >= -90 then
					dmginfo:SetDamage( self.Primary.Damage * 1.5 )
				else
					dmginfo:SetDamage( self.Primary.Damage / 1.5 )
				end

				self:PlayHitEvent( fleshHitSound, attackID )
				tr.Entity:DispatchTraceAttack( dmginfo, tr, dir )
			elseif IsValid( tr.Entity:GetPhysicsObject() ) then
				dmginfo:SetDamage( self.Primary.Damage )

				if tr.Entity:GetClass() == "prop_ragdoll" then
					self:PlayHitEvent( fleshHitSound, attackID )
					tr.Entity:DispatchTraceAttack( dmginfo, tr, dir )
				else
					self:PlayHitEvent( hitSound, attackID )
					tr.Entity:TakeDamageInfo( dmginfo )
				end

				local phys = tr.Entity:GetPhysicsObjectNum( tr.PhysicsBone or 0 )
				if not IsValid( phys ) then
					phys = tr.Entity:GetPhysicsObject()
				end
				if IsValid( phys ) then
					phys:ApplyForceOffset( force, tr.HitPos )
				end
			else
				dmginfo:SetDamage( self.Primary.Damage )
				tr.Entity:TakeDamageInfo( dmginfo )
			end
		end
	end

	if SERVER and Tr.Hit and self.ShouldDecal then
		if IsValid(Tr.Entity) and Tr.Entity:GetClass() == "prop_ragdoll" then
			util.Decal("Impact.Flesh", pos1, pos2)
		else
			util.Decal("ManhackCut", pos1, pos2)
		end
	end

	owner:LagCompensation( false )
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:Think()
end
